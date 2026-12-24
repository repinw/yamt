// K57 (Fund F8): F, KH and E stand in fixed columns. K49 (Fund F6): the
// hints of the empty field stand on one line on the user's 384 dp phone, at
// text size 1.0, with the same font size as on a wider phone.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
import 'k85_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

double _hintSize(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.fontSize!;

void main() {
  setUpAll(loadAppFonts);

  searchTest('K57: in "Zuletzt" F, KH and E start at the same place in every '
      'row, in this order, on 384 dp', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      width: 384,
      theme: AppTheme.light(),
      vorrat: [
        vorratFood(
          'Birne',
          manual: true,
          nutrition: label(kcal: 57, fat: 0.3, carbs: 12, protein: 0.4),
        ),
        vorratFood(
          'Haferflocken',
          manual: true,
          nutrition: label(kcal: 372, fat: 7, carbs: 58.7, protein: 13.5),
        ),
      ],
    );
    final birne = rowWith('Birne');
    final hafer = rowWith('Haferflocken');
    expect(
      columnX(tester, birne, 'F'),
      closeTo(columnX(tester, hafer, 'F'), 0.5),
    );
    expect(
      columnX(tester, birne, 'KH'),
      closeTo(columnX(tester, hafer, 'KH'), 0.5),
      reason: '"KH" starts where "KH" starts in the row below',
    );
    expect(
      columnX(tester, birne, 'E'),
      closeTo(columnX(tester, hafer, 'E'), 0.5),
    );
    expect(columnX(tester, birne, 'F'), lessThan(columnX(tester, birne, 'KH')));
    expect(columnX(tester, birne, 'KH'), lessThan(columnX(tester, birne, 'E')));
  });

  searchTest('K57: under "Bestimmte Marke" the columns line up, and a stock '
      'text "3 Stück da" still fits beside them on 384 dp', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      width: 384,
      theme: AppTheme.light(),
      vorrat: [
        vorratFood(
          'Apfel',
          left: 3,
          unit: InventoryAmountUnit.piece,
          nutrition: label(kcal: 52, fat: 0.4, carbs: 14, protein: 0.3),
        ),
      ],
      hits: [
        foodHit(
          'Apfel',
          brand: 'Vergro',
          nutrition: label(kcal: 52, fat: 0.2, carbs: 11.4, protein: 0.3),
        ),
        foodHit(
          'Apfel',
          brand: 'Edeka',
          nutrition: label(kcal: 61, fat: 7, carbs: 58.7, protein: 13.5),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    final vergro = rowWith('Vergro');
    final edeka = rowWith('Edeka');
    for (final letters in ['F', 'KH', 'E']) {
      expect(
        columnX(tester, vergro, letters),
        closeTo(columnX(tester, edeka, letters), 0.5),
        reason: '"$letters" stands under "$letters"',
      );
    }
    final own = rowWith('Apfel');
    expect(rowText(tester, own), contains('3 Stück da'));
    expect(
      onOneLine(
        tester,
        find.descendant(of: own, matching: find.text('3 Stück da')),
      ),
      isTrue,
    );
    final m = macros(tester, own, ('0,4', '14', '0,3'));
    expect(m.kh.top, m.f.top, reason: 'F, KH, E on one line');
    expect(m.e.top, m.f.top, reason: 'F, KH, E on one line');
    final stock = tester.getRect(
      find.descendant(of: own, matching: find.text('3 Stück da')),
    );
    expect(stock.bottom, lessThanOrEqualTo(m.f.top + 1), reason: 'line 1');
    expect(tester.takeException(), isNull);
  });

  for (final entry in {
    'Essen': 'Essen suchen',
    'Vorrat': 'Vorrat auffüllen',
  }.entries) {
    searchTest('K49: ${entry.key}, the hint "${entry.value}" stands on one '
        'line on 384 dp at text size 1.0, in the font size of 411 dp', (
      tester,
    ) async {
      await openSearch(tester, ways[entry.key]!, theme: AppTheme.light());
      final wide = _hintSize(tester, entry.value);
      await openSearch(
        tester,
        ways[entry.key]!,
        width: 384,
        theme: AppTheme.light(),
      );

      expect(find.text(entry.value), findsOneWidget, reason: 'the hint stays');
      expect(onOneLine(tester, find.text(entry.value)), isTrue);
      expect(_hintSize(tester, entry.value), wide, reason: 'no smaller font');
      expect(find.text('Scannen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
