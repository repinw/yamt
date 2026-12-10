import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/inventory/application/inventory_calorie_bridge_flow.dart';
import 'package:yamt/features/inventory/application/inventory_eat_service.dart';
import 'package:yamt/features/inventory/application/inventory_entry_delete_service.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_controller.dart';

import '../../../../helpers/fake_inventory_item_repository.dart';
import '../../../../helpers/household_members_overrides.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';

class _MockEatService extends Mock implements InventoryEatService;

class _MockDeleteService extends Mock implements InventoryEntryDeleteService;

final DateTime _now = DateTime.parse('2026-10-05T12:00:00Z');

InventoryItem _item() {
  return InventoryItem.create(
    id: 'waffles',
    name: 'Waffles',
    entryDate: _now,
    storeName: 'Aldi',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: 750,
    amountUnit: InventoryAmountUnit.gram,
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
    sourceInventoryItemId: 'waffles',
    sourceInventoryAmountToRestore: 250,
    loggedAt: _now,
    createdAt: _now,
    updatedAt: _now,
  );
}

ProviderContainer _container({List<Override> overrides = const []}) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

/// The Vorrat item with nutrition values, so that it can reach the editor.
InventoryItem _nutritionItem() => _item().copyWith(
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 215,
    per100Protein: 4,
    per100Carbs: 25,
    per100Fat: 10,
  ),
);

InventoryItemEatRequest _request() => InventoryItemEatRequest(
  inventoryAmount: 250,
  loggedAt: _now,
  mealType: MealType.lunch,
);

/// An eat that waits for the calorie editor and ends with [onConfirm] or
/// [onCancel].
InventoryEatNeedsEditor _editorOutcome({
  Future<InventoryEatOutcome> Function(CalorieEntry edited)? onConfirm,
  Future<void> Function()? onCancel,
}) {
  final item = _nutritionItem();
  return InventoryEatNeedsEditor(
    profile: InventoryCalorieBridgeFlow.buildProfileFromInventoryItem(item)!,
    inventoryContext: InventoryCalorieBridgeFlow.buildInventoryContext(
      item: item,
      request: _request(),
    ),
    confirm:
        onConfirm ??
        (edited) async => InventoryEatLogged(edited, takenAmount: 250),
    cancel: onCancel ?? () async {},
  );
}

typedef _Harness = ({
  ProviderContainer container,
  InventoryItemEatController eating,
  _MockEatService service,
  bool Function() serviceDisposed,
});

