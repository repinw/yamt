import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import '../../../helpers/progress_source_overrides.dart';
import '../../calories/support/fake_calories_repositories.dart';

Future<void> _pump(WidgetTester tester, double scale) async {
  usePhone360(tester, scale, height: 6000);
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

void main() {
  setUpAll(loadAppFonts);

  for (final scale in plainWordsTextScales) {
    testWidgets('K10-K13: the week kicker and the goal average fit on a '
        '360 dp phone at text size $scale', (tester) async {
      await _pump(tester, scale);

      expectTextWhole(tester, find.text('Abschnitt 3 · Tag 4 von 7'));
      expectTextWhole(tester, find.textContaining('Im Schnitt'));
    });

    testWidgets('K10-K13: the day type kickers fit on a 360 dp phone at '
        'text size $scale', (tester) async {
      await _pump(tester, scale);
      expectTextWhole(tester, find.text('Durchschnitt seit Zielstart'));

      await tester.tap(
        find.byKey(ProgressScopeSwitch.chipKey(ProgressScope.all)),
      );
      await tester.pumpAndSettle();
      expectTextWhole(tester, find.text('Durchschnitt aller Ziele'));
    });
  }
}
