import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_sheet_submission.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_eat_sheet_result.dart';

import '../../../../helpers/own_portions_test_support.dart';

final _now = DateTime(2026, 5, 13, 12, 30);

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Protein: 10,
);

InventoryItem _gramItem() {
  return InventoryItem.create(
    id: 'milk',
    name: 'Milk',
    entryDate: DateTime(2026, 5),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: 1000,
    amountUnit: InventoryAmountUnit.gram,
    globalFoodItemId: 'off-milk',
    nutrition: _nutrition,
  );
}

class _FakeSuggestionRepository
    implements GlobalFoodServingSuggestionRepository {
  GlobalFoodServingSuggestionSet suggestions =
      const GlobalFoodServingSuggestionSet.empty();
  final recorded = <({double amount, String? label})>[];

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async {
    return suggestions;
  }

  @override
  Future<GlobalFoodServingSuggestionSet?> readCachedSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async => null;

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {
    recorded.add((amount: amount, label: label));
  }
}

const ({
  String decimalSeparator,
  String halfPackage,
  String package,
  String piece,
  String portion,
  String quarterPackage,
})
_names = (
  portion: 'Portion',
  piece: 'Stück',
  package: 'Packung',
  halfPackage: '½ Packung',
  quarterPackage: '¼ Packung',
  decimalSeparator: ',',
);

({
  ProviderContainer container,
  InventoryItemEatSheetControllerProvider provider,
})
_setUp(
  InventoryItem item, {
  _FakeSuggestionRepository? repository,
  bool hasOpenStock = false,
  int? initialInventoryAmount,
}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      globalFoodServingSuggestionRepositoryProvider.overrideWithValue(
        repository ?? _FakeSuggestionRepository(),
      ),
      noOwnPortions,
    ],
  );
  addTearDown(container.dispose);
  final provider = inventoryItemEatSheetControllerProvider(
    item: item,
    names: _names,
    hasOpenStock: hasOpenStock,
    initialInventoryAmount: initialInventoryAmount,
  );
  container.listen(provider, (_, _) {});
  return (container: container, provider: provider);
}

void main() {
  test('a plan day goes into the request but not into the page', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)..setAmountText('120');
    final tomorrow = _now.add(const Duration(days: 1));

    final outcome = controller.submit(
      InventoryItemEatSheetIntent.logOnly,
      asPlan: true,
      planDays: [tomorrow],
    );

    final request = (outcome as InventoryItemEatSubmitted).result.request;
    expect(request.loggedAt.day, tomorrow.day);
    expect(request.isPlan, isTrue);
    // The main button keeps its label while the page closes.
    expect(container.read(provider).loggedAt, _now);
    expect(container.read(provider).isPlan, isFalse);
  });

  test('several plan days go into the request, the first is its day', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)..setAmountText('120');
    final days = [
      _now.add(const Duration(days: 1)),
      _now.add(const Duration(days: 3)),
    ];

    final outcome = controller.submit(
      InventoryItemEatSheetIntent.logOnly,
      asPlan: true,
      planDays: days,
    );

    final request = (outcome as InventoryItemEatSubmitted).result.request;
    expect(request.planDays, days);
    expect(request.isPlan, isTrue);
    expect(request.loggedAt.day, days.first.day);
    expect(container.read(provider).loggedAt, _now);
  });

  test('"Planen" with a past day at the top plans today', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)
      ..setAmountText('120')
      ..setLoggedDay(_now.subtract(const Duration(days: 6)));

    final outcome = controller.submit(
      InventoryItemEatSheetIntent.logOnly,
      asPlan: true,
    );

    final request = (outcome as InventoryItemEatSubmitted).result.request;
    expect(request.isPlan, isTrue);
    expect(request.planDays, isEmpty);
    expect(dateOnly(request.loggedAt), dateOnly(_now));
  });

  test('a rejected plan keeps the day at the top of the page', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)..setAmountText('');
    final tomorrow = _now.add(const Duration(days: 1));

    final outcome = controller.submit(
      InventoryItemEatSheetIntent.logOnly,
      asPlan: true,
      planDays: [tomorrow],
    );

    expect(outcome, isA<InventoryItemEatRejected>());
    // The page does not move to the picked day, so its plan button stays.
    expect(container.read(provider).loggedAt.day, _now.day);
  });

  test('submits a valid amount', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)..setAmountText('120');

    final outcome = controller.submit(InventoryItemEatSheetIntent.logOnly);

    expect(outcome, isA<InventoryItemEatSubmitted>());
    final request = (outcome as InventoryItemEatSubmitted).result.request;
    expect(request.inventoryAmount, 120);
    expect(request.loggedAt, _now);
  });

  test('rejects an amount above the stock and shows the error', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)..setAmountText('1001');

    final outcome = controller.submit(InventoryItemEatSheetIntent.logOnly);

    expect(outcome, isA<InventoryItemEatRejected>());
    expect(
      container.read(provider).errors,
      contains(InventoryItemEatSheetError.invalidInventoryAmount),
    );
  });

  test('opening the inedible part twice keeps it open', () {
    final (:container, :provider) = _setUp(_gramItem());
    container.read(provider.notifier)
      ..openInedible()
      ..openInedible();

    expect(container.read(provider).isInedibleExpanded, isTrue);
  });

  group('starts with', () {});

  test('logs a picked day at the current time of day', () {
    final (:container, :provider) = _setUp(_gramItem());

    container.read(provider.notifier).setLoggedDay(DateTime(2026, 5, 10));

    expect(container.read(provider).loggedAt, DateTime(2026, 5, 10, 12, 30));
  });

  test('leaving a plan day goes back to today', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)
      ..setLoggedDay(DateTime(2026, 5, 15))
      ..leavePlanDay();

    expect(container.read(provider).loggedAt, _now);

    controller
      ..setLoggedDay(DateTime(2026, 5, 10))
      ..leavePlanDay();

    expect(container.read(provider).loggedAt, DateTime(2026, 5, 10, 12, 30));
  });

  test('a typed amount empties the inedible part and its errors', () {
    final (:container, :provider) = _setUp(_gramItem());
    final controller = container.read(provider.notifier)
      ..setAmountText('120')
      ..setInedibleAmountText('abc')
      ..submit(InventoryItemEatSheetIntent.logOnly);
    expect(
      container.read(provider).errors,
      contains(InventoryItemEatSheetError.invalidInedibleAmount),
    );

    controller.setAmountText('20');

    final state = container.read(provider);
    expect(state.inedibleAmountText, '');
    expect(state.isInedibleExpanded, isFalse);
    expect(
      state.errors,
      isNot(contains(InventoryItemEatSheetError.invalidInedibleAmount)),
    );
    expect(
      state.errors,
      isNot(contains(InventoryItemEatSheetError.inedibleTooLarge)),
    );
  });
}
