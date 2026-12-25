import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/utils/no_break_space.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _long = 'Haferflocken Zart Großpackung Bio mit Vollkorn';

final _themes = <String, ThemeData Function()>{
  'light': AppTheme.light,
  'dark': AppTheme.dark,
};

Finder _label(Pattern label) => find.bySemanticsLabel(label);

void _atLeast48(WidgetTester tester, Pattern label) {
  final finder = _label(label);
  expect(finder, findsWidgets, reason: '$label');
  final size = tester.getSemantics(finder.first).rect.size;
  expect(size.width, greaterThanOrEqualTo(48), reason: '$label');
  expect(size.height, greaterThanOrEqualTo(48), reason: '$label');
}

void main() {
  setUpAll(loadAppFonts);

  for (final theme in _themes.entries) {
    for (final width in [360.0, 384.0, 411.0]) {
      searchTest('K38/K39: the bar, the diary list and its amount sheet at '
          'text size 2.0, ${width.round()} dp, ${theme.key}', (tester) async {
        await openCollecting(
          tester,
          essen,
          theme: theme.value(),
          width: width,
          textScale: 2,
          hits: [
            hit(
              _long,
              brand: 'Kölln',
              serving: 90,
              nutrition: label(kcal: 372, fat: 7, carbs: 59, protein: 13.5),
            ),
          ],
        );
        await typeSearch(tester, 'Hafer');
        await collect(tester, '$_long Kölln');

        // Changed 2026-12-25 (K38, review): the name in the bar wraps and
        // shows in full; the amount and the button stay whole.
        expectTextWhole(tester, find.textContaining(keepTogether('90 g')));
        expectTextWhole(tester, find.text('Ins Tagebuch'));
        expect(find.textContaining('kcal'), findsWidgets);
        final button = tester.getRect(find.text('Ins Tagebuch'));
        expect(button.right, lessThanOrEqualTo(width));

        await openList(tester, 1);
        expectTextWhole(tester, find.text(_long));
        expectTextWhole(tester, find.textContaining('Ins Tagebuch'));
        await tester.tap(_label(RegExp('^Menge .* ändern')).first);
        await settle(tester);
        expect(find.text('Übernehmen'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'no overflow');
      });

      searchTest('K38/K39: the Vorrat list and the sheets at text size 2.0, '
          '${width.round()} dp, ${theme.key}', (tester) async {
        await openCollecting(
          tester,
          ways['Vorrat']!,
          theme: theme.value(),
          width: width,
          textScale: 2,
          hits: [
            hit(
              _long,
              brand: 'Kölln',
              size: '500 g',
              nutrition: fullLabel(372),
            ),
            hit('Weizenmehl', nutrition: fullLabel(340)),
          ],
        );
        await typeSearch(tester, 'Hafer');
        await collect(tester, '$_long Kölln');
        expectTextWhole(tester, find.text('In den Vorrat'));
        expectTextWhole(tester, textWithAnySpace('1 Packung, 500 g'));
        await openList(tester, 1);
        expectTextWhole(tester, find.text('1 Packung'));
        await tester.tap(_label(RegExp('^Anzahl .* ändern')).first);
        await settle(tester);
        expect(find.text('Übernehmen'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'no overflow');
      });
    }
  }

  searchTest('K40: the labels and tap areas of the collecting screens', (
    tester,
  ) async {
    await openCollecting(
      tester,
      essen,
      hits: appleAndRice(),
      vorrat: [vorratFood('Skyr', serving: 150)],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Reis');
    await collect(tester, 'Uncle');
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await typeSearch(tester, 'Apfel');
    for (final labelText in [
      'Liste öffnen, 3 gesammelt',
      'Vergro ist dabei',
      'Zurück',
    ]) {
      _atLeast48(tester, labelText);
    }
    expect(
      tester.getSemantics(_label('Liste öffnen, 3 gesammelt').first).rect.width,
      greaterThanOrEqualTo(48),
    );

    await openList(tester, 3);
    for (final labelText in [
      'Menge Apfel ändern',
      'Apfel entfernen',
      'Zurück zur Suche',
    ]) {
      _atLeast48(tester, labelText);
    }
  });

  searchTest('K40: the label of the amount in the Vorrat list', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      vorrat: [vorratFood('Skyr', weight: '500 g')],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await openList(tester, 1);
    _atLeast48(tester, 'Anzahl Skyr ändern');
    _atLeast48(tester, 'Skyr entfernen');
  });
}
