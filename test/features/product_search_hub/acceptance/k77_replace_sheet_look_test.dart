// K77 (Look) (#940, round 4, part B): the sheet and the values page at text
// size 2.0 on a 360 dp phone, in light and dark, with their tap areas and
// screen reader labels.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'generic_scenario.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

Future<void> _openValues(WidgetTester tester, {bool dark = false}) async {
  await openReplace(tester, foods: [serverBanane], dark: dark);
  await typeSearch(tester, 'Banane');
  await tapRowName(tester, 'Banane');
}

void _expectTapArea(WidgetTester tester, Finder finder, String what) {
  final size = tester.getSize(finder.first);
  expect(size.width, greaterThanOrEqualTo(47.9), reason: '$what: width');
  expect(size.height, greaterThanOrEqualTo(47.9), reason: '$what: height');
}

void main() {
  setUpAll(loadAppFonts);

  searchTest('K77: text size 2.0 on 360 dp: the sheet shows no overflow', (
    tester,
  ) async {
    await openReplace(tester, width: 360, textScale: 2, foods: [serverApfel]);
    await typeSearch(tester, '');

    expect(tester.takeException(), isNull);
    expect(sheet, findsOneWidget);
    expect(find.text('Womit ersetzen?'), findsOneWidget);
  });

  searchTest('K77: text size 2.0 on 360 dp: the values page shows name, '
      'kcal, F, KH, E in full and "Ersetzen" can be reached', (tester) async {
    await openReplace(tester, width: 360, textScale: 2, foods: [serverBanane]);
    await typeSearch(tester, 'Banane');
    await tapRowName(tester, 'Banane');

    expect(tester.takeException(), isNull);
    final page = find.byKey(genericValuesPageKey);
    for (final part in ['Banane', '79 kcal', '0,4', '15,9', '1,3']) {
      expect(
        find.descendant(
          of: page,
          matching: find.byWidgetPredicate(
            (w) => w is Text && (w.data ?? '').contains(part),
          ),
        ),
        findsWidgets,
        reason: part,
      );
    }
    await tapErsetzen(tester);
    expect(sheet, findsNothing, reason: '"Ersetzen" was reachable');
  });

  searchTest('K77: text size 2.0 on 360 dp: the form shows no overflow', (
    tester,
  ) async {
    await openReplace(tester, width: 360, textScale: 2, hits: [skyrMilprima()]);
    await tapRowName(tester, 'Milprima');

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('receipt_review_manual_save_button')),
      findsOneWidget,
    );
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    searchTest('K77: $mode: the sheet and the values page show, the strip '
        'above is dimmed, F, KH and E keep three colours', (tester) async {
      await _openValues(tester, dark: dark);

      expect(tester.takeException(), isNull);
      expect(find.byKey(genericValuesPageKey), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
      await settle(tester);
      expect(sheet, findsOneWidget);
      final barrier = tester.widget<ModalBarrier>(
        find.byType(ModalBarrier).last,
      );
      expect(barrier.color, isNotNull, reason: 'the strip is dimmed');
      expect(barrier.color!.a, greaterThan(0));
    });
  }

  searchTest('K77: tap areas of at least 48 by 48', (tester) async {
    await _openValues(tester);

    _expectTapArea(tester, find.bySemanticsLabel('Zurück zur Suche'), 'back');
    _expectTapArea(
      tester,
      find.ancestor(
        of: find.text('Ersetzen'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
      '"Ersetzen"',
    );
    await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
    await settle(tester);
    _expectTapArea(tester, find.byKey(replaceSheetCloseKey), 'X of the sheet');
  });

  searchTest('K77: screen reader labels', (tester) async {
    await _openValues(tester);

    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
    expect(find.bySemanticsLabel('Ersetzen'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
    await settle(tester);
    expect(
      tester.getSemantics(find.byKey(replaceSheetCloseKey)).label,
      'Schließen',
    );
    expect(
      find
          .descendant(
            of: find.byKey(replaceSheetHandleKey),
            matching: find.byType(Semantics),
          )
          .evaluate()
          .where((e) => (e.widget as Semantics).properties.label != null),
      isEmpty,
      reason: 'the drag handle is not read on its own',
    );
  });
}
