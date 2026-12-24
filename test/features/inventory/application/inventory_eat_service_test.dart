import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_product_cache_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_eat_service.dart';
import 'package:yamt/features/inventory/application/inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/application/inventory_plan_service.dart';
import 'package:yamt/features/inventory/application/inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

import '../../../helpers/recording_pending_consumption_store.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

class _RecordingCommitStore implements InventoryCalorieEntryCommitStore {
  new({this.fails = false, this.throws = false, this.gate});

  final bool fails;

  /// Whether the write throws.
  final bool throws;

  /// Holds the write open until it completes.
  final Future<void>? gate;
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
    await gate;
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
          currentAmount: 500,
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

typedef _Serving = ({double amount, ConsumedUnit unit, String? label});

/// Records the servings the eat service learns.
class _RecordingServings implements GlobalFoodServingSuggestionRepository {
  new({this.gate});

  /// Holds a recording open until it completes.
  final Future<void>? gate;
  final calls = <_Serving>[];

  /// Whether each recorded serving was shared with other users.
  final shares = <bool>[];

  /// Only the portions the user named.
  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async => const <ServingSizeSuggestion>[];

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async => const GlobalFoodServingSuggestionSet.empty();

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
    await gate;
    calls.add((amount: amount, unit: unit, label: label));
    shares.add(share);
  }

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

final DateTime _now = DateTime.parse('2026-10-05T12:00:00Z');

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 215,
  per100Protein: 4,
  per100Carbs: 25,
  per100Fat: 10,
);

InventoryItem _gramItem({GlobalFoodNutrition? nutrition = _nutrition}) {
  return InventoryItem.create(
    id: 'waffles',
    name: 'Waffles',
    barcode: '4061458029995',
    nutrition: nutrition,
    entryDate: _now,
    storeName: 'Aldi',
    quantity: 2,
    initialQuantity: 2,
    initialAmount: 1000,
    currentAmount: 750,
    amountUnit: InventoryAmountUnit.gram,
  );
}

InventoryItem _pieceItem() {
  return InventoryItem.create(
    id: 'eggs',
    name: 'Eggs',
    nutrition: _nutrition,
    entryDate: _now,
    storeName: 'Aldi',
    quantity: 6,
  );
}

CalorieEntry _entry() {
  return CalorieEntry.create(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Waffles',
    mealType: MealType.lunch,
    consumedAmount: 250,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 215,
    per100Protein: 4,
    per100Carbs: 25,
    per100Fat: 10,
    loggedAt: _now,
    createdAt: _now,
    updatedAt: _now,
  );
}

InventoryItemEatRequest _request(int amount) {
  return InventoryItemEatRequest(
    inventoryAmount: amount,
    loggedAt: _now,
    mealType: MealType.lunch,
  );
}

/// A request for the calorie editor: 200 ml of a food stocked in grams, or
/// 5 portions of 40 ml named "Scheibe" when [portionCount] is given.
InventoryItemEatRequest _editorRequest(
  int amount, {
  DateTime? loggedAt,
  double? portionCount,
}) {
  return InventoryItemEatRequest(
    inventoryAmount: amount,
    loggedAt: loggedAt ?? _now,
    mealType: MealType.lunch,
    calorieAmount: portionCount == null ? 200 : portionCount * 40,
    calorieUnit: ConsumedUnit.milliliters,
    portionBaseAmount: portionCount == null ? null : 40,
    portionBaseUnit: portionCount == null ? null : ConsumedUnit.milliliters,
    portionCount: portionCount,
    portionLabel: portionCount == null ? null : 'Scheibe',
  );
}

typedef _Harness = ({
  ProviderContainer container,
  InventoryEatService service,
  RecordingPendingConsumptionStore pendings,
  FakeCalorieProductCacheRepository productCache,
  _RecordingServings servings,
});

