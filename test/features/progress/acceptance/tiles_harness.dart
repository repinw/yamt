import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/local_day_window.dart';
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
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_board.dart';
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

/// The running goal of [profile] from [start], after two ended ones of
/// [earlierYear] on demand.
CalorieGoalSettings tilesSettings({
  CalorieCalculatorProfile profile = tilesProfile,
  bool withEarlier = true,
  int earlierYear = 2026,
  DateTime? start,
}) {
  final goalStart = start ?? tilesGoalStart;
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
    updatedAt: goalStart,
    goalHistory: [
      if (withEarlier) ...[
        goal(
          DateTime(earlierYear, 4, 3),
          profile: tilesProfile.copyWith(goalMode: CalorieGoalMode.maintain),
          end: DateTime(earlierYear, 7, 30),
        ),
        goal(
          DateTime(earlierYear, 8, 3),
          profile: tilesProfile.copyWith(weightKg: 84, targetWeightKg: 82),
          end: DateTime(earlierYear, 9, 10),
        ),
      ],
      goal(goalStart, profile: profile),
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
  final count = localDaysBetween(tilesGoalStart, normalizeLocalDay(tilesNow));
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
  final count = localDaysBetween(tilesGoalStart, normalizeLocalDay(tilesNow));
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
                : week[localDaysBetween(first, day)],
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
  FakeCalorieLogRepository? log,
  FakeProgressPhotoRepository? photos,
  List<Override> overrides = const [],
  Size size = const Size(411, 891),
  double textScale = 1,
  TextScaler? textScaler,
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
  final calorieLog =
      log ??
      FakeCalorieLogRepository(initialEntries: entries ?? tilesEntries());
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
        ...overrides,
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The tile that opens [path].
Finder tileOf(String path) =>
    find.byKey(ProgressTileBoard.tileKey(path), skipOffstage: false);

/// Taps the tile that opens [path].
Future<void> openTile(WidgetTester tester, String path) async {
  await tester.ensureVisible(tileOf(path));
  await tester.pumpAndSettle();
  await tester.tap(tileOf(path));
  await tester.pumpAndSettle();
}

/// The words [text], as a whole paragraph, inside [within].
Finder wordsIn(Finder within, String text) =>
    find.descendant(of: within, matching: find.text(text, findRichText: true));

/// Taps the arrow at the top of a page.
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// The color of the first word of the only paragraph in [paragraph].
Color? firstColor(WidgetTester tester, Finder paragraph) {
  Color? color;
  void visit(InlineSpan span, Color? inherited) {
    if (span is! TextSpan || color != null) return;
    final own = span.style?.color ?? inherited;
    if (span.text?.isNotEmpty ?? false) {
      color = own;
      return;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, own);
    }
  }

  visit(tester.widget<RichText>(paragraph).text, null);
  return color;
}
