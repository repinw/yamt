import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import '../support/fake_search_vorrat.dart';
import 'k85_support.dart';
import 'search_hub_scenario.dart';

const _long = 'Haferflocken Zart Großpackung Bio mit Vollkorn und Leinsamen';
const _longHit = 'Dinkelbrot Spezial mit Sonnenblumenkernen und Kürbis';

final _themes = <String, ThemeData Function()>{
  'light': AppTheme.light,
  'dark': AppTheme.dark,
};

void _expectOnScreen(WidgetTester tester, Finder finder, double width) {
  expect(finder, findsWidgets);
  final rect = tester.getRect(finder.first);
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.right, lessThanOrEqualTo(width));
}

void main() {
  setUpAll(loadAppFonts);

  for (final theme in _themes.entries) {
    for (final width in [360.0, 411.0]) {
      searchTest('K38/K39: the start at text size 2.0, ${width.round()} dp, '
          '${theme.key}: nothing overflows, values show whole', (tester) async {
        await openSearch(
          tester,
          ways['Essen']!,
          theme: theme.value(),
          width: width,
          textScale: 2,
          vorrat: [
            vorratFood(
              _long,
              left: 450,
              manual: true,
              nutrition: label(kcal: 372, fat: 7, carbs: 59, protein: 13.5),
            ),
          ],
        );
        expectTextWhole(tester, find.text(_long));
        expect(rowText(tester, rowOf(_long)), contains('372 kcal'));
        expectBarText(tester, rowOf(_long), '372 kcal');
        for (final part in ['372 kcal', '450 g da']) {
          expectTextWhole(
            tester,
            find.descendant(of: rowOf(_long), matching: find.text(part)),
          );
        }
        _expectOnScreen(tester, plusOf(_long), width);
        _expectOnScreen(tester, find.byKey(searchFieldKey), width);
        _expectOnScreen(tester, find.bySemanticsLabel('Scannen'), width);
      });

      searchTest('K38/K39: a typed search at text size 2.0, ${width.round()} '
          'dp, ${theme.key}: nothing overflows, values show whole', (
        tester,
      ) async {
        await openSearch(
          tester,
          ways['Essen']!,
          theme: theme.value(),
          width: width,
          textScale: 2,
          vorrat: [vorratFood('Dinkelbrot Pack', left: 300)],
          hits: [
            hit(
              _longHit,
              brand: 'Harry',
              size: '500 g',
              nutrition: label(kcal: 219, fat: 2.7, carbs: 45, protein: 7.5),
            ),
          ],
        );
        await typeSearch(tester, 'Dinkelbrot');
        final row = rowOf('$_longHit Harry');
        expect(row, findsOneWidget);
        expectTextWhole(tester, find.text('$_longHit Harry'));
        expect(rowText(tester, row), contains('219 kcal'));
        expectBarText(tester, row, '219 kcal');
        expect(
          rowText(tester, row),
          isNot(contains('500 g')),
          reason: 'K50: no package size in a row of Essen',
        );
        _expectOnScreen(tester, plusOf('$_longHit Harry'), width);
        _expectOnScreen(tester, plusOf('Dinkelbrot Pack'), width);
        expect(tester.takeException(), isNull);
      });
    }
  }

  searchTest('K40: plus, back arrow and scan button are at least 48 by 48, '
      'the plus is named by its row', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [vorratFood('Bauernbrot', left: 320)],
      hits: [hit('Brot', brand: 'Vergro', nutrition: fullLabel(52))],
    );
    await typeSearch(tester, 'Brot');
    for (final labelText in [
      'Bauernbrot dazunehmen',
      'Vergro dazunehmen',
      'Zurück',
      'Scannen',
    ]) {
      final finder = find.bySemanticsLabel(labelText);
      expect(finder, findsWidgets, reason: labelText);
      final size = tester.getSemantics(finder.first).rect.size;
      expect(size.width, greaterThanOrEqualTo(48), reason: labelText);
      expect(size.height, greaterThanOrEqualTo(48), reason: labelText);
    }
  });
}
