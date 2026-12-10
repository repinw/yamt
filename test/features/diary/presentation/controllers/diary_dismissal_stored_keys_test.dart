import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_overdue_plans_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_weekly_checkin_success_dismissal_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';
import '../../../calories/support/fake_calories_repositories.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';

// Both dismissals are plain strings on the device: an ISO date under
// `diary_overdue_plans_dismissed_v1` and a day key under
// `diary_weekly_checkin_success_dismissed_v1`.
void main() {
  final today = DateTime(2026, 10, 7);

  group('overdue plans', () {
    Future<ProviderContainer> containerWith(
      MemoryAppPreferences preferences,
    ) async {
      final planDay = DateTime(2026, 10, 5);
      final container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
          calorieSettingsRepositoryProvider.overrideWithValue(
            FakeCalorieSettingsRepository(
              initialSettings: const CalorieGoalSettings.empty().copyWith(
                goalHistory: [
                  CalorieGoalHistoryEntry(
                    dailyKcalGoal: 2000,
                    calculatorProfile: null,
                    effectiveDate: DateTime(2026, 9),
                    changedAt: DateTime(2026, 9),
                  ),
                ],
              ),
            ),
          ),
          plannedEntryRepositoryProvider.overrideWithValue(
            FakePlannedEntryRepository(
              plans: [
                buildQuickCalorieEntry(
                  id: 'monday',
                  userId: 'user-1',
                  name: 'monday',
                  mealType: MealType.dinner,
                  loggedAt: planDay.add(const Duration(hours: 19)),
                  now: planDay,
                  kcal: 500,
                ),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(diaryOverduePlansControllerProvider(today), (_, _) {});
      await pumpEventQueue();
      return container;
    }

    test('a dismissal that an install stored raw hides the days', () async {
      final container = await containerWith(
        MemoryAppPreferences(
          initialStrings: {
            'diary_overdue_plans_dismissed_v1': '2026-10-05T00:00:00.000',
          },
        ),
      );

      expect(
        container.read(diaryOverduePlansControllerProvider(today)),
        isNull,
      );
    });

    test('an older stored dismissal still shows the days', () async {
      final container = await containerWith(
        MemoryAppPreferences(
          initialStrings: {
            'diary_overdue_plans_dismissed_v1': '2026-10-04T00:00:00.000',
          },
        ),
      );

      expect(container.read(diaryOverduePlansControllerProvider(today)), [
        DateTime(2026, 10, 5),
      ]);
    });

    test('dismiss stores the last day as ISO date under the name', () async {
      final preferences = MemoryAppPreferences();
      final container = await containerWith(preferences);

      await container
          .read(diaryOverduePlansControllerProvider(today).notifier)
          .dismiss();

      expect(
        preferences.getStringSync('diary_overdue_plans_dismissed_v1'),
        '2026-10-05T00:00:00.000',
      );
      expect(await preferences.keys(), {'diary_overdue_plans_dismissed_v1'});
    });
  });

  group('weekly check-in success', () {
    ProviderContainer containerWith(MemoryAppPreferences preferences) {
      final container = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      container.listen(
        diaryWeeklyCheckInSuccessDismissalControllerProvider,
        (_, _) {},
      );
      return container;
    }

    test('reads the day key that an install stored raw', () {
      final container = containerWith(
        MemoryAppPreferences(
          initialStrings: {
            'diary_weekly_checkin_success_dismissed_v1': '2026-10-05',
          },
        ),
      );

      expect(
        container.read(diaryWeeklyCheckInSuccessDismissalControllerProvider),
        '2026-10-05',
      );
    });

    test('dismiss stores the day key under the same name', () async {
      final preferences = MemoryAppPreferences();
      final container = containerWith(preferences);

      await container
          .read(diaryWeeklyCheckInSuccessDismissalControllerProvider.notifier)
          .dismiss('2026-10-05');

      expect(
        preferences.getStringSync('diary_weekly_checkin_success_dismissed_v1'),
        '2026-10-05',
      );
      expect(await preferences.keys(), {
        'diary_weekly_checkin_success_dismissed_v1',
      });
    });
  });
}
