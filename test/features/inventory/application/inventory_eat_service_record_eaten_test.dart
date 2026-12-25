import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_eat_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/application/inventory_plan_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

// recordEaten: every way of eating a food remembers what was eaten, with the
// portion it was counted in (K105 "Zuletzt", K110), unless it is a meal, a
// recipe, a quick entry or pieces of an unknown weight.

class _Commit extends Mock implements InventoryCalorieEntryCommitStore;

class _Pendings extends Mock implements InventoryPendingConsumptionStore;

class _Planner extends Mock implements InventoryPlanService;

typedef _Recorded = ({
  String fingerprint,
  String? globalFoodItemId,
  double amount,
  double totalAmount,
  ConsumedUnit unit,
  String? label,
  DateTime selectedAt,
  bool share,
});

class _Servings implements GlobalFoodServingSuggestionRepository {
  final recorded = <_Recorded>[];
  bool fails = false;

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
    if (fails) throw StateError('no connection');
    recorded.add((
      fingerprint: foodFingerprint,
      globalFoodItemId: globalFoodItemId,
      amount: amount,
      totalAmount: totalAmount,
      unit: unit,
      label: label,
      selectedAt: selectedAt,
      share: share,
    ));
  }

  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async => const [];

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async => const GlobalFoodServingSuggestionSet.empty();

  @override
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) async {}

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) async {}
}

final _now = DateTime(2026, 12, 12, 12);

InventoryEatService _service(_Servings servings) => InventoryEatService(
  saver: (entry, {persistEntry, scannedSourceRef}) async => true,
  commitStore: _Commit(),
  pendings: _Pendings(),
  planner: _Planner(),
  servings: InventoryServingSuggestionService(servings, logger: _noLog),
  userId: 'user-1',
  followIcon: (_) {},
  clock: () => _now,
);

void _noLog(
  String message, {
  String? name,
  Object? error,
  StackTrace? stackTrace,
}) {}

CalorieEntry _entry({
  String name = 'Skyr',
  String? brand,
  double amount = 250,
  ConsumedUnit unit = ConsumedUnit.grams,
  double? portionAmount,
  String? portionLabel,
  double kcal = 60,
}) {
  final entry = CalorieEntry.create(
    id: 'e1',
    userId: 'user-1',
    name: name,
    brand: brand,
    mealType: MealType.lunch,
    consumedAmount: amount,
    consumedUnit: unit,
    per100Kcal: kcal,
    per100Protein: kcal == 0 ? 0 : 10,
    per100Carbs: kcal == 0 ? 0 : 4,
    per100Fat: kcal == 0 ? 0 : 0.2,
    loggedAt: _now,
    createdAt: _now,
    updatedAt: _now,
  );
  return entry.copyWith(
    portionAmount: portionAmount,
    portionLabel: portionLabel,
  );
}

InventoryItem _item({
  double? pieceWeight,
  bool aiEstimated = false,
  String? globalId,
}) => InventoryItem.create(
  id: 'skyr',
  name: 'Skyr',
  entryDate: DateTime(2026, 11),
  storeName: 'Aldi',
  quantity: 1,
  initialAmount: 1000,
  currentAmount: 1000,
  amountUnit: InventoryAmountUnit.gram,
  servingSize: pieceWeight == null ? null : '${pieceWeight.round()} g',
  servingQuantity: pieceWeight,
  servingQuantityUnit: pieceWeight == null ? null : 'g',
  globalFoodItemId: globalId,
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 60,
  ),
).copyWith(aiEstimated: aiEstimated);

