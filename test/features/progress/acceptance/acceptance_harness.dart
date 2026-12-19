import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_source.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_pose_chips.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_progress_photo_repository.dart';
import '../../../helpers/plain_words_layout.dart';
import '../../../helpers/progress_photo_harness.dart';
import '../../../helpers/progress_source_overrides.dart';
import '../../calories/support/fake_calories_repositories.dart';

/// A past goal 1 (1 June to 6 September) and the current goal 2 from 7
/// September, as in [progressSettings]. Of [progressPhotoExamples] only the
/// photo "old" (1 September) lies in goal 1.
CalorieGoalSettings twoGoalSettings() => CalorieGoalSettings(
  dailyKcalGoal: 2200,
  calculatorProfile: progressProfile,
  updatedAt: DateTime(2026, 9, 7),
  goalHistory: [
    CalorieGoalHistoryEntry(
      dailyKcalGoal: 2200,
      calculatorProfile: progressProfile,
      effectiveDate: DateTime(2026, 6),
      changedAt: DateTime(2026, 6),
      source: CalorieGoalSource.calculator,
      endedAt: DateTime(2026, 9, 6),
    ),
    CalorieGoalHistoryEntry(
      dailyKcalGoal: 2200,
      calculatorProfile: progressProfile,
      effectiveDate: DateTime(2026, 9, 7),
      changedAt: DateTime(2026, 9, 7),
      source: CalorieGoalSource.calculator,
    ),
  ],
  pendingWeeklyCheckIn: null,
  skippedIntakeDayKeys: const <String>[],
  calorieMathVersion: currentCalorieMathVersion,
);

/// Pumps the photo section with the app theme and real glyph widths, as on a
/// phone.
Future<void> pumpPhotoArea(
  WidgetTester tester, {
  required FakeProgressPhotoRepository photos,
  ProgressScope scope = ProgressScope.all,
  bool twoGoals = false,
}) => pumpProgressPhotoHarness(
  tester,
  home: Theme(
    data: AppTheme.light(),
    child: ProgressPhotoSection(scope: scope),
  ),
  photos: photos,
  goalSettings: twoGoals ? twoGoalSettings() : null,
  stubRoutes: [
    AppRoutes.homeProgressPhotos,
    AppRoutes.homeProgressPhotoCompare,
  ],
);

/// Chooses the pose chip of [pose].
Future<void> choosePose(WidgetTester tester, ProgressPhotoPose pose) async {
  await tester.tap(find.byKey(ProgressPhotoPoseChips.poseKey(pose)));
  await tester.pumpAndSettle();
}

/// Pumps the whole progress page in German on a phone [width] dp wide at the
/// system text scale [scale], with the real glyph widths.
Future<void> pumpProgressPage(
  WidgetTester tester, {
  double width = 360,
  double scale = 1,
}) async {
  usePhone360(tester, scale, height: 6000);
  tester.view.physicalSize = Size(width * 3, 6000 * 3);
  final settings = FakeCalorieSettingsRepository(
    initialSettings: progressSettings(),
  );
  addTearDown(settings.dispose);
  final calorieLog = FakeCalorieLogRepository(
    initialEntries: progressEntries(),
  );
  addTearDown(calorieLog.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: progressSourceOverrides(
        settingsRepository: settings,
        calorieLog: calorieLog,
      ),
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const Scaffold(body: ProgressPage()),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
