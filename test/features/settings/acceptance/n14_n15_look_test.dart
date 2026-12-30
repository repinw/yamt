// N14 and N15 (Look) of lib/features/settings/CRITERIA.md (#1064): the order
// of fat, carbs and protein, and how the numbers of the sheet read. Only the
// decision is tested: which comes first, which way a number is written.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';

import 'macro_goals_harness.dart';

/// A goal of 2.480 kcal: a number with a thousands separator.
Future<void> _open(WidgetTester tester, {Locale locale = const Locale('de')}) =>
    openSheetFor(
      tester,
      goalKcal: 2480,
      seed: {'custom_protein_multiplier': 2.1, 'custom_fat_multiplier': 0.8},
      locale: locale,
    );

List<String> _sheet(WidgetTester tester, {bool english = false}) =>
    sheetTexts(tester, title: english ? 'Macro Goals' : sheetTitleDe);

void main() {
  testWidgets('E9: the sliders name fat and protein per kg of body weight', (
    tester,
  ) async {
    await _open(tester);

    final texts = _sheet(tester).join('\n');
    expect(texts, contains('Fett pro kg Körpergewicht'));
    expect(texts, contains('Eiweiß pro kg Körpergewicht'));
    expect(texts, isNot(contains('Multiplikator')));
    expect(texts, contains('Nährwert-Ziele'));
    expect(texts, isNot(contains('Verteilung')));
  });

  testWidgets('E9: the value per kg stands before the grams of the day', (
    tester,
  ) async {
    await _open(tester);

    for (final slider in [
      SettingsMacroGoalsSheetKeys.fatSlider,
      SettingsMacroGoalsSheetKeys.proteinSlider,
    ]) {
      expect(
        sliderCardText(tester, slider),
        matches(RegExp(r'\d,\d g/kg \(\d+ g\)')),
      );
    }
  });

  group('N14', () {
    testWidgets('N14: the fat slider stands above the protein slider', (
      tester,
    ) async {
      await _open(tester);

      final fat = tester.getTopLeft(
        find.byKey(SettingsMacroGoalsSheetKeys.fatSlider),
      );
      final protein = tester.getTopLeft(
        find.byKey(SettingsMacroGoalsSheetKeys.proteinSlider),
      );
      expect(fat.dy, lessThan(protein.dy));
    });

    testWidgets('N14: „Vorschau Tagesziel“ lists fat, carbs, protein in this '
        'order', (tester) async {
      await _open(tester);

      final fat = previewLabelPosition(tester, Macro.fat);
      final carbs = previewLabelPosition(tester, Macro.carbs);
      final protein = previewLabelPosition(tester, Macro.protein);
      expect(readsBefore(fat, carbs), isTrue, reason: 'fat before carbs');
      expect(
        readsBefore(carbs, protein),
        isTrue,
        reason: 'carbs before protein',
      );
    });

    for (final (locale, words) in [
      (const Locale('de'), ['Fett', 'Kohlenhydrate', 'Eiweiß']),
      (const Locale('en'), ['fat', 'carb', 'protein']),
    ]) {
      testWidgets('N14: the line below the title names fat, carbs, protein in '
          'this order ($locale)', (tester) async {
        await _open(tester, locale: locale);

        final line = _sheet(tester, english: locale.languageCode == 'en')
            .map((text) => text.toLowerCase())
            .firstWhere(
              (text) => words.every((w) => text.contains(w.toLowerCase())),
            );
        final places = [for (final w in words) line.indexOf(w.toLowerCase())];
        expect(places, orderedEquals([...places]..sort()), reason: line);
      });
    }
  });

  group('N15', () {
    testWidgets('N15: German: „2.480 kcal“, „168 g“, „2,1 g/kg“, „49 %“', (
      tester,
    ) async {
      await _open(tester);
      final all = _sheet(tester).join('\n');

      // What is written the old way must not be there.
      expect(
        RegExp(r'\d{4,}\s*kcal').hasMatch(all),
        isFalse,
        reason: 'kcal of 1.000 or more have a thousands dot',
      );
      expect(
        RegExp(r'\dg(?![/\w])').hasMatch(all),
        isFalse,
        reason: 'a space before g',
      );
      expect(
        RegExp(r'\d\.\d\s*g/kg').hasMatch(all),
        isFalse,
        reason: 'a comma in g/kg',
      );
      expect(RegExp(r'\d%').hasMatch(all), isFalse, reason: 'a space before %');
      // What must be there.
      expect(all, contains('2.480 kcal'));
      expect(
        RegExp(r'\d+ g(?![/\w])').hasMatch(all),
        isTrue,
        reason: '"168 g"',
      );
      expect(all, contains('2,1 g/kg'));
      expect(RegExp(r'\d+ %').hasMatch(all), isTrue, reason: '"49 %"');
      for (final gramsPerKg in RegExp(r'(\d+[.,]\d+)\s*g/kg').allMatches(all)) {
        expect(
          gramsPerKg.group(0),
          matches(RegExp(r'^\d,\d g/kg$')),
          reason: 'every g/kg reads like "2,1 g/kg"',
        );
      }
    });

    testWidgets('N15: English: "2,480 kcal", "168 g", "2.1 g/kg", "49%"', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('en'));
      final all = _sheet(tester, english: true).join('\n');

      expect(
        RegExp(r'\d{4,}\s*kcal').hasMatch(all),
        isFalse,
        reason: 'kcal of 1,000 or more have a thousands comma',
      );
      expect(
        RegExp(r'\dg(?![/\w])').hasMatch(all),
        isFalse,
        reason: 'a space before g',
      );
      expect(
        RegExp(r'\d,\d\s*g/kg').hasMatch(all),
        isFalse,
        reason: 'a dot in g/kg',
      );
      expect(
        RegExp(r'\d\s+%').hasMatch(all),
        isFalse,
        reason: 'no space before %',
      );
      expect(all, contains('2,480 kcal'));
      expect(
        RegExp(r'\d+ g(?![/\w])').hasMatch(all),
        isTrue,
        reason: '"168 g"',
      );
      expect(all, contains('2.1 g/kg'));
      expect(RegExp(r'\d+%').hasMatch(all), isTrue, reason: '"49%"');
    });
  });
}
