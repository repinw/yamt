import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/daily_tdee_series.dart';
import 'package:yamt/features/calories/application/tdee_analytics_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/health/application/weight_series_provider.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_calories_repositories.dart';

class _FakeCalorieGoalController extends CalorieGoalController {
  new(this.settings);

  final CalorieGoalSettings settings;

  @override
  FutureOr<CalorieGoalSettings> build() => settings;
}

void main() {
  test('without a goal there is no daily TDEE and no measured TDEE', () async {
    const profile = CalorieCalculatorProfile(
      sex: CalorieCalculatorSex.male,
      weightKg: 84,
      heightCm: 172,
      ageYears: 31,
      activityLevel: 1.375,
      goalMode: CalorieGoalMode.maintain,
      goalSpeedKgPerWeek: 0,
    );
    // A calculator profile without any goal entry: the default cycle.
    final settings = CalorieGoalSettings(
      dailyKcalGoal: null,
      calculatorProfile: profile,
      calorieMathVersion: currentCalorieMathVersion,
      updatedAt: DateTime(2026, 4, 8),
      goalHistory: const [],
      pendingWeeklyCheckIn: null,
      skippedIntakeDayKeys: const [],
    );
    final repository = FakeCalorieLogRepository();
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        clockProvider.overrideWithValue(() => DateTime(2026, 4, 15, 9, 30)),
        calorieLogRepositoryProvider.overrideWithValue(repository),
        calorieGoalControllerProvider.overrideWith(
          () => _FakeCalorieGoalController(settings),
        ),
        weightSeriesProvider.overrideWith(
          (ref) async => WeightTrendCalculator.fromSources(manualEntries: []),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);
    const query = TdeeAnalyticsQuery(cycleIds: {'all'});
    container.listen(tdeeAnalyticsProvider(query), (_, _) {});

    final state = await container.read(tdeeAnalyticsProvider(query).future);

    expect(state.points, isNotEmpty);
    for (final point in state.points) {
      expect(
        point.learnedBaseTdeeKcal,
        DailyTdeeSeries.startTdeeKcal(settings, point.day),
      );
      expect(point.totalTdeeKcal, isNull);
      expect(point.isHolding, isTrue);
    }
    expect(repository.watchEntriesFromStarts, isEmpty);
  });

  for (final confirmed in [false, true]) {
    test('a query with confirmed: $confirmed reads the entries '
        '${confirmed ? 'from the server' : 'live from the cache'}', () async {
      final settings = CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: DateTime(2026, 4, 8),
      );
      final repository = FakeCalorieLogRepository();
      final container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
          clockProvider.overrideWithValue(() => DateTime(2026, 4, 15, 9, 30)),
          calorieLogRepositoryProvider.overrideWithValue(repository),
          calorieGoalControllerProvider.overrideWith(
            () => _FakeCalorieGoalController(settings),
          ),
          weightSeriesProvider.overrideWith(
            (ref) async => WeightTrendCalculator.fromSources(manualEntries: []),
          ),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(repository.dispose);
      final query = TdeeAnalyticsQuery(
        cycleIds: const {'all'},
        confirmed: confirmed,
      );
      container.listen(tdeeAnalyticsProvider(query), (_, _) {});

      await container.read(tdeeAnalyticsProvider(query).future);

      final server = [DateTime(2026, 4, 8)];
      expect(repository.readEntriesInRangeStarts, confirmed ? server : isEmpty);
      expect(repository.watchEntriesFromStarts, confirmed ? isEmpty : server);
    });
  }
}
