// K152 of lib/features/inventory/CRITERIA.md (#1062), the other ways in the
// table "one row per way the entry or plan of a meal comes to exist", and the
// saving and loading of the values. The expected numbers are the K152 table;
// where the entry shows a value is read from the entry page and the plan page,
// never from a stored field.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_label_section.dart';
import 'package:yamt/features/inventory/application/inventory_combined_eat_service.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/data/inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../diary/acceptance/am_harness.dart' show openPlan;
import 'k152_harness.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

/// A commit store that saves the entry in the fake diary.
class _DiaryStore implements InventoryCalorieEntryCommitStore {
  const _DiaryStore(this._diary);

  final FakeCalorieLogRepository _diary;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    await _diary.saveEntry(entry);
    return const [];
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
  }) async => null;
}

final _lunch = DateTime(2026, 12, 12, 12);

/// "Skyr Natur" and "Haferflocken" as Vorrat foods with plenty left.
InventoryItem _food(int index) => skyrMitHafer()
    .components[index]
    .sourceItemSnapshot
    .copyWith(currentAmount: 500);

CalorieEntry _eatenPortion(num portions, {DateTime? day}) =>
    buildConsumedPreparedMealCalorieEntry(
      meal: skyrMitHafer(),
      consumedPortions: portions,
      mealType: MealType.lunch,
      now: () => _lunch,
      nextEntryId: () => 'entry-1',
      loggedDay: day,
    )!.copyWith(userId: 'user-1');

