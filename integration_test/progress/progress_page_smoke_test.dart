import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/progress_routes.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/models/progress_chart_window.dart';
import 'package:yamt/features/progress/presentation/progress_before_after_page.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/progress_tdee_page.dart';
import 'package:yamt/features/progress/presentation/progress_training_page.dart';
import 'package:yamt/features/progress/presentation/progress_week_page.dart';
import 'package:yamt/features/progress/presentation/progress_weight_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_view.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_board.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/helpers/progress_source_overrides.dart';

Future<void> _pump(WidgetTester tester, CalorieGoalSettings goals) async {
  final settings = FakeCalorieSettingsRepository(initialSettings: goals);
  addTearDown(settings.dispose);
  final calorieLog = FakeCalorieLogRepository(
    initialEntries: progressEntries(),
  );
  addTearDown(calorieLog.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: ProgressPage()),
      ),
      ...buildProgressRoutes(),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: progressSourceOverrides(
        settingsRepository: settings,
        calorieLog: calorieLog,
      ),
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _tile(String path) => find.byKey(ProgressTileBoard.tileKey(path));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Opens the page of every tile, uses its chart, and goes back.
Future<void> _openPages(WidgetTester tester, Map<String, Type> pages) async {
  for (final MapEntry(key: path, value: page) in pages.entries) {
    await _tap(tester, _tile(path));
    expect(find.byType(page), findsOneWidget);
    final chart = find.byKey(ProgressChartView.chartKey);
    if (chart.evaluate().isNotEmpty) {
      await _tap(tester, chart);
      await _tap(
        tester,
        find.byKey(ProgressChartPeriod.rangeKey(ProgressChartRange.fourWeeks)),
      );
    }
    expect(tester.takeException(), isNull, reason: path);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }
}

const _always = <String, Type>{
  AppRoutes.homeProgressWeight: ProgressWeightPage,
  AppRoutes.homeProgressTdee: ProgressTdeePage,
  AppRoutes.homeProgressBeforeAfter: ProgressBeforeAfterPage,
  AppRoutes.homeProgressTraining: ProgressTrainingPage,
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Fortschritt opens the page of each tile and switches to all '
      'goals', (tester) async {
    await _pump(tester, progressSettings());
    await _openPages(tester, {
      ..._always,
      AppRoutes.homeProgressWeek: ProgressWeekPage,
    });

    await _tap(
      tester,
      find.byKey(ProgressScopeSwitch.chipKey(ProgressScope.all)),
    );

    expect(_tile(AppRoutes.homeProgressWeek), findsNothing);
    await _openPages(tester, _always);
  });

  testWidgets('Fortschritt shows a past goal picked from the goal menu', (
    tester,
  ) async {
    await _pump(tester, progressTwoGoalSettings());

    await _tap(tester, find.byKey(ProgressScopeSwitch.goalMenuKey));
    await _tap(tester, find.byKey(ProgressScopeSwitch.goalEntryKey(1)));

    expect(_tile(AppRoutes.homeProgressWeek), findsNothing);
    await _openPages(tester, _always);
  });
}
