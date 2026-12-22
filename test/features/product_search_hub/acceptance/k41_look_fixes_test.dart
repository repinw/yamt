import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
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

  searchTest('K42: in "Zuletzt" a drink says its size, a dot and "je 100 ml"', (
    tester,
  ) async {
    await openSearch(
      tester,
      ways['Essen']!,
      theme: AppTheme.light(),
      vorrat: [_drink('Cola', left: 0, weight: '1.5 l')],
    );
    expect(rowText(tester, rowOf('Cola')), contains('1,5 l · je 100 ml'));
  });

  for (final typed in [false, true]) {
    final place = typed ? 'as own pack' : 'in "Zuletzt"';
    searchTest('K42: $place a drink in stock says stock, a dot and '
        '"je 100 ml", only the stock in the accent colour', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        theme: AppTheme.light(),
        vorrat: [_drink('Milch', left: 600)],
      );
      if (typed) await typeSearch(tester, 'Milch');
      expect(
        rowText(tester, rowOf('Milch')),
        contains('600 ml da · je 100 ml'),
      );
      final muted = _colorOf(tester, _textIn('Milch', 'je 100 ml'));
      expect(_colorOf(tester, _textIn('Milch', '·')), muted);
      expect(_colorOf(tester, _textIn('Milch', '600 ml da')), isNot(muted));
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
    final hint = find.text('Was hast du gegessen?');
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
