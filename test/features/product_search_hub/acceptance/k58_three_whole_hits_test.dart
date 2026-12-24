// K58 (Look, S90): with the keyboard open, something collected and "Birne"
// typed, at least three whole hit rows stand between the search field and the
// two buttons on a 384 dp phone at text size 1.0, the screen visible down to
// 473 dp. The rows of the card on top count as hit rows, as do brand rows.
// Since Zeile K2 (user 2026-12-24, "nehmen k2") a row is about 65 dp high and
// the names stand on one line each (the table of K58).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'round2_harness.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _screen = 900.0;
const _visibleDownTo = 473.0;

void main() {
  setUpAll(loadAppFonts);

  // The line above the card takes room too: "je 100 g/ml" for "Birne" (A2,
  // K14) and "für 200 g" for "200g birne" (K62, A1).
  for (final (typed, line) in [
    ('Birne', 'je 100 g/ml'),
    ('200g birne', 'für 200 g'),
  ]) {
    for (final dark in [false, true]) {
      searchTest('K58: keyboard open, something collected, "$typed": three '
          'whole hit rows between the field and the buttons '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        await openRound3(
          tester,
          essenSnack,
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          vorrat: [
            vorratFood('Birne', brand: 'Hofgut', left: 300, serving: 150),
          ],
          off: await serverWith(
            eaten: [serverBirne],
            raw: [serverBirne],
            perWord: true,
            hits: [
              for (var i = 0; i < 5; i++)
                hit(
                  // One line each, as the criteria's table says (Zeile K2).
                  'Birne',
                  brand: 'Marke $i',
                  size: '190 g',
                  nutrition: fullLabel(50.0 + i),
                ),
            ],
          ),
        );
        await typeSearch(tester, 'Birne');
        await tester.tap(plusLike('Marke 0').first);
        await settle(tester);
        // The phone has a status bar of its own above the page.
        tester.view.padding = const FakeViewPadding(top: 32 * 3);
        tester.view.viewPadding = const FakeViewPadding(top: 32 * 3);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);
        tester.view.viewInsets = const FakeViewPadding(
          bottom: (_screen - _visibleDownTo) * 3,
        );
        addTearDown(tester.view.resetViewInsets);
        await tester.pump(const Duration(milliseconds: 300));
        await typeSearch(tester, typed);
        expect(
          find.text(line),
          typed == 'Birne' ? findsNWidgets(2) : findsWidgets,
          reason: 'the line above the card (and one at "Bestimmte Marke")',
        );

        final field = tester.getRect(find.byKey(searchFieldKey));
        final actions = tester.getRect(find.byKey(aiActionKey));
        expect(
          actions.bottom,
          lessThan(_visibleDownTo),
          reason: 'the buttons stand above the keyboard',
        );
        final whole =
            [
              for (var i = 0; i < searchRows.evaluate().length; i++)
                tester.getRect(searchRows.at(i)),
            ].where(
              (rect) =>
                  rect.top >= field.bottom - 0.5 &&
                  rect.bottom <= actions.top + 0.5,
            );
        expect(
          whole.length,
          greaterThanOrEqualTo(3),
          reason:
              'whole hit rows between the field (bottom ${field.bottom}) '
              'and the buttons (top ${actions.top})',
        );
        // Zeile K2: a row is about 65 dp high (it was about 57); the three
        // rows still fit with the heights K58 and K83 set (the arithmetic:
        // field 86, first row 112, row 65 + 1 divider, heading 30, buttons
        // from 353: the third row ends at 338).
        for (final rect in whole.take(3)) {
          expect(rect.height, inInclusiveRange(62, 68), reason: 'about 65 dp');
        }
      });
    }
  }
}