void main() {
  testWidgets('K152: Kombinieren, "Mahlzeit ins Tagebuch": Skyr 200 g and '
      'Haferflocken 100 g show every value, Ballaststoffe "mind. 10 g"', (
    tester,
  ) async {
    final diary = FakeCalorieLogRepository();
    addTearDown(diary.dispose);
    final user = _MockUser();
    when(() => user.uid).thenReturn('user-1');
    final auth = _MockFirebaseAuth();
    when(() => auth.currentUser).thenReturn(user);
    final container = ProviderContainer(
      overrides: [
        firebaseAuthProvider.overrideWithValue(auth),
        clockProvider.overrideWithValue(() => _lunch),
        calorieLogRepositoryProvider.overrideWithValue(diary),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository([_food(0), _food(1)]),
        ),
        calorieEntrySaverProvider.overrideWithValue(
          (entry, {scannedSourceRef, persistEntry}) async =>
              persistEntry == null ? false : persistEntry(entry),
        ),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
          _DiaryStore(diary),
        ),
      ],
    );
    addTearDown(container.dispose);

    InventoryItemEatRequest grams(int amount) => InventoryItemEatRequest(
      inventoryAmount: amount,
      loggedAt: _lunch,
      mealType: MealType.lunch,
      calorieAmount: amount.toDouble(),
      calorieUnit: ConsumedUnit.grams,
    );
    final saved = await container
        .read(inventoryCombinedEatServiceProvider)
        .save(
          foods: [
            (_food(0), grams(200), _food(0)),
            (_food(1), grams(100), _food(1)),
          ],
          loggedAt: _lunch,
          mealType: MealType.lunch,
        );
    expect(saved, isNotNull, reason: 'the combined meal is saved');

    expectTable(
      await entryPageValues(tester, saved!.entry),
      twoPortions,
      'entry page of the combined meal',
    );
  });

  testWidgets('K152: "Planen" for tomorrow: the plan of 1 portion carries '
      'every value, Ballaststoffe "mind. 5 g"', (tester) async {
    final plan = _eatenPortion(1, day: DateTime(2026, 12, 13));
    await openPlan(tester, plan, meals: [skyrMitHafer()]);

    expectTable(
      eatenValues(tester, DiaryEntryLabelSection),
      onePortion,
      'plan page',
    );
  });

  testWidgets('K152: the plan page, portions changed to 2 and "Plan '
      'speichern": the new portions carry every value', (tester) async {
    final plan = _eatenPortion(1, day: DateTime(2026, 12, 13));
    final changed = preparedMealPlanWithPortions(
      plan,
      skyrMitHafer(),
      2,
      now: () => _lunch,
    )!;
    await openPlan(tester, changed, meals: [skyrMitHafer()]);

    expectTable(
      eatenValues(tester, DiaryEntryLabelSection),
      twoPortions,
      'plan page',
    );
  });

  test('K152: a plan of a meal with open recipe rows has no values: it '
      'stays a reminder without kcal (K111)', () {
    final plan = buildConsumedPreparedMealCalorieEntry(
      meal: skyrMitHafer().copyWith(pendingRecipeIngredients: ['200 g Reis']),
      consumedPortions: 1,
      mealType: MealType.lunch,
      now: () => _lunch,
      nextEntryId: () => 'plan-1',
      loggedDay: DateTime(2026, 12, 13),
    )!;

    expect(plan.nutritionPending, isTrue);
    expect(plan.totalKcal, 0);
    expect(plan.totalFat, 0);
    expect(plan.totalCarbs, 0);
    expect(plan.totalProtein, 0);
  });

  testWidgets('K152: a meal from the AI chef without ingredients keeps '
      'Brennwert, Fett, Kohlenhydrate and Eiweiß only, as today', (
    tester,
  ) async {
    final meal = skyrMitHafer().copyWith(components: const []);
    final entry = buildConsumedPreparedMealCalorieEntry(
      meal: meal,
      consumedPortions: 1,
      mealType: MealType.lunch,
      now: () => _lunch,
      nextEntryId: () => 'entry-1',
    )!;

    final table = await entryPageValues(tester, entry, meals: [meal]);

    expect(table['Brennwert'], endsWith('248 kcal'));
    expect(table['Fett'], '3,7 g');
    expect(table['Kohlenhydrate'], '33,5 g');
    expect(table['Eiweiß'], '17,5 g');
    for (final label in [
      'davon gesättigte Fettsäuren',
      'davon mehrfach ungesättigte Fettsäuren',
      'davon Zucker',
      'Ballaststoffe',
      'Salz',
    ]) {
      expect(table[label], isNull, reason: 'no row "$label", no values');
    }
  });

  testWidgets('K152: saved and loaded (encrypted document, as the diary '
      'stores it): the values and "mind." are still there', (tester) async {
    final eaten = await eatSkyrMitHafer(tester, MealAmount.onePortion);
    final cipher = PayloadCipher(await PayloadCipher.newDataKey());

    final loaded = await tester.runAsync(() async {
      final payload = await cipher.encryptJson(
        eaten.entry.toJson(),
        aad: 'entries/entry-1',
      );
      return CalorieEntry.fromJson(
        await cipher.decryptJson(payload, aad: 'entries/entry-1'),
      );
    });

    expectTable(
      await entryPageValues(tester, loaded!),
      onePortion,
      'entry page after saving and loading',
    );
  });

  testWidgets('K152: an entry saved before the change loads and shows as '
      'today: its four values, no "mind.", no other row', (tester) async {
    final old = CalorieEntry.bundle(
      id: 'entry-1',
      userId: 'user-1',
      name: 'Skyr mit Hafer',
      mealType: MealType.lunch,
      totalKcal: 248,
      totalProtein: 17.5,
      totalCarbs: 33.5,
      totalFat: 3.7,
      bundleSourcePreparedMealId: 'skyr-hafer',
      bundleConsumedPortions: 1,
      bundleTotalPortions: 2,
      bundleComponents: const <CalorieEntryBundleComponent>[],
      loggedAt: _lunch,
      createdAt: _lunch,
      updatedAt: _lunch,
    );
    final cipher = PayloadCipher(await PayloadCipher.newDataKey());
    final loaded = await tester.runAsync(() async {
      final payload = await cipher.encryptJson(old.toJson(), aad: 'a');
      return CalorieEntry.fromJson(await cipher.decryptJson(payload, aad: 'a'));
    });

    final table = await entryPageValues(tester, loaded!);

    expect(table['Brennwert'], endsWith('248 kcal'));
    expect(table['Fett'], '3,7 g');
    expect(table['Kohlenhydrate'], '33,5 g');
    expect(table['Eiweiß'], '17,5 g');
    for (final label in [
      'davon gesättigte Fettsäuren',
      'davon mehrfach ungesättigte Fettsäuren',
      'davon Zucker',
      'Ballaststoffe',
      'Salz',
    ]) {
      expect(table[label], isNull, reason: 'an old entry has no row "$label"');
    }
    expect(find.textContaining('mind.'), findsNothing);
  });
}
