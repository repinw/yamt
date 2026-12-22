import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_combined_eat_service.dart';
import 'package:yamt/features/inventory/application/inventory_eat_service.dart';
import 'package:yamt/features/inventory/application/inventory_plan_service.dart';
import 'package:yamt/features/inventory/application/inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

import '../../../helpers/recording_pending_consumption_store.dart';
import '../../calories/support/fake_calories_repositories.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

class _RecordingCommitStore implements InventoryCalorieEntryCommitStore {
  new({this.fails = false, this.throws = false});

  final bool fails;
  final bool throws;
  CalorieEntry? entry;
  List<PendingInventoryConsumption>? pendings;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    this.entry = entry;
    pendings = pendingConsumptions;
    if (throws) {
      throw StateError('write failed');
    }
    if (fails) {
      return null;
    }
    return [
      for (final pending in pendingConsumptions)
        InventoryCalorieEntryCommitResult(
          itemId: pending.itemId,
          quantity: 1,
          currentAmount: 100,
        ),
    ];
  }

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> saveEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async => null;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> deleteEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) => throw UnimplementedError();
}

final DateTime _now = DateTime.parse('2026-09-26T12:00:00Z');

InventoryItem _item(String id, String name, double kcal, {double? sugar}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: _now,
    storeName: 'Store',
    quantity: 1,
    initialAmount: 500,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: kcal,
      per100Protein: 10,
      per100Carbs: 20,
      per100Fat: 5,
      per100Sugar: sugar,
    ),
  );
}

/// A food: the item, [amount] of it, and the copy whose stock caps the
/// reservation ([item] itself unless [stock] is given).
(InventoryItem, InventoryItemEatRequest, InventoryItem) _food(
  InventoryItem item,
  int amount, {
  InventoryItem? stock,
}) {
  return (
    item,
    InventoryItemEatRequest(
      inventoryAmount: amount,
      loggedAt: _now,
      mealType: MealType.lunch,
    ),
    stock ?? item,
  );
}

typedef _Harness = ({
  InventoryCombinedEatService service,
  RecordingPendingConsumptionStore pendings,
  _RecordingCommitStore commitStore,
});

