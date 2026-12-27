import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/combined_calorie_entry.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../support/inventory_entry_world.dart';

/// Undo of a deleted diary entry of a cooking with several meals (diary RP12).
PreparedMeal _meal(String id, {num remaining = 4}) => PreparedMeal(
  id: id,
  name: id,
  totalPortions: 4,
  remainingPortions: remaining,
  totalKcal: 400,
  totalProtein: 20,
  totalCarbs: 40,
  totalFat: 10,
  createdAt: DateTime(2026, 3, 26),
  updatedAt: DateTime(2026, 3, 26),
  components: const <PreparedMealComponent>[],
);

CalorieEntry _entry(Map<String, int> taken) => buildCombinedCalorieEntry(
  id: 'entry-1',
  userId: 'user-1',
  mealType: MealType.dinner,
  loggedAt: entryLoggedAt,
  now: entryLoggedAt,
  components: [
    for (final MapEntry(:key, :value) in taken.entries)
      CalorieEntryBundleComponent(
        name: key,
        amountLabel: '$value ×',
        totalKcal: 100.0 * value,
        totalProtein: 5,
        totalCarbs: 10,
        totalFat: 2,
        sourcePreparedMealId: key,
        sourcePortions: value,
      ),
  ],
);

void main() {
  setUpAll(setUpInventoryEntryKeys);

  test(
    'RP12: undo after a meal is gone brings the entry back with its full '
    'values and takes the portion again only from the meal that is left',
    () async {
      final world = InventoryEntryWorld();
      await world.putMeal(_meal('nudeln', remaining: 3));
      final entry = _entry({'nudeln': 1, 'sosse': 1});
      await world.diary.saveEntry(entry);

      final deleted = await world.service.delete(
        entry,
        restoreToInventory: true,
      );
      await pumpEventQueue();
      expect(deleted.restoredToInventory, isTrue);
      expect(await world.hasEntry('entry-1'), isFalse);
      expect((await world.meal('nudeln')).remainingPortions, 4);

      final undone = await world.service.undoDelete(
        entry,
        restoredToInventory: true,
      );
      await pumpEventQueue();

      expect(undone, isTrue);
      final back = await world.entry('entry-1');
      expect(back.totalKcal, entry.totalKcal);
      expect(back.bundleComponents.map((c) => c.name), ['nudeln', 'sosse']);
      expect((await world.meal('nudeln')).remainingPortions, 3);
    },
  );

  test('RP12: undo with every meal gone still brings the entry back', () async {
    final world = InventoryEntryWorld();
    final entry = _entry({'nudeln': 1, 'sosse': 1});

    final undone = await world.service.undoDelete(
      entry,
      restoredToInventory: true,
    );
    await pumpEventQueue();

    expect(undone, isTrue);
    expect((await world.entry('entry-1')).totalKcal, entry.totalKcal);
  });

  test('RP12: undo takes at most what a meal holds now', () async {
    final world = InventoryEntryWorld();
    // The entry took 3 from the noodles; only 1 is left now.
    await world.putMeal(_meal('nudeln', remaining: 1));
    await world.putMeal(_meal('sosse'));
    final entry = _entry({'nudeln': 3, 'sosse': 1});

    final undone = await world.service.undoDelete(
      entry,
      restoredToInventory: true,
    );
    await pumpEventQueue();

    expect(undone, isTrue);
    expect(await world.hasEntry('entry-1'), isTrue);
    expect((await world.meal('nudeln')).remainingPortions, 0);
    expect((await world.meal('sosse')).remainingPortions, 3);
  });

  test(
    'RP12: an entry of one meal that is gone is not saved by the undo',
    () async {
      final world = InventoryEntryWorld();
      final entry = CalorieEntry.bundle(
        id: 'entry-1',
        userId: 'user-1',
        name: 'Sosse',
        mealType: MealType.lunch,
        totalKcal: 100,
        totalProtein: 5,
        totalCarbs: 10,
        totalFat: 2,
        bundleSourcePreparedMealId: 'sosse',
        bundleConsumedPortions: 1,
        bundleTotalPortions: 4,
        bundleComponents: const <CalorieEntryBundleComponent>[],
        loggedAt: entryLoggedAt,
        createdAt: entryLoggedAt,
        updatedAt: entryLoggedAt,
      );

      final undone = await world.service.undoDelete(
        entry,
        restoredToInventory: true,
      );
      await pumpEventQueue();

      expect(undone, isFalse);
      expect(await world.hasEntry('entry-1'), isFalse);
    },
  );
}
