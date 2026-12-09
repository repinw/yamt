import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../helpers/l10n_test_utils.dart';

// L14 (lib/features/diary/CRITERIA.md): in German "E" replaces "P" wherever
// the short protein letter shows; in English it stays "P". The cookbook recipe
// cards and the receipt suggestions draw the one-line `MacroGrams.line`; the
// ingredient lines of a recipe use the same short letter of the language file.
// The Kochmodus cards and the goal card under "Fortschritt" show the full word
// "Eiweiß" today and have no short letter to check.
void main() {
  testWidgets('L14: the German short protein letter is E', (tester) async {
    final l10n = await pumpLocalizations(tester, locale: const Locale('de'));

    expect(l10n.caloriesProteinShortLetter, 'E');
    expect(l10n.caloriesFatShortLetter, 'F');
  });

  testWidgets('L14: the English short protein letter stays P', (tester) async {
    final l10n = await pumpLocalizations(tester, locale: const Locale('en'));

    expect(l10n.caloriesProteinShortLetter, 'P');
    expect(l10n.caloriesFatShortLetter, 'F');
  });

  for (final (code, letter) in [('de', 'E'), ('en', 'P')]) {
    testWidgets('L14: the one-line macros start with $letter in $code', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: MacroGrams.line(protein: 14, carbs: 51, fat: 14),
          ),
        ),
      );
      final line = tester
          .widget<Text>(find.byType(Text))
          .textSpan!
          .toPlainText();

      expect(line, matches(RegExp('^$letter\\s14')));
    });
  }
}
