import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../helpers/look_text_checks.dart';

Future<void> _pump(WidgetTester tester, AppMacroLine line) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: line)),
    ),
  );
}

String _text(WidgetTester tester) {
  final rich = tester.widget<RichText>(
    find.descendant(
      of: find.byType(AppMacroLine),
      matching: find.byType(RichText),
    ),
  );
  return plainWords(rich.text.toPlainText());
}

void main() {
  testWidgets('shows the kcal rounded, not with a decimal', (tester) async {
    await _pump(
      tester,
      const AppMacroLine(kcal: 320.7, protein: 12, carbs: 40, fat: 8),
    );

    expect(_text(tester), startsWith('321 kcal'));
    expect(_text(tester), isNot(contains('320,7')));
  });

  testWidgets('rounds 320.4 down to 320 kcal', (tester) async {
    await _pump(
      tester,
      const AppMacroLine(kcal: 320.4, protein: 12, carbs: 40, fat: 8),
    );

    expect(_text(tester), '320 kcal · E 12 · K 40 · F 8');
  });

  testWidgets('kcalText replaces the kcal and keeps the macros', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppMacroLine(
        kcal: 320.7,
        protein: 12,
        carbs: 40,
        fat: 8,
        kcalText: '≈ 321 kcal',
      ),
    );

    expect(_text(tester), '≈ 321 kcal · E 12 · K 40 · F 8');
  });
}
