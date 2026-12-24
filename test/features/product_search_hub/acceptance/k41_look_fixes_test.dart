import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'a2_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _long = 'Zarte Haferflocken Kleinblatt Bio';

Finder _textIn(String name, String text) =>
    find.descendant(of: rowOf(name), matching: find.text(text));

Color? _colorOf(WidgetTester tester, Finder finder) =>
    tester.widget<Text>(finder).style?.color;

/// A drink held in ml with [left] in stock and a package of [weight].
InventoryItem _drink(String name, {required int left, String? weight}) =>
    vorratFood(
      name,
      left: left,
      initial: 1500,
      unit: InventoryAmountUnit.milliliter,
      manual: true,
      weight: weight,
    );

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 411.0]) {
    searchTest('K41 (A2): Vorrat, a long name with its size "· 500 g" wraps '
        'as one text, the size is not split and the kcal stay at the top '
        'right, ${width.round()} dp', (tester) async {
      await openSearch(
        tester,
        ways['Vorrat']!,
        theme: AppTheme.light(),
        width: width,
        vorrat: [
          vorratFood(
            _long,
            left: 0,
            initial: 500,
            manual: true,
            weight: '500 g',
          ),
          vorratFood('Reis', manual: true),
        ],
      );
      final row = rowWith(_long);
      expectTitle(tester, row, [_long], exact: '$_long · 500 g');
      expect(
        titlePartOnOneLine(tester, row, [_long], '500 g'),
        isTrue,
        reason: 'the size "500 g" is not split over two lines',
      );
      final kcal = find.descendant(of: row, matching: find.text('60 kcal'));
      final title = find.descendant(
        of: row,
        matching: find.textContaining(_long),
      );
      expect(
        tester.getRect(kcal).top,
        lessThan(tester.getRect(title.first).top + 4),
        reason: 'the kcal stand on the first line of the name',
      );
      expect(
        tester.getRect(kcal).right,
        closeTo(tester.getRect(_textIn('Reis', '60 kcal')).right, 0.5),
        reason: 'the kcal column does not jump',
      );
      expect(tester.takeException(), isNull, reason: 'no overflow');
    });

    searchTest('K41: a long name wraps and its kcal stay at the top right, '
        '${width.round()} dp', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        theme: AppTheme.light(),
        width: width,
        vorrat: [
          vorratFood(_long, manual: true),
          vorratFood('Reis', manual: true),
        ],
      );
      final name = _textIn(_long, _long);
      final kcal = _textIn(_long, '60 kcal');
      expectTextWhole(tester, name);
      expect(
        tester.getRect(kcal).right,
        closeTo(tester.getRect(_textIn('Reis', '60 kcal')).right, 0.5),
        reason: 'the kcal column does not jump',
      );
      expect(
        tester.getRect(kcal).top,
        lessThan(tester.getRect(name).top + 4),
        reason: 'the kcal stand on the first line of the name',
      );
    });
  }

  // K42 is retired (2026-12-23, Fund F7): "· je 100 ml" no longer stands after
  // an amount; k50_right_end_test.dart holds the new rule (K50). What stays
  // from K42 is K16: the stock text is in the accent colour.
  for (final typed in [false, true]) {
    final place = typed ? 'as own pack' : 'in "Zuletzt"';
    searchTest('K16: $place the stock text "600 ml da" has the accent '
        'colour and stands alone', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        theme: AppTheme.light(),
        vorrat: [_drink('Milch', left: 600)],
      );
      if (typed) await typeSearch(tester, 'Milch');
      expect(
        find.descendant(of: rowOf('Milch'), matching: find.text('600 ml da')),
        findsOneWidget,
      );
      expect(
        _colorOf(tester, _textIn('Milch', '600 ml da')),
        isNot(_colorOf(tester, _textIn('Milch', 'Milch'))),
        reason: 'the stock text is not in the colour of the name',
      );
    });
  }

  searchTest('K43: at text size 2.0 the typed text stays on one line, the '
      'hint still shows whole', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      theme: AppTheme.light(),
      width: 360,
      textScale: 2,
    );
    final field = find.byKey(searchFieldKey);
    final hint = find.text('Essen suchen');
    expectTextWhole(tester, hint);
    final hintHeight = tester.getSize(hint).height;

    await typeSearch(tester, 'Ei');
    final oneLine = tester.getSize(field).height;
    expect(hintHeight, greaterThan(oneLine), reason: 'the hint wrapped');

    for (final text in ['Haferflocken', 'Haferflocken Kleinblatt Bio']) {
      await typeSearch(tester, text);
      expect(tester.getSize(field).height, oneLine, reason: text);
    }
  });
}
