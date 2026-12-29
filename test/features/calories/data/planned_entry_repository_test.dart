import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/calories/domain/planned_recipe_cooking.dart';

import '../../../helpers/offline_phone_firestore.dart';

late UserDataCipher signedIn;

CalorieEntry _plan(String id, {required DateTime loggedAt}) {
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: 'Porridge',
    mealType: MealType.breakfast,
    consumedAmount: 200,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 80,
    per100Protein: 5,
    per100Carbs: 12,
    per100Fat: 1,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

/// A plan with everything a plan can carry.
CalorieEntry _fullPlan(DateTime loggedAt) =>
    _plan('full', loggedAt: loggedAt).copyWith(
      brand: 'Kölln',
      imageAssetId: 'asset-1',
      sourceInventoryItemId: 'item-1',
      sourceInventoryAmountToRestore: 150,
      portionAmount: 40.0,
      portionLabel: 'Schale',
      nutrientDetails: const CalorieNutrientDetails(
        per100Sugar: 1.2,
        per100Fiber: 10,
        per100Salt: 0.02,
      ),
      bundleSourceTemplateId: 'shakshuka',
      bundleSourceVersionId: 'scharf',
      bundleSourcePreparedMealId: 'm1',
      recipeCooking: const PlannedRecipeCooking(
        cookingId: 'c1',
        mealIds: ['m1', 'm2'],
        portions: 4,
        totalKcal: 2800,
      ),
    );

Object? _encodable(Object? value) =>
    value is DateTime ? value.toIso8601String() : (value as dynamic).toJson();

/// Plan [id] of [day] as stored, without the time it was last written.
Future<Map<String, dynamic>> _stored(
  PlannedEntryRepository repository,
  String id,
  DateTime day,
) async {
  final plans = await repository.loadPlannedEntriesForDay(day);
  final json = plans.singleWhere((plan) => plan.id == id).toJson();
  return (jsonDecode(jsonEncode(json, toEncodable: _encodable))
        as Map<String, dynamic>)
    ..removeWhere((key, _) => key.toLowerCase().startsWith('updated'));
}

void main() {
  setUpAll(() async {
    signedIn = (
      uid: 'user-1',
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
  });

  test('plans are stored encrypted apart from the calorie entries', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = PlannedEntryRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await repository.savePlannedEntry(
      _plan('a', loggedAt: DateTime(2026, 10, 6, 8)),
    );
    await pumpEventQueue();

    final stored = (await firestore.doc('users/user-1/planned_entries/a').get())
        .data()!;
    expect(stored.keys, unorderedEquals(<String>['payload', 'logged_at']));
    expect(stored['payload'], isNot(contains('Porridge')));
    final entries = await firestore
        .collection('users/user-1/calorie_entries')
        .get();
    expect(entries.docs, isEmpty);
  });

  test('loads the plans of one day in time order', () async {
    final repository = PlannedEntryRepository(
      dataCipher: signedIn,
      firestore: FakeFirebaseFirestore(),
    );
    await repository.savePlannedEntry(
      _plan('late', loggedAt: DateTime(2026, 10, 6, 19)),
    );
    await repository.savePlannedEntry(
      _plan('early', loggedAt: DateTime(2026, 10, 6, 8)),
    );
    await repository.savePlannedEntry(
      _plan('next-day', loggedAt: DateTime(2026, 10, 7, 8)),
    );
    await pumpEventQueue();

    final plans = await repository.loadPlannedEntriesForDay(
      DateTime(2026, 10, 6),
    );

    expect(plans.map((plan) => plan.id), ['early', 'late']);
  });

  test('loads the days that hold plans within a range', () async {
    final repository = PlannedEntryRepository(
      dataCipher: signedIn,
      firestore: FakeFirebaseFirestore(),
    );
    await repository.savePlannedEntry(
      _plan('before', loggedAt: DateTime(2026, 10, 4, 23)),
    );
    await repository.savePlannedEntry(
      _plan('first', loggedAt: DateTime(2026, 10, 5, 8)),
    );
    await repository.savePlannedEntry(
      _plan('second', loggedAt: DateTime(2026, 10, 5, 19)),
    );
    await repository.savePlannedEntry(
      _plan('last', loggedAt: DateTime(2026, 10, 9, 23, 59)),
    );
    await repository.savePlannedEntry(
      _plan('after', loggedAt: DateTime(2026, 10, 10)),
    );
    await pumpEventQueue();

    final days = await repository.loadPlannedDays(
      DateTime(2026, 10, 5),
      DateTime(2026, 10, 9),
    );

    expect(days, {DateTime(2026, 10, 5), DateTime(2026, 10, 9)});
  });

  test('deletes a plan', () async {
    final repository = PlannedEntryRepository(
      dataCipher: signedIn,
      firestore: FakeFirebaseFirestore(),
    );
    final plan = _plan('a', loggedAt: DateTime(2026, 10, 6, 8));
    await repository.savePlannedEntry(plan);
    await pumpEventQueue();

    await repository.deletePlannedEntry(plan.id);
    await pumpEventQueue();

    expect(await repository.loadPlannedEntriesForDay(plan.loggedAt), isEmpty);
  });

  test('updating saves over the stored plan, links and all', () async {
    final repository = PlannedEntryRepository(
      dataCipher: signedIn,
      firestore: FakeFirebaseFirestore(),
    );
    final plan = _plan('a', loggedAt: DateTime(2026, 10, 6, 8));
    await repository.savePlannedEntry(plan);
    await pumpEventQueue();

    await repository.updatePlannedEntry(
      plan.copyWith(
        bundleSourceTemplateId: 'shakshuka',
        bundleSourceVersionId: 'scharf',
        bundleSourcePreparedMealId: 'm1',
        recipeCooking: const PlannedRecipeCooking(
          cookingId: 'c1',
          mealIds: ['m1', 'm2'],
          portions: 4,
          totalKcal: 2800,
        ),
      ),
    );
    await pumpEventQueue();

    final stored = (await repository.loadPlannedEntriesForDay(plan.loggedAt))
        .single;
    expect(stored.bundleSourceTemplateId, 'shakshuka');
    expect(stored.bundleSourceVersionId, 'scharf');
    expect(stored.bundleSourcePreparedMealId, 'm1');
    expect(stored.recipeCooking!.cookingId, 'c1');
    expect(stored.recipeCooking!.mealIds, ['m1', 'm2']);
    expect(stored.recipeCooking!.portions, 4);
    expect(stored.recipeCooking!.totalKcal, 2800);
  });

  test('updating a plan deleted meanwhile does not bring it back', () async {
    final repository = PlannedEntryRepository(
      dataCipher: signedIn,
      firestore: FakeFirebaseFirestore(),
    );
    final plan = _plan('a', loggedAt: DateTime(2026, 10, 6, 8));
    await repository.savePlannedEntry(plan);
    await pumpEventQueue();
    await repository.deletePlannedEntry(plan.id);
    await pumpEventQueue();

    await repository.updatePlannedEntry(
      plan.copyWith(bundleSourcePreparedMealId: 'm1'),
    );
    await pumpEventQueue();

    expect(await repository.loadPlannedEntriesForDay(plan.loggedAt), isEmpty);
  });

  for (final mode in OfflinePhoneMode.values) {
    test('D1: a plan removed and brought back keeps meal, amount, values, '
        'stock and recipe (phone ${mode.name})', () async {
      final phone = OfflinePhoneFirestore();
      final repository = PlannedEntryRepository(
        dataCipher: signedIn,
        firestore: phone,
      );
      final day = DateTime(2026, 10, 6, 8);
      await repository.savePlannedEntry(_plan('other', loggedAt: day));
      await repository.savePlannedEntry(_fullPlan(day));
      await pumpEventQueue();
      final before = await _stored(repository, 'full', day);
      expect(before.values, containsAll(<Object>['item-1', 150, 'shakshuka']));

      phone.mode = mode;
      // Neither call waits for the server.
      await repository.deletePlannedEntry('full');
      await repository.savePlannedEntry(_fullPlan(day));
      await pumpEventQueue();
      if (mode != OfflinePhoneMode.online) {
        expect(phone.queuedWrites, hasLength(2));
      }
      await phone.goOnline();
      await pumpEventQueue();

      expect(await _stored(repository, 'full', day), before);
      expect(await repository.loadPlannedEntriesForDay(day), hasLength(2));
    });
  }

  test('signed out reads nothing and refuses writes', () async {
    const repository = PlannedEntryRepository(
      dataCipher: null,
      firestore: null,
    );
    final plan = _plan('a', loggedAt: DateTime(2026, 10, 6, 8));

    expect(await repository.loadPlannedEntriesForDay(plan.loggedAt), isEmpty);
    expect(
      await repository.loadPlannedDays(plan.loggedAt, plan.loggedAt),
      isEmpty,
    );
    await expectLater(
      repository.savePlannedEntry(plan),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      repository.deletePlannedEntry('a'),
      throwsA(isA<StateError>()),
    );
  });
}
