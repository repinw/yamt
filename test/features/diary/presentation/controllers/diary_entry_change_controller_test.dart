import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_entry_day_change.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_entry_change_controller.dart';

import '../../../calories/support/fake_calories_repositories.dart';

CalorieEntry _entry(DateTime loggedAt, {String id = 'entry-1'}) =>
    CalorieEntry.create(
      id: id,
      userId: 'user-1',
      name: 'Skyr',
      mealType: MealType.breakfast,
      consumedAmount: 200,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 60,
      per100Protein: 11,
      per100Carbs: 4,
      per100Fat: 0.2,
      loggedAt: loggedAt,
      createdAt: loggedAt,
      updatedAt: loggedAt,
    );

void main() {
  final monday = DateTime(2026, 3, 23, 8);
  final wednesday = DateTime(2026, 3, 25, 8);

  Future<List<DateTime>> save(DateTime loggedAt, DateTime previousDay) async {
    final changedDays = <DateTime>[];
    final container = ProviderContainer(
      overrides: [
        calorieEntrySaverProvider.overrideWithValue(
          (entry, {scannedSourceRef, persistEntry}) async => true,
        ),
        calorieEntryDayChangeProvider.overrideWithValue(
          (day) async => changedDays.add(day),
        ),
      ],
    );
    addTearDown(container.dispose);

    final saved = await container
        .read(diaryEntryChangeControllerProvider.notifier)
        .save(_entry(loggedAt), previousDay: previousDay);

    expect(saved, isTrue);
    return changedDays;
  }

  test('an entry moved to a later day changes its old day too', () async {
    expect(await save(wednesday, monday), [monday]);
  });

  test('an entry moved to an earlier day needs no extra change', () async {
    expect(await save(monday, wednesday), isEmpty);
  });

  Future<(List<CalorieEntry>?, List<CalorieEntry>)> move({
    String? failing,
    List<CalorieEntry>? stored,
  }) async {
    final log = FakeCalorieLogRepository();
    addTearDown(log.dispose);
    for (final entry
        in stored ?? [_entry(monday, id: 'a'), _entry(monday, id: 'b')]) {
      await log.saveEntry(entry);
    }
    final saves = <CalorieEntry>[];
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => wednesday),
        calorieLogRepositoryProvider.overrideWithValue(log),
        calorieEntrySaverProvider.overrideWithValue((
          entry, {
          scannedSourceRef,
          persistEntry,
        }) async {
          if (entry.id == failing) return false;
          saves.add(entry);
          return true;
        }),
      ],
    );
    addTearDown(container.dispose);
    final before = await container
        .read(diaryEntryChangeControllerProvider.notifier)
        .moveToMeal(['a', 'b'], MealType.dinner);
    return (before, saves);
  }

  List<(String, MealType)> meals(List<CalorieEntry> entries) => [
    for (final entry in entries) (entry.id, entry.mealType),
  ];

  test('GP9: a merged row moves with all its entries', () async {
    final (before, saves) = await move();
    expect(meals(before!), [
      ('a', MealType.breakfast),
      ('b', MealType.breakfast),
    ]);
    expect(meals(saves), [('a', MealType.dinner), ('b', MealType.dinner)]);
  });

  test('GP9: when one entry fails, the others go back', () async {
    final (before, saves) = await move(failing: 'b');
    expect(before, isNull);
    expect(meals(saves), [('a', MealType.dinner), ('a', MealType.breakfast)]);
  });

  test('GP9: the stored entry moves, with its new amount and day; one that '
      'is gone stays gone', () async {
    final stored = _entry(wednesday, id: 'a').copyWith(consumedAmount: 350);
    final (before, saves) = await move(stored: [stored]);
    expect(before, [stored]);
    expect(meals(saves), [('a', MealType.dinner)]);
    expect(saves.single.consumedAmount, 350);
    expect(saves.single.loggedAt, wednesday);
  });
}