_Harness _harness() {
  final service = _MockEatService();
  var serviceDisposed = false;
  final container = _container(
    overrides: [
      inventoryEatServiceProvider.overrideWith((ref) {
        ref.onDispose(() => serviceDisposed = true);
        return service;
      }),
    ],
  );
  return (
    container: container,
    eating: container.read(inventoryItemEatControllerProvider.notifier),
    service: service,
    serviceDisposed: () => serviceDisposed,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(_item());
    registerFallbackValue(_request());
  });

  test('eat keeps the eat service alive until its write is done', () async {
    final harness = _harness();
    final write = Completer<InventoryEatOutcome>();
    when(
      () => harness.service.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    ).thenAnswer((_) => write.future);

    final outcome = harness.eating.eat(item: _item(), request: _request());
    await harness.container.pump();
    expect(harness.serviceDisposed(), isFalse);

    write.complete(const InventoryEatFailed(InventoryEatFailure.notSaved));
    expect(await outcome, isA<InventoryEatFailed>());
    await harness.container.pump();
    expect(harness.serviceDisposed(), isTrue);
    expect(
      harness.container.read(inventoryItemEatControllerProvider.exists),
      isFalse,
    );
  });

  test('eat hands the stock copy on to the service', () async {
    final harness = _harness();
    final shownCopy = _item().copyWith(currentAmount: 100);
    when(
      () => harness.service.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
        stock: any(named: 'stock'),
      ),
    ).thenAnswer(
      (_) async => const InventoryEatFailed(InventoryEatFailure.noStock),
    );

    await harness.eating.eat(
      item: _item(),
      request: _request(),
      stock: shownCopy,
    );

    final captured = verify(
      () => harness.service.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
        stock: captureAny(named: 'stock'),
      ),
    ).captured;
    expect(captured.single, same(shownCopy));
  });

  test('an eat that throws releases the service and the controller', () async {
    final harness = _harness();
    when(
      () => harness.service.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    ).thenThrow(StateError('eat failed'));

    await expectLater(
      harness.eating.eat(item: _item(), request: _request()),
      throwsStateError,
    );
    await harness.container.pump();

    expect(harness.serviceDisposed(), isTrue);
    expect(
      harness.container.read(inventoryItemEatControllerProvider.exists),
      isFalse,
    );
  });

  group('an eat that waits for the calorie editor', () {
    Future<InventoryEatNeedsEditor> startEdit(
      _Harness harness, {
      InventoryEatNeedsEditor? outcome,
    }) async {
      when(
        () => harness.service.eat(
          item: any(named: 'item'),
          request: any(named: 'request'),
        ),
      ).thenAnswer((_) async => outcome ?? _editorOutcome());
      final started = await harness.eating.eat(
        item: _item(),
        request: _request(),
      );
      // The eat page is gone: nothing listens to the controller any more.
      await harness.container.pump();
      return started as InventoryEatNeedsEditor;
    }

    test('keeps the controller and the service alive until confirm', () async {
      final harness = _harness();
      final editor = await startEdit(harness);

      expect(harness.serviceDisposed(), isFalse);
      expect(
        harness.container.read(inventoryItemEatControllerProvider.exists),
        isTrue,
      );

      final saved = await editor.confirm(_entry());
      await harness.container.pump();

      expect(saved, isA<InventoryEatLogged>());
      expect(harness.serviceDisposed(), isTrue);
      expect(
        harness.container.read(inventoryItemEatControllerProvider.exists),
        isFalse,
      );
    });

    test(
      'hands the editor the profile and the context of the service',
      () async {
        final harness = _harness();
        final inner = _editorOutcome();

        final editor = await startEdit(harness, outcome: inner);

        expect(editor.profile, inner.profile);
        expect(editor.inventoryContext, inner.inventoryContext);
      },
    );

    test('keeps both alive until cancel', () async {
      final harness = _harness();
      var cancelled = 0;
      final editor = await startEdit(
        harness,
        outcome: _editorOutcome(onCancel: () async => cancelled++),
      );
      expect(harness.serviceDisposed(), isFalse);

      await editor.cancel();
      await harness.container.pump();

      expect(cancelled, 1);
      expect(harness.serviceDisposed(), isTrue);
      expect(
        harness.container.read(inventoryItemEatControllerProvider.exists),
        isFalse,
      );
    });

    test('a confirm that fails ends the eat', () async {
      final harness = _harness();
      final editor = await startEdit(
        harness,
        outcome: _editorOutcome(
          onConfirm: (_) async =>
              const InventoryEatFailed(InventoryEatFailure.notSaved),
        ),
      );

      expect(await editor.confirm(_entry()), isA<InventoryEatFailed>());
      await harness.container.pump();

      expect(harness.serviceDisposed(), isTrue);
    });

    test('a confirm that throws ends the eat', () async {
      final harness = _harness();
      final editor = await startEdit(
        harness,
        outcome: _editorOutcome(onConfirm: (_) => throw StateError('save')),
      );

      await expectLater(editor.confirm(_entry()), throwsStateError);
      await harness.container.pump();

      expect(harness.serviceDisposed(), isTrue);
      expect(
        harness.container.read(inventoryItemEatControllerProvider.exists),
        isFalse,
      );
    });

    test('a cancel that throws still ends the eat', () async {
      final harness = _harness();
      final editor = await startEdit(
        harness,
        outcome: _editorOutcome(onCancel: () => throw StateError('cancel')),
      );

      await expectLater(editor.cancel(), throwsStateError);
      await harness.container.pump();

      expect(harness.serviceDisposed(), isTrue);
    });
  });

  test('an eat that plans or logs is over at once', () async {
    final harness = _harness();
    when(
      () => harness.service.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    ).thenAnswer((_) async => InventoryEatLogged(_entry(), takenAmount: 250));

    await harness.eating.eat(item: _item(), request: _request());
    await harness.container.pump();

    expect(harness.serviceDisposed(), isTrue);
  });

  test('undo deletes the entry and returns its stock', () async {
    final deleteService = _MockDeleteService();
    final entry = _entry();
    when(() => deleteService.delete(entry, restoreToInventory: true))
        .thenAnswer(
          (_) async =>
              const CalorieEntryDeleteResult.success(restoredToInventory: true),
        );
    final container = _container(
      overrides: [
        inventoryEntryDeleteServiceProvider.overrideWithValue(deleteService),
      ],
    );

    final undone = await container
        .read(inventoryItemEatControllerProvider.notifier)
        .undo(entry);

    expect(undone, isTrue);
    verify(() => deleteService.delete(entry, restoreToInventory: true))
        .called(1);
  });

  test('unplan deletes the plan and reloads the diary', () async {
    final plan = _entry();
    final plans = FakePlannedEntryRepository(plans: [plan]);
    final container = _container(
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(plans),
        firebaseAuthProvider.overrideWithValue(_MockFirebaseAuth()),
      ],
    );

    final undone = await container
        .read(inventoryItemEatControllerProvider.notifier)
        .unplan([plan]);

    expect(undone, isTrue);
    expect(plans.plans, isEmpty);
    expect(container.read(calorieOverviewRevisionProvider), 1);
  });

  test('a failed unplan keeps the plan and the diary', () async {
    final plan = _entry();
    final plans = FakePlannedEntryRepository(plans: [plan])
      ..writeShouldFail = true;
    final container = _container(
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(plans),
        firebaseAuthProvider.overrideWithValue(_MockFirebaseAuth()),
      ],
    );

    final undone = await container
        .read(inventoryItemEatControllerProvider.notifier)
        .unplan([plan]);

    expect(undone, isFalse);
    expect(plans.plans, [plan]);
    expect(container.read(calorieOverviewRevisionProvider), 0);
  });

  group('shownStock', () {
    ProviderContainer containerOf(FakeInventoryItemRepository vorrat) {
      return _container(
        overrides: [
          ...householdMembersOverrides(memberCount: 1),
          inventoryItemRepositoryProvider.overrideWithValue(vorrat),
        ],
      );
    }

    Future<InventoryItemEatController> loaded(List<InventoryItem> items) async {
      final container = containerOf(FakeInventoryItemRepository(items));
      final list = container.listen(inventoryItemsProvider.future, (_, _) {});
      await list.read();
      final eating = container.read(
        inventoryItemEatControllerProvider.notifier,
      );
      return eating;
    }

    InventoryItemEatController unloaded(FakeInventoryItemRepository vorrat) {
      return containerOf(vorrat)
          .read(inventoryItemEatControllerProvider.notifier);
    }

    test('is the item as the Vorrat list shows it', () async {
      final eating = await loaded([_item().copyWith(currentAmount: 100)]);

      expect((await eating.shownStock('waffles'))?.currentAmount, 100);
    });

    test('is null for an item the loaded list lacks', () async {
      final eating = await loaded([_item()]);

      expect(await eating.shownStock('other'), isNull);
    });

    test('reads the Vorrat while the list has not loaded', () async {
      final eating = unloaded(
        FakeInventoryItemRepository([_item().copyWith(currentAmount: 100)]),
      );

      expect((await eating.shownStock('waffles'))?.currentAmount, 100);
    });

    test('is null when the Vorrat lacks the item', () async {
      final eating = unloaded(FakeInventoryItemRepository([_item()]));

      expect(await eating.shownStock('other'), isNull);
    });

    test('is null when the read of the Vorrat throws', () async {
      final eating = unloaded(_ThrowingVorrat([_item()]));

      expect(await eating.shownStock('waffles'), isNull);
    });
  });
}

/// A Vorrat whose read of the newest stock fails.
class _ThrowingVorrat extends FakeInventoryItemRepository {
  new(super.items);

  @override
  Future<List<InventoryItem>> readAllForChange() async =>
      throw StateError('read failed');
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;
