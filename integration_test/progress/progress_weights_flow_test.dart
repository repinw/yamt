import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/progress_routes.dart';
import 'package:yamt/features/progress/domain/progress_weight_list.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/progress_weight_page.dart';
import 'package:yamt/features/progress/presentation/progress_weights_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_board.dart';
import 'package:yamt/features/progress/presentation/widgets/'
    'progress_weight_list_summary.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/helpers/progress_source_overrides.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Fortschritt opens all weights and switches their range', (
    tester,
  ) async {
    final settings = FakeCalorieSettingsRepository(
      initialSettings: progressSettings(),
    );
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

    await tester.tap(
      find.byKey(ProgressTileBoard.tileKey(AppRoutes.homeProgressWeight)),
    );
    await tester.pumpAndSettle();
    final allWeights = find.byKey(ProgressWeightPage.allKey);
    await tester.ensureVisible(allWeights);
    await tester.pumpAndSettle();
    await tester.tap(allWeights);
    await tester.pumpAndSettle();

    expect(find.byKey(ProgressWeightListSummary.summaryKey), findsOneWidget);
    for (final range in [
      ProgressWeightRange.fourWeeks,
      ProgressWeightRange.all,
      ProgressWeightRange.goal,
    ]) {
      await tester.tap(find.byKey(ProgressWeightsPage.rangeKey(range)));
      await tester.pumpAndSettle();
      expect(find.byKey(ProgressWeightListSummary.summaryKey), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
