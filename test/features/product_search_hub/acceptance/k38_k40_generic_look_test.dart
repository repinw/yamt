// K38 and K40 for the generic row and the switch Stück/Gramm: text size 2.0
// on a 360 dp screen, tap targets.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k85_support.dart';
import 'search_hub_scenario.dart';

const _width = 360.0;
const _scale = 2.0;

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    final theme = dark ? ThemeData.dark() : ThemeData.light();

    searchTest('K38: Essen, text size 2.0, 360 dp, $mode: the generic rows '
        'show in full, with their plus on the screen', (tester) async {
      await openCollecting(
        tester,
        essen,
        width: _width,
        textScale: _scale,
        theme: theme,
        off: await serverWith(eaten: [serverMilch, serverMilchFettarm]),
      );
      await typeSearch(tester, 'Milch');

      final row = rowOf('Milch, fettarm, 1,5 % Fett');
      expect(row, findsOneWidget, reason: 'the long name shows in full');
      expect(rowOf('Milch, 3,5 % Fett'), findsOneWidget);
      final text = rowText(tester, rowOf('Milch, 3,5 % Fett'));
      expect(text, contains('62 kcal'));
      expectBarText(tester, rowOf('Milch, 3,5 % Fett'), '62 kcal');
      expect(text, isNot(contains('je 100')), reason: 'no basis (A2, K50)');
      for (final name in ['Milch, 3,5 % Fett', 'Milch, fettarm, 1,5 % Fett']) {
        final plus = plusOf(name);
        expect(plus, findsOneWidget);
        final rect = tester.getRect(plus);
        expect(rect.right, lessThanOrEqualTo(_width), reason: 'plus of $name');
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.width, greaterThanOrEqualTo(48));
        expect(rect.height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
    });
  }

  searchTest('K38: Vorrat, text size 2.0, 360 dp: the list shows "6 Stück" '
      'and "je 125 g" and the switch sheet fits', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      width: _width,
      textScale: _scale,
      off: await serverWith(eaten: [serverApfel]),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Apfel');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Anzahl Apfel ändern'));
    await settle(tester);
    await typeInSheet(tester, '6');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Stück'), findsOneWidget);
    expect(find.text('Gramm'), findsOneWidget);
    expect(find.text('zusammen 750 g'), findsOneWidget);
    expect(find.text('Übernehmen'), findsOneWidget);
    for (final finder in [
      find.text('Stück'),
      find.text('Gramm'),
      find.text('Übernehmen'),
    ]) {
      final rect = tester.getRect(finder);
      expect(rect.right, lessThanOrEqualTo(_width));
      expect(rect.left, greaterThanOrEqualTo(0));
    }
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('6 Stück'), findsOneWidget);
    expect(find.text('je 125 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  searchTest('K40: the plus on Apfel is at least 48 by 48 and named '
      '"Apfel dazunehmen"', (tester) async {
    await openCollecting(
      tester,
      essen,
      off: await serverWith(eaten: [serverApfel]),
    );
    await typeSearch(tester, 'Apfel');

    expect(plusOf('Apfel'), findsOneWidget);
    final size = tester.getSize(plusOf('Apfel'));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  searchTest('K40: after the plus the check mark is named "Apfel ist dabei" '
      'and the bar "Liste öffnen, 1 gesammelt"', (tester) async {
    await openCollecting(
      tester,
      essen,
      off: await serverWith(eaten: [serverApfel]),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Apfel');
    await typeSearch(tester, 'Apfel');

    expect(find.bySemanticsLabel('Apfel ist dabei'), findsOneWidget);
    expect(barOf(1), findsWidgets);
  });
}