/// The combined eat service, built with a recording store of reservations
/// and a commit store that fails or throws when asked.
_Harness _harness({bool fails = false, bool throws = false}) {
  final commitStore = _RecordingCommitStore(fails: fails, throws: throws);
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final calorieLog = FakeCalorieLogRepository();
  addTearDown(calorieLog.dispose);
  final pendings = RecordingPendingConsumptionStore();
  final container = ProviderContainer(
    overrides: [
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
      calorieLogRepositoryProvider.overrideWithValue(calorieLog),
      firebaseAuthProvider.overrideWithValue(auth),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(container.dispose);
  final saver = container.read(calorieEntrySaverProvider);
  final eatService = InventoryEatService(
    saver: saver,
    commitStore: commitStore,
    pendings: pendings,
    planner: container.read(inventoryPlanServiceProvider),
    servings: container.read(inventoryServingSuggestionServiceProvider),
    userId: 'user-1',
    followIcon: (_) {},
    clock: () => _now,
  );
  return (
    service: InventoryCombinedEatService(
      saver: saver,
      eatService: eatService,
      pendings: pendings,
      userId: 'user-1',
      clock: () => _now,
    ),
    pendings: pendings,
    commitStore: commitStore,
  );
}

void main() {
  test('saves the foods as one entry with their stock sources', () async {
    final bread = _item('bread', 'Bread', 250, sugar: 2);
    // The stock holds only 50 g of the gouda of the wanted 60.
    final gouda = _item('gouda', 'Gouda', 361, sugar: 0);
    final harness = _harness();

    final eaten = await harness.service.save(
      foods: [
        _food(bread, 80),
        _food(gouda, 60, stock: gouda.copyWith(currentAmount: 50)),
      ],
      loggedAt: _now,
      mealType: MealType.lunch,
    );

    final entry = eaten?.entry;
    expect(entry?.name, 'Bread + Gouda');
    expect(entry?.isCombined, isTrue);
    expect(entry?.totalKcal, closeTo(250 * 0.8 + 361 * 0.6, 0.001));
    expect(entry?.nutrientDetails?.per100Sugar, closeTo(1.6, 0.001));
    expect(entry?.bundleComponents.map((c) => c.amountLabel), ['80 g', '60 g']);
    expect(entry?.bundleComponents.last.sourceInventoryItemId, 'gouda');
    expect(entry?.bundleComponents.last.sourceInventoryAmountToRestore, 50);
    expect(eaten?.taken.map((t) => (t.$1.id, t.$2)), [
      ('bread', 80),
      ('gouda', 50),
    ]);
    expect(harness.commitStore.pendings?.map((p) => p.itemId), [
      'bread',
      'gouda',
    ]);
    expect(harness.pendings.staged, hasLength(2));
    expect(harness.pendings.held, isEmpty);
  });

  test('returns null and releases every reservation when the write '
      'fails', () async {
    final bread = _item('bread', 'Bread', 250);
    final gouda = _item('gouda', 'Gouda', 361);
    final harness = _harness(fails: true);

    final eaten = await harness.service.save(
      foods: [_food(bread, 80), _food(gouda, 60)],
      loggedAt: _now,
      mealType: MealType.lunch,
    );

    expect(eaten, isNull);
    expect(harness.pendings.staged, hasLength(2));
    expect(harness.pendings.held, isEmpty);
  });

  test('releases every reservation when the write throws', () async {
    final bread = _item('bread', 'Bread', 250);
    final gouda = _item('gouda', 'Gouda', 361);
    final harness = _harness(throws: true);

    await expectLater(
      harness.service.save(
        foods: [_food(bread, 80), _food(gouda, 60)],
        loggedAt: _now,
        mealType: MealType.lunch,
      ),
      throwsStateError,
    );

    expect(harness.pendings.staged, hasLength(2));
    expect(harness.pendings.held, isEmpty);
  });

  test(
    'one food without stock saves nothing and releases the others',
    () async {
      final bread = _item('bread', 'Bread', 250);
      final gouda = _item('gouda', 'Gouda', 361);
      final harness = _harness();

      final eaten = await harness.service.save(
        foods: [
          _food(bread, 80),
          _food(gouda, 60, stock: gouda.copyWith(currentAmount: 0)),
        ],
        loggedAt: _now,
        mealType: MealType.lunch,
      );

      expect(eaten, isNull);
      expect(harness.commitStore.entry, isNull);
      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
    },
  );

  test('a food without nutrition throws after the reservations and releases '
      'them', () async {
    final bread = _item('bread', 'Bread', 250);
    final salt = InventoryItem.create(
      id: 'salt',
      name: 'Salt',
      entryDate: _now,
      storeName: 'Store',
      quantity: 1,
      initialAmount: 500,
      currentAmount: 500,
      amountUnit: InventoryAmountUnit.gram,
    );
    final harness = _harness();

    await expectLater(
      harness.service.save(
        foods: [_food(bread, 80), _food(salt, 5)],
        loggedAt: _now,
        mealType: MealType.lunch,
      ),
      throwsArgumentError,
    );

    expect(harness.commitStore.entry, isNull);
    expect(harness.pendings.staged, hasLength(2));
    expect(harness.pendings.held, isEmpty);
  });

  test('only items with nutrition values can be combined', () {
    final withNutrition = _item('bread', 'Bread', 250);
    final withoutNutrition = InventoryItem.create(
      id: 'salt',
      name: 'Salt',
      entryDate: _now,
      storeName: 'Store',
      quantity: 1,
    );

    expect(InventoryCombinedEatService.canCombine(withNutrition), isTrue);
    expect(InventoryCombinedEatService.canCombine(withoutNutrition), isFalse);
  });

  // Source: G15 / E52 (lib/core/widgets/CRITERIA.md).
  test('G15: each food of the entry has the icon of its own item', () async {
    const banane = ItemIcon(name: 'banane', generation: 1);
    const nothingFits = ItemIcon(name: null, generation: 1);
    InventoryItem withIcon(InventoryItem item, ItemIcon? icon) => item.copyWith(
      productSnapshot: item.productSnapshot.copyWith(icon: icon),
    );
    final harness = _harness();

    final eaten = await harness.service.save(
      foods: [
        _food(withIcon(_item('banana', 'Banana', 90), banane), 100),
        _food(_item('bread', 'Bread', 250), 80),
        _food(withIcon(_item('salt', 'Salt', 1), nothingFits), 5),
      ],
      loggedAt: _now,
      mealType: MealType.lunch,
    );

    final components = eaten!.entry.bundleComponents;
    expect(components.map((c) => c.name), ['Banana', 'Bread', 'Salt']);
    expect(components.map((c) => c.icon), [banane, null, nothingFits]);
    expect(harness.commitStore.entry?.bundleComponents.map((c) => c.icon), [
      banane,
      null,
      nothingFits,
    ]);
  });
}