void main() {
  late _Servings servings;
  late InventoryEatService service;

  setUp(() {
    servings = _Servings();
    service = _service(servings);
  });

  test('a plain amount is remembered as it is, with no portion name', () async {
    service.recordEaten(_entry());
    await pumpEventQueue();

    final recorded = servings.recorded.single;
    expect(recorded.amount, 250);
    expect(recorded.totalAmount, 250);
    expect(recorded.unit, ConsumedUnit.grams);
    expect(recorded.label, isNull);
    expect(recorded.selectedAt, _now);
    expect(recorded.share, isFalse);
  });

  test('an amount counted in a portion is remembered with the portion: its '
      'weight, the total and its name', () async {
    service.recordEaten(
      _entry(amount: 180, portionAmount: 90, portionLabel: 'Klein'),
    );
    await pumpEventQueue();

    final recorded = servings.recorded.single;
    expect(recorded.amount, 90);
    expect(recorded.totalAmount, 180);
    expect(recorded.label, 'Klein');
  });

  test('the food is told by its item, else by the name and brand of the '
      'entry', () async {
    final item = _item(globalId: 'off-skyr');
    service
      ..recordEaten(_entry(brand: 'Arla'), item: item)
      ..recordEaten(_entry(brand: 'Arla'));
    await pumpEventQueue();

    expect(servings.recorded, hasLength(2));
    expect(servings.recorded[0].fingerprint, item.resolvedFoodFingerprint);
    expect(servings.recorded[0].globalFoodItemId, 'off-skyr');
    expect(
      servings.recorded[1].fingerprint,
      computeFoodFingerprint(name: 'Skyr', brand: 'Arla'),
    );
    expect(servings.recorded[1].globalFoodItemId, isNull);
  });

  test('the weight of one piece is shared with others, other portions and '
      'plain amounts are not', () async {
    final item = _item(pieceWeight: 60);
    service
      ..recordEaten(
        _entry(amount: 60, portionAmount: 60, portionLabel: 'Stück'),
        item: item,
      )
      ..recordEaten(
        _entry(amount: 150, portionAmount: 150, portionLabel: 'Schüssel'),
        item: item,
      )
      ..recordEaten(_entry(amount: 60), item: item);
    await pumpEventQueue();

    expect(servings.recorded.map((r) => r.share), [true, false, false]);
  });

  test('a private food (AI estimate) shares nothing', () async {
    final item = _item(pieceWeight: 60, aiEstimated: true);
    service.recordEaten(
      _entry(amount: 60, portionAmount: 60, portionLabel: 'Stück'),
      item: item,
    );
    await pumpEventQueue();

    expect(servings.recorded.single.share, isFalse);
  });

  group('what is not remembered', () {
    test('nothing eaten', () async {
      service.recordEaten(_entry(amount: 0));
      await pumpEventQueue();
      expect(servings.recorded, isEmpty);
    });

    test('a quick entry', () async {
      service.recordEaten(
        buildQuickCalorieEntry(
          id: 'q',
          userId: 'user-1',
          name: 'Kuchen',
          mealType: MealType.lunch,
          loggedAt: _now,
          now: _now,
          kcal: 300,
        ),
      );
      await pumpEventQueue();
      expect(servings.recorded, isEmpty);
    });

    test('a meal of several foods', () async {
      service.recordEaten(
        CalorieEntry.bundle(
          id: 'b',
          userId: 'user-1',
          name: 'Chili',
          mealType: MealType.lunch,
          totalKcal: 400,
          totalProtein: 20,
          totalCarbs: 40,
          totalFat: 10,
          bundleSourcePreparedMealId: 'chili',
          bundleConsumedPortions: 1,
          bundleTotalPortions: 3,
          bundleComponents: const [
            CalorieEntryBundleComponent(
              name: 'Bohnen',
              amountLabel: '80 g',
              totalKcal: 84,
              totalProtein: 6,
              totalCarbs: 12,
              totalFat: 0.4,
            ),
          ],
          loggedAt: _now,
          createdAt: _now,
          updatedAt: _now,
        ),
      );
      await pumpEventQueue();
      expect(servings.recorded, isEmpty);
    });

    test('pieces of an unknown weight (1 piece, no kcal)', () async {
      service.recordEaten(
        _entry(
          name: 'Eier',
          amount: 1,
          portionAmount: 1,
          portionLabel: 'Stück',
          kcal: 0,
        ),
      );
      await pumpEventQueue();
      expect(servings.recorded, isEmpty);
    });
  });

  test('a failed recording never fails the eat: it is only logged', () async {
    servings.fails = true;

    service.recordEaten(_entry());
    await pumpEventQueue();

    expect(servings.recorded, isEmpty);
  });
}
