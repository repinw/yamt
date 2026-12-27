// V1 of lib/features/settings/CRITERIA.md (#1043): the budget card of the
// colour preview lists protein, carbs, fat, as the diary card does.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_custom_colors/settings_custom_preview_budget.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  testWidgets('V1: the preview lists Eiweiß, Kohlenh., Fett from the top', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SettingsCustomPreviewBudget()),
        ),
      ),
    );

    double top(String label) => tester.getTopLeft(find.text(label)).dy;
    expect(top('Eiweiß'), lessThan(top('Kohlenh.')));
    expect(top('Kohlenh.'), lessThan(top('Fett')));
  });
}
