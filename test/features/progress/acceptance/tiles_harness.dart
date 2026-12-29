import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/progress_routes.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_source.dart';
import 'package:yamt/features/health/data/progress_photo_repository.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/home/home_page.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_progress_photo_repository.dart';
import '../../../helpers/profile_summary_source_overrides.dart';
import '../../calories/support/fake_calories_repositories.dart';

/// Today of the examples: Tuesday, 29 December 2026, in the evening.
final tilesNow = DateTime(2026, 12, 29, 20);

/// First day of the running goal.
final tilesGoalStart = DateTime(2026, 9, 11);

/// Goal of the examples: lose from 82,6 kg to 74 kg. Training days have
/// 2.400 kcal, the others 2.120.
const tilesProfile = CalorieCalculatorProfile(
  sex: CalorieCalculatorSex.male,
  weightKg: 82.6,
  heightCm: 180,
  ageYears: 35,
  activityLevel: 1.4,
  goalMode: CalorieGoalMode.lose,
  goalSpeedKgPerWeek: 0.3,
  targetWeightKg: 74,
  trainingWeekdays: [
    DateTime.tuesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.sunday,
  ],
  trainingDayKcalOffset: 280,
);

/// The running goal of [profile], after two ended ones on demand.
CalorieGoalSettings tilesSettings({
  CalorieCalculatorProfile profile = tilesProfile,
  bool withEarlier = true,
}) {
  CalorieGoalHistoryEntry goal(
    DateTime start, {
    required CalorieCalculatorProfile profile,
    DateTime? end,
  }) => CalorieGoalHistoryEntry(
    dailyKcalGoal: 2280,
    calculatorProfile: profile,
    effectiveDate: start,
    changedAt: start,
    source: CalorieGoalSource.calculator,
    endedAt: end,
  );
  return CalorieGoalSettings(
    dailyKcalGoal: 2280,
    calculatorProfile: profile,
    updatedAt: tilesGoalStart,
    goalHistory: [
      if (withEarlier) ...[
        goal(
          DateTime(2026, 4, 3),
          profile: tilesProfile.copyWith(goalMode: CalorieGoalMode.maintain),
          end: DateTime(2026, 7, 30),
        ),
        goal(
          DateTime(2026, 8, 3),
          profile: tilesProfile.copyWith(weightKg: 84, targetWeightKg: 82),
          end: DateTime(2026, 9, 10),
        ),
      ],
      goal(tilesGoalStart, profile: profile),
    ],
    pendingWeeklyCheckIn: null,
    skippedIntakeDayKeys: const <String>[],
    calorieMathVersion: currentCalorieMathVersion,
  );
}

/// Weigh-ins on five of seven days since the goal started, from [fromKg] at
/// [kgPerWeek], with a [bend] in the last three weeks.
List<ManualHealthWeightEntry> tilesWeighIns({
  double fromKg = 82.6,
  double kgPerWeek = -0.33,
  double bend = 0,
}) {
  final random = math.Random(7);
  final count = tilesNow.difference(tilesGoalStart).inDays;
  return [
    for (var i = 0; i <= count; i++)
      if (i % 7 != 2 && i % 7 != 5)
        ManualHealthWeightEntry(
          day: DateTime(2026, 9, 11 + i),
          weightKg:
              ((fromKg +
                          kgPerWeek * i / 7 +
                          bend * math.max(0, i - count + 21) / 7 +
                          (random.nextDouble() - .5) * .9) *
                      10)
                  .round() /
              10,
        ),
  ];
}

/// What was eaten in the week from 25 to 29 December.
const tilesWeek = [2310.0, 2105.0, 2420.0, 2190.0, 1480.0];

/// One meal per day since the goal started; the last days are [week].
List<CalorieEntry> tilesEntries({List<double> week = tilesWeek}) {
  final random = math.Random(3);
  final first = DateTime(2026, 12, 25);
  final count = tilesNow.difference(tilesGoalStart).inDays;
  return [
    for (var i = 0; i <= count; i++)
      if (DateTime(2026, 9, 11 + i) case final day)
        if (tilesProfile.trainingWeekdays.contains(day.weekday)
            case final training)
          tilesEntry(
            day,
            day.isBefore(first)
                ? (training ? 2440 : 2120) +
                      ((random.nextDouble() - .5) * 200).roundToDouble()
                : week[day.difference(first).inDays],
            carbs: training ? 262 : 192,
            fat: training ? 80 : 76,
            protein: training ? 156 : 155,
          ),
  ];
}

/// One meal of [kcal] on [day].
CalorieEntry tilesEntry(
  DateTime day,
  double kcal, {
  double fat = 78,
  double carbs = 232,
  double protein = 156,
}) => CalorieEntry.create(
  id: 'meal-${day.month}-${day.day}',
  userId: 'u1',
  name: 'Test',
  mealType: MealType.lunch,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: kcal,
  per100Protein: protein,
  per100Carbs: carbs,
  per100Fat: fat,
  loggedAt: DateTime(day.year, day.month, day.day, 12),
);

/// A first and a newest front photo of the running goal.
List<ProgressPhoto> tilesPhotos() => [
  ProgressPhoto(
    id: 'before',
    day: DateTime(2026, 9, 12),
    pose: ProgressPhotoPose.front,
    weightKg: 82.4,
  ),
  ProgressPhoto(
    id: 'after',
    day: DateTime(2026, 12, 27),
    pose: ProgressPhotoPose.front,
    weightKg: 77.5,
  ),
];

/// Pumps the home shell with its real bar on the tab Fortschritt, in German,
/// on a phone of [size] with a status bar and a gesture bar.
Future<void> pumpTiles(
  WidgetTester tester, {
  CalorieGoalSettings? settings,
  List<ManualHealthWeightEntry>? weighIns,
  List<CalorieEntry>? entries,
  FakeProgressPhotoRepository? photos,
  Size size = const Size(411, 891),
  double textScale = 1,
  bool dark = true,
  Key? boundary,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.view.padding = const FakeViewPadding(top: 74, bottom: 48);
  tester.view.viewPadding = const FakeViewPadding(top: 74, bottom: 48);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final settingsRepository = FakeCalorieSettingsRepository(
    initialSettings: settings ?? tilesSettings(),
  );
  addTearDown(settingsRepository.dispose);
  final calorieLog = FakeCalorieLogRepository(
    initialEntries: entries ?? tilesEntries(),
  );
  addTearDown(calorieLog.dispose);
  GoRoute empty(String path) =>
      GoRoute(path: path, builder: (context, state) => const SizedBox());
  final router = GoRouter(
    initialLocation: AppRoutes.homeProgress,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomePage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [empty(AppRoutes.homeInventory)]),
          StatefulShellBranch(routes: [empty(AppRoutes.homeDiary)]),
          StatefulShellBranch(
            routes: [empty(AppRoutes.homeInventoryTemplates)],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeProgress,
                builder: (context, state) => const ProgressPage(),
              ),
            ],
          ),
        ],
      ),
      ...buildProgressRoutes(),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...profileSummarySourceOverrides(
          settingsRepository: settingsRepository,
          now: tilesNow,
          weighIns: weighIns ?? tilesWeighIns(),
        ),
        calorieLogRepositoryProvider.overrideWithValue(calorieLog),
        progressPhotoRepositoryProvider.overrideWithValue(
          photos ?? FakeProgressPhotoRepository(photos: tilesPhotos()),
        ),
      ],
      child: RepaintBoundary(
        key: boundary,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
