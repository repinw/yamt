import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_plan_service.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

import '../../calories/support/fake_planned_entry_repository.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// Fails the n-th save and every delete after it can be made to fail too.
class _FailsOnNthSave extends FakePlannedEntryRepository {
  new(this.failingSave);

  final int failingSave;
  int saves = 0;

  @override
  Future<void> savePlannedEntry(CalorieEntry entry) async {
    saves += 1;
    if (saves == failingSave) {
      throw StateError('Plan write failed.');
    }
    await super.savePlannedEntry(entry);
  }
}

final DateTime _now = DateTime(2026, 12, 9, 12);

InventoryItem _oats({GlobalFoodNutrition? nutrition = _nutrition}) {
  return InventoryItem.create(
    id: 'oats',
    name: 'Oats',
    nutrition: nutrition,
    entryDate: _now,
    storeName: 'Aldi',
    quantity: 1,
    initialAmount: 500,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
  );
}

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 362,
  per100Protein: 13,
  per100Carbs: 59,
  per100Fat: 7,
);

InventoryItemEatRequest _request({
  List<DateTime> planDays = const [],
  DateTime? loggedAt,
  bool isPlan = true,
  MealType mealType = MealType.lunch,
}) {
  return InventoryItemEatRequest(
    inventoryAmount: 60,
    loggedAt: loggedAt ?? _now,
    mealType: mealType,
    isPlan: isPlan,
    planDays: planDays,
  );
}

({ProviderContainer container, InventoryPlanService service}) _harness(
  FakePlannedEntryRepository plans, {
  bool signedIn = true,
}) {
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(signedIn ? user : null);
  final container = ProviderContainer(
    overrides: [
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      firebaseAuthProvider.overrideWithValue(auth),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(container.dispose);
  final subscription = container.listen(
    inventoryPlanServiceProvider,
    (_, _) {},
  );
  addTearDown(subscription.close);
  return (container: container, service: subscription.read());
}

void main() {
  final days = [
    DateTime(2026, 12, 10),
    DateTime(2026, 12, 12),
    DateTime(2026, 12, 15),
  ];

  test('one plan per picked day with the amount, meal and item', () async {
    final plans = FakePlannedEntryRepository();
    final harness = _harness(plans);

    final outcome = await harness.service.plan(
      item: _oats(),
      request: _request(planDays: days, mealType: MealType.dinner),
    );

    final entries = (outcome as InventoryEatPlanned).entries;
    expect([for (final e in entries) e.loggedAt.day], [10, 12, 15]);
    expect(plans.plans, hasLength(3));
    expect({for (final e in entries) e.id}, hasLength(3));
    for (final entry in entries) {
      expect(entry.consumedAmount, 60);
      expect(entry.mealType, MealType.dinner);
      expect(entry.sourceInventoryItemId, 'oats');
      expect(entry.userId, 'user-1');
    }
    expect(harness.container.read(calorieOverviewRevisionProvider), 1);
  });

  test('without picked days it plans once on the day of the request', () async {
    final plans = FakePlannedEntryRepository();
    final harness = _harness(plans);

    final outcome = await harness.service.plan(
      item: _oats(),
      request: _request(),
    );

    final entries = (outcome as InventoryEatPlanned).entries;
    expect(entries, hasLength(1));
    expect(plans.plans, entries);
    expect(entries.single.loggedAt, _now);
  });

  test('a past day plans today, each day once', () async {
    final plans = FakePlannedEntryRepository();
    final harness = _harness(plans);

    final outcome = await harness.service.plan(
      item: _oats(),
      request: _request(
        planDays: [
          DateTime(2026, 12, 2),
          DateTime(2026, 12, 9),
          DateTime(2026, 12, 11),
        ],
      ),
    );

    final entries = (outcome as InventoryEatPlanned).entries;
    expect([for (final e in entries) e.loggedAt.day], [9, 11]);
    expect(plans.plans, hasLength(2));
  });

  test('a failure on the second day leaves no plan', () async {
    final plans = _FailsOnNthSave(2);
    final harness = _harness(plans);

    await expectLater(
      harness.service.plan(
        item: _oats(),
        request: _request(planDays: days),
      ),
      throwsA(isA<StateError>()),
    );

    expect(plans.plans, isEmpty);
    expect(harness.container.read(calorieOverviewRevisionProvider), 0);
  });

  test('a failure on the first day leaves no plan', () async {
    final plans = _FailsOnNthSave(1);
    final harness = _harness(plans);

    await expectLater(
      harness.service.plan(
        item: _oats(),
        request: _request(planDays: days),
      ),
      throwsA(isA<StateError>()),
    );

    expect(plans.plans, isEmpty);
  });

  test('a food without nutrition plans nothing', () async {
    final plans = FakePlannedEntryRepository();
    final harness = _harness(plans);

    final outcome = await harness.service.plan(
      item: _oats(nutrition: null),
      request: _request(planDays: days),
    );

    expect(outcome, isA<InventoryEatFailed>());
    expect(plans.plans, isEmpty);
  });

  test('without a user it plans nothing', () async {
    final plans = FakePlannedEntryRepository();
    final harness = _harness(plans, signedIn: false);

    final outcome = await harness.service.plan(
      item: _oats(),
      request: _request(planDays: days),
    );

    expect(
      (outcome as InventoryEatFailed).failure,
      InventoryEatFailure.notSaved,
    );
    expect(plans.plans, isEmpty);
  });

  test('unplan deletes only the given plans', () async {
    final plans = FakePlannedEntryRepository();
    final harness = _harness(plans);
    final older = (await harness.service.plan(
      item: _oats(),
      request: _request(planDays: [DateTime(2026, 12, 11)]),
    ) as InventoryEatPlanned).entries;
    final fresh = (await harness.service.plan(
      item: _oats(),
      request: _request(planDays: days),
    ) as InventoryEatPlanned).entries;

    await harness.service.unplan(fresh);

    expect(plans.plans, older);
  });

  // Source: G15 / E52 (lib/core/widgets/CRITERIA.md).
  group('G15: the plan takes the icon of the item', () {
    const banane = ItemIcon(name: 'banane', generation: 1);

    InventoryItem withIcon(ItemIcon? icon) => _oats().copyWith(
      productSnapshot: _oats().productSnapshot.copyWith(icon: icon),
    );

    test('G15: each planned day has the icon, also stored', () async {
      final plans = FakePlannedEntryRepository();
      final harness = _harness(plans);

      final outcome = await harness.service.plan(
        item: withIcon(banane),
        request: _request(planDays: days),
      );

      final entries = (outcome as InventoryEatPlanned).entries;
      expect(entries, hasLength(3));
      expect([for (final e in entries) e.icon], everyElement(banane));
      expect([for (final e in plans.plans) e.icon], everyElement(banane));
    });

    test('G15: an item without an icon plans without one', () async {
      final plans = FakePlannedEntryRepository();
      final harness = _harness(plans);

      final outcome = await harness.service.plan(
        item: withIcon(null),
        request: _request(planDays: days),
      );

      expect([
        for (final e in (outcome as InventoryEatPlanned).entries) e.icon,
      ], everyElement(isNull));
    });
  });

  test(
    'GP3: a planned food belongs to no meal, on one day or several',
    () async {
      final harness = _harness(FakePlannedEntryRepository());

      for (final request in [_request(), _request(planDays: days)]) {
        final outcome = await harness.service.plan(
          item: _oats(),
          request: request,
        );
        expect(
          (outcome as InventoryEatPlanned).entries.map((e) => e.isWithoutMeal),
          everyElement(isTrue),
        );
      }
    },
  );
}