_Harness _harness(
  _RecordingCommitStore commitStore, {
  _RecordingServings? servings,
  bool signedIn = true,
  List<Override> overrides = const <Override>[],
  void Function(CalorieEntry entry)? followIcon,
}) {
  final learned = servings ?? _RecordingServings();
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(signedIn ? user : null);
  final calorieLog = FakeCalorieLogRepository();
  addTearDown(calorieLog.dispose);
  final pendings = RecordingPendingConsumptionStore();
  final productCache = FakeCalorieProductCacheRepository();
  final container = ProviderContainer(
    overrides: [
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
      calorieLogRepositoryProvider.overrideWithValue(calorieLog),
      calorieProductCacheRepositoryProvider.overrideWithValue(productCache),
      firebaseAuthProvider.overrideWithValue(auth),
      clockProvider.overrideWithValue(() => _now),
      globalFoodServingSuggestionRepositoryProvider.overrideWithValue(learned),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  // Built by hand so that the store of reservations is the recording one.
  final service = InventoryEatService(
    saver: container.read(calorieEntrySaverProvider),
    commitStore: commitStore,
    pendings: pendings,
    planner: container.read(inventoryPlanServiceProvider),
    servings: container.read(inventoryServingSuggestionServiceProvider),
    userId: signedIn ? 'user-1' : null,
    followIcon: followIcon ?? (_) {},
    clock: () => _now,
  );
  return (
    container: container,
    service: service,
    pendings: pendings,
    productCache: productCache,
    servings: learned,
  );
}

void main() {
  group('eat', () {
    test('saves the entry and the stock change in one write', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);
      final finalized = <InventoryPendingConsumptionFinalized>[];
      harness.pendings.finalizations.listen(finalized.add);

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(250),
      );

      final logged = outcome as InventoryEatLogged;
      final entry = logged.entry;
      expect(logged.takenAmount, 250);
      expect(entry.name, 'Waffles');
      expect(entry.userId, 'user-1');
      expect(entry.mealType, MealType.lunch);
      expect(entry.consumedAmount, 250);
      expect(entry.consumedUnit, ConsumedUnit.grams);
      expect(entry.sourceInventoryItemId, 'waffles');
      expect(entry.sourceInventoryAmountToRestore, 250);
      expect(entry.createdAt, _now);
      expect(commitStore.entry?.id, entry.id);
      final pending = harness.pendings.staged.single;
      expect(commitStore.pendings?.single.id, pending.id);
      expect(harness.pendings.held, isEmpty);
      expect(finalized.single.itemId, 'waffles');
      expect(finalized.single.currentAmount, 500);
    });

    test('restores what the stock gave, not what was asked', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(900),
      );

      final logged = outcome as InventoryEatLogged;
      expect(logged.entry.consumedAmount, 900);
      expect(logged.entry.sourceInventoryAmountToRestore, 750);
      expect(logged.takenAmount, 750);
    });

    test('reserves at most what the given stock copy holds', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);

      // The item holds 750 g, the copy that the caller shows 100 g.
      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(250),
        stock: _gramItem().copyWith(currentAmount: 100),
      );

      final logged = outcome as InventoryEatLogged;
      expect(logged.takenAmount, 100);
      expect(logged.entry.sourceInventoryAmountToRestore, 100);
      expect(commitStore.pendings?.single.amount, 100);
    });

    test(
      'a failed write releases the stock and reports no new stock',
      () async {
        final harness = _harness(_RecordingCommitStore(fails: true));
        final finalized = <InventoryPendingConsumptionFinalized>[];
        harness.pendings.finalizations.listen(finalized.add);

        final outcome = await harness.service.eat(
          item: _gramItem(),
          request: _request(250),
        );

        expect(
          (outcome as InventoryEatFailed).failure,
          InventoryEatFailure.notSaved,
        );
        expect(harness.pendings.staged, hasLength(1));
        expect(harness.pendings.held, isEmpty);
        expect(finalized, isEmpty);
      },
    );

    test('a write that throws releases the stock', () async {
      final harness = _harness(_RecordingCommitStore(throws: true));

      await expectLater(
        harness.service.eat(item: _gramItem(), request: _request(250)),
        throwsStateError,
      );

      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
    });

    test('an item without nutrition fails and releases its stock', () async {
      final commitStore = _RecordingCommitStore();
      final item = _gramItem(nutrition: null);
      final harness = _harness(commitStore);

      final outcome = await harness.service.eat(
        item: item,
        request: _request(250),
      );

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.noNutrition,
      );
      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
      expect(commitStore.entry, isNull);
    });

    test('without a signed-in user nothing is saved and the stock is '
        'released', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore, signedIn: false);

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(250),
      );

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.notSaved,
      );
      expect(commitStore.entry, isNull);
      expect(harness.pendings.held, isEmpty);
    });

    test('a portion in another unit than the stock needs the editor and '
        'keeps the stock reserved', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _editorRequest(250),
      );

      final editor = outcome as InventoryEatNeedsEditor;
      expect(editor.profile.name, 'Waffles');
      expect(editor.inventoryContext.consumedUnit, ConsumedUnit.milliliters);
      expect(editor.inventoryContext.inventoryAmountToRestore, 250);
      expect(harness.pendings.held, hasLength(1));
      expect(commitStore.entry, isNull);
    });

    test('a later day saves a plan and releases the stock', () async {
      final commitStore = _RecordingCommitStore();
      final plans = FakePlannedEntryRepository();
      final harness = _harness(
        commitStore,
        overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
      );
      final finalized = <InventoryPendingConsumptionFinalized>[];
      harness.pendings.finalizations.listen(finalized.add);
      final tomorrow = _now.add(const Duration(days: 1));

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: InventoryItemEatRequest(
          inventoryAmount: 250,
          loggedAt: tomorrow,
          mealType: MealType.dinner,
        ),
      );

      final plan = (outcome as InventoryEatPlanned).entries.single;
      expect(plans.plans, [plan]);
      expect(plan.loggedAt, tomorrow);
      expect(plan.consumedAmount, 250);
      expect(plan.sourceInventoryItemId, 'waffles');
      // Kept for the accept, which takes the stock then.
      expect(plan.sourceInventoryAmountToRestore, 250);
      expect(commitStore.entry, isNull);
      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
      expect(finalized, isEmpty);
      expect(harness.container.read(calorieOverviewRevisionProvider), 1);
    });

    test('an explicit plan on today saves a plan', () async {
      final commitStore = _RecordingCommitStore();
      final plans = FakePlannedEntryRepository();
      final harness = _harness(
        commitStore,
        overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
      );

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: InventoryItemEatRequest(
          inventoryAmount: 250,
          loggedAt: _now,
          mealType: MealType.dinner,
          isPlan: true,
        ),
      );

      expect(outcome, isA<InventoryEatPlanned>());
      expect(plans.plans, hasLength(1));
      expect(commitStore.entry, isNull);
      expect(harness.pendings.held, isEmpty);
    });

    test('a failed plan releases the stock and throws', () async {
      final plans = FakePlannedEntryRepository()..writeShouldFail = true;
      final harness = _harness(
        _RecordingCommitStore(),
        overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
      );

      await expectLater(
        harness.service.eat(
          item: _gramItem(),
          request: InventoryItemEatRequest(
            inventoryAmount: 250,
            loggedAt: _now.add(const Duration(days: 1)),
            mealType: MealType.dinner,
          ),
        ),
        throwsStateError,
      );

      expect(plans.plans, isEmpty);
      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
      expect(harness.container.read(calorieOverviewRevisionProvider), 0);
    });

    test('a later day that needs the editor cannot be planned', () async {
      final plans = FakePlannedEntryRepository();
      final harness = _harness(
        _RecordingCommitStore(),
        overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
      );

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _editorRequest(
          250,
          loggedAt: _now.add(const Duration(days: 1)),
        ),
      );

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.cannotPlan,
      );
      expect(plans.plans, isEmpty);
      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
    });

    test('an eat that throws releases its stock', () async {
      final harness = _harness(_RecordingCommitStore());

      // A piece item needs a calorie portion; without one the eat throws.
      await expectLater(
        harness.service.eat(item: _pieceItem(), request: _request(2)),
        throwsStateError,
      );

      expect(harness.pendings.staged, hasLength(1));
      expect(harness.pendings.held, isEmpty);
    });

    test(
      'an item with no stock fails with no stock and saves nothing',
      () async {
        final commitStore = _RecordingCommitStore();
        final harness = _harness(commitStore);

        final outcome = await harness.service.eat(
          item: _gramItem().copyWith(currentAmount: 0),
          request: _request(250),
        );

        expect(
          (outcome as InventoryEatFailed).failure,
          InventoryEatFailure.noStock,
        );
        expect(harness.pendings.staged, isEmpty);
        expect(commitStore.entry, isNull);
      },
    );

    test('a stock copy with nothing left fails with no stock though the item '
        'holds some', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(250),
        stock: _gramItem().copyWith(currentAmount: 0),
      );

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.noStock,
      );
      expect(harness.pendings.staged, isEmpty);
      expect(commitStore.entry, isNull);
    });

    test('an amount below 1 fails with no stock', () async {
      final harness = _harness(_RecordingCommitStore());

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(0),
      );

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.noStock,
      );
      expect(harness.pendings.staged, isEmpty);
    });

    test('the stock is reserved before the plan check', () async {
      final plans = FakePlannedEntryRepository();
      final harness = _harness(
        _RecordingCommitStore(),
        overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
      );

      final outcome = await harness.service.eat(
        item: _gramItem().copyWith(currentAmount: 0),
        request: InventoryItemEatRequest(
          inventoryAmount: 250,
          loggedAt: _now.add(const Duration(days: 1)),
          mealType: MealType.dinner,
        ),
      );

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.noStock,
      );
      expect(plans.plans, isEmpty);
    });
  });

  test('a write that lands after its stock was released still reports the '
      'new stock', () async {
    final gate = Completer<void>();
    final harness = _harness(_RecordingCommitStore(gate: gate.future));
    final finalized = <InventoryPendingConsumptionFinalized>[];
    harness.pendings.finalizations.listen(finalized.add);

    final logged = harness.service.eat(
      item: _gramItem(),
      request: _request(250),
    );
    await pumpEventQueue();
    final pending = harness.pendings.staged.single;
    await harness.pendings.discard(pending.id);
    gate.complete();

    expect(await logged, isA<InventoryEatLogged>());
    expect(finalized.single.id, pending.id);
    expect(finalized.single.currentAmount, 500);
  });

  group('the editor outcome', () {
    Future<InventoryEatNeedsEditor> startEdit(
      _Harness harness, {
      double? portionCount,
    }) async {
      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _editorRequest(250, portionCount: portionCount),
      );
      return outcome as InventoryEatNeedsEditor;
    }

    CalorieEntry edited({double? amount}) => _entry().copyWith(
      consumedUnit: ConsumedUnit.milliliters,
      consumedAmount: amount ?? 200,
    );

    test('confirm saves the edited entry with its Vorrat source and stock '
        'and ends the reservation', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);
      final editor = await startEdit(harness);

      final outcome = await editor.confirm(edited());

      final logged = outcome as InventoryEatLogged;
      expect(logged.takenAmount, 250);
      expect(logged.entry.sourceInventoryItemId, 'waffles');
      expect(logged.entry.sourceInventoryAmountToRestore, 250);
      expect(commitStore.entry?.sourceInventoryItemId, 'waffles');
      expect(
        commitStore.pendings?.single.id,
        harness.pendings.staged.single.id,
      );
      expect(harness.pendings.held, isEmpty);
    });

    test(
      'confirm keeps the barcode of the item for the scan override',
      () async {
        final harness = _harness(_RecordingCommitStore());
        final editor = await startEdit(harness);

        await editor.confirm(edited());
        await pumpEventQueue();

        // The saver keeps the edit of a scanned food only when it gets the
        // barcode source, which `confirm` has to pass on.
        expect(harness.productCache.overrides.keys, ['4061458029995']);
        expect(harness.productCache.savedOverrideReasons, [
          'user_edit_after_scan',
        ]);
      },
    );

    test('confirm for a food without barcode saves no scan override', () async {
      final harness = _harness(_RecordingCommitStore());
      final item = _gramItem().copyWith(barcode: null);
      final outcome = await harness.service.eat(
        item: item,
        request: _editorRequest(250),
      );

      await (outcome as InventoryEatNeedsEditor).confirm(edited());
      await pumpEventQueue();

      expect(harness.productCache.overrides, isEmpty);
    });

    test('confirm with a failed save releases the stock', () async {
      final harness = _harness(_RecordingCommitStore(fails: true));
      final editor = await startEdit(harness);

      final outcome = await editor.confirm(edited());

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.notSaved,
      );
      expect(harness.pendings.held, isEmpty);
    });

    test('confirm with a save that throws releases the stock', () async {
      final harness = _harness(_RecordingCommitStore(throws: true));
      final editor = await startEdit(harness);

      await expectLater(editor.confirm(edited()), throwsStateError);

      expect(harness.pendings.held, isEmpty);
    });

    test('confirm after the stock was released saves nothing', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);
      final editor = await startEdit(harness);
      await harness.pendings.discard(harness.pendings.staged.single.id);

      final outcome = await editor.confirm(edited());

      expect(
        (outcome as InventoryEatFailed).failure,
        InventoryEatFailure.notSaved,
      );
      expect(commitStore.entry, isNull);
    });

    test('cancel releases the stock and saves nothing', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);
      final editor = await startEdit(harness);
      expect(harness.pendings.held, hasLength(1));

      await editor.cancel();

      expect(harness.pendings.held, isEmpty);
      expect(commitStore.entry, isNull);
    });
  });

  group('learned serving', () {
    test('an eat records its amount as the next serving', () async {
      final harness = _harness(_RecordingCommitStore());

      await harness.service.eat(item: _gramItem(), request: _request(250));
      await pumpEventQueue();

      expect(harness.servings.calls, [
        (amount: 250.0, unit: ConsumedUnit.grams, label: null),
      ]);
    });

    test('an AI meal keeps its serving to its user (#701)', () async {
      final meal = _gramItem().copyWith(aiEstimated: true);
      final harness = _harness(_RecordingCommitStore());

      await harness.service.eat(item: meal, request: _request(250));
      await pumpEventQueue();

      expect(harness.servings.shares, [false]);
    });

    test('an untouched portion is learned with its label', () async {
      final harness = _harness(_RecordingCommitStore());
      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _editorRequest(250, portionCount: 5),
      );

      final saved = await (outcome as InventoryEatNeedsEditor).confirm(
        _entry().copyWith(
          consumedUnit: ConsumedUnit.milliliters,
          consumedAmount: 200,
        ),
      );
      await pumpEventQueue();

      final entry = (saved as InventoryEatLogged).entry;
      expect(entry.portionAmount, 40);
      expect(entry.portionLabel, 'Scheibe');
      expect(harness.servings.calls, [
        (amount: 40.0, unit: ConsumedUnit.milliliters, label: 'Scheibe'),
      ]);
    });

    test('an amount edited off the portion is learned without it', () async {
      final harness = _harness(_RecordingCommitStore());
      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _editorRequest(250, portionCount: 5),
      );

      final saved = await (outcome as InventoryEatNeedsEditor).confirm(
        _entry().copyWith(
          consumedUnit: ConsumedUnit.milliliters,
          consumedAmount: 120,
        ),
      );
      await pumpEventQueue();

      expect((saved as InventoryEatLogged).entry.portionAmount, isNull);
      expect(harness.servings.calls, [
        (amount: 120.0, unit: ConsumedUnit.milliliters, label: null),
      ]);
    });

    test('a failed save learns nothing', () async {
      final harness = _harness(_RecordingCommitStore(fails: true));

      await harness.service.eat(item: _gramItem(), request: _request(250));
      await pumpEventQueue();

      expect(harness.servings.calls, isEmpty);
    });

    test('the eat does not wait for the serving to be recorded', () async {
      final recording = Completer<void>();
      final harness = _harness(
        _RecordingCommitStore(),
        servings: _RecordingServings(gate: recording.future),
      );

      final outcome = await harness.service.eat(
        item: _gramItem(),
        request: _request(250),
      );

      expect(outcome, isA<InventoryEatLogged>());
      expect(harness.servings.calls, isEmpty);
      recording.complete();
    });
  });

  // Source: G15 / E52 (lib/core/widgets/CRITERIA.md): an entry takes the icon
  // of its Vorrat item along; a plan too.
  group('G15: the entry takes the icon of its item', () {
    const banane = ItemIcon(name: 'banane', generation: 1);
    const nothingFits = ItemIcon(name: null, generation: 1);

    InventoryItem withIcon(ItemIcon? icon) => _gramItem().copyWith(
      productSnapshot: _gramItem().productSnapshot.copyWith(icon: icon),
    );

    test('G15: an eaten item saves its entry with the icon', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);

      final outcome = await harness.service.eat(
        item: withIcon(banane),
        request: _request(250),
      );

      expect((outcome as InventoryEatLogged).entry.icon, banane);
      expect(commitStore.entry?.icon, banane);
    });

    test('G15: an entry edited in the editor keeps the icon', () async {
      final commitStore = _RecordingCommitStore();
      final harness = _harness(commitStore);

      final outcome = await harness.service.eat(
        item: withIcon(banane),
        request: _editorRequest(250),
      );
      final saved = await (outcome as InventoryEatNeedsEditor).confirm(
        _entry().copyWith(
          consumedUnit: ConsumedUnit.milliliters,
          consumedAmount: 200,
        ),
      );

      expect((saved as InventoryEatLogged).entry.icon, banane);
      expect(commitStore.entry?.icon, banane);
    });

    test('G15: a plan has the icon of the item', () async {
      final plans = FakePlannedEntryRepository();
      final harness = _harness(
        _RecordingCommitStore(),
        overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
      );

      final outcome = await harness.service.eat(
        item: withIcon(banane),
        request: InventoryItemEatRequest(
          inventoryAmount: 250,
          loggedAt: _now.add(const Duration(days: 1)),
          mealType: MealType.dinner,
        ),
      );

      expect((outcome as InventoryEatPlanned).entries.single.icon, banane);
      expect(plans.plans.single.icon, banane);
    });

    test('G15: an item without an icon gives an entry without one and the '
        'saved entry goes to followIcon once', () async {
      final commitStore = _RecordingCommitStore();
      final followed = <CalorieEntry>[];
      final harness = _harness(commitStore, followIcon: followed.add);

      final outcome = await harness.service.eat(
        item: withIcon(null),
        request: _request(250),
      );

      final entry = (outcome as InventoryEatLogged).entry;
      expect(entry.icon, isNull);
      expect(commitStore.entry?.icon, isNull);
      expect(followed.map((e) => e.id), [entry.id]);
    });

    test('G15: nothing fits is stored as it is and does no harm', () async {
      final commitStore = _RecordingCommitStore();
      final followed = <CalorieEntry>[];
      final harness = _harness(commitStore, followIcon: followed.add);

      final outcome = await harness.service.eat(
        item: withIcon(nothingFits),
        request: _request(250),
      );

      final entry = (outcome as InventoryEatLogged).entry;
      expect(entry.icon, nothingFits);
      expect(commitStore.entry?.icon, nothingFits);
      expect(followed.map((e) => e.id), [entry.id]);
    });

    test('G15: a failed save hands nothing to followIcon', () async {
      final followed = <CalorieEntry>[];
      final harness = _harness(
        _RecordingCommitStore(fails: true),
        followIcon: followed.add,
      );

      await harness.service.eat(item: withIcon(null), request: _request(250));

      expect(followed, isEmpty);
    });
  });
}
