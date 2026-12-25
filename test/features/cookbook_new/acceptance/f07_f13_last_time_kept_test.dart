// F7, F13, F14 after "Merken" / "Als Fassung merken": the kept Fassung shows
// the values of the cooking without "≈", the Kochbuch card too, and deleting
// it and "Rückgängig" bring its values back.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  // The test font is one em wide per glyph; these rows need the real one.
  setUpAll(loadRealFonts);

  const keptId = 'v-kept';
  final records = [
    lastCook(perPortion: fourValues),
    lastCook(versionId: keptId, perPortion: fourValues),
  ];

  Future<ShownApp> openKept(WidgetTester tester) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: records,
      versions: [haehnchen(id: keptId, name: 'Fassung 2')],
    );
    await showPage(tester, app, choose: keptId);
    return app;
  }

  testWidgets('F14: the kept Fassung shows the cooking\'s values without "≈", '
      'not its own estimate', (tester) async {
    await openKept(tester);

    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
    expect(
      txt('pro Portion · zuletzt gekocht am 22. Dez.', within: note),
      findsOneWidget,
    );
    expect(tableRows(tester)['Brennwert'], '560 kcal');
  });

  testWidgets('F6: the page opens with the Fassung that was cooked, not the '
      'kept one', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: records,
      versions: [haehnchen(id: keptId, name: 'Fassung 2')],
    );

    expect(txtHas('Original', within: button), findsOneWidget);
  });

  testWidgets('F7: the Kochbuch card shows the values of the cooking', (
    tester,
  ) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: records,
      versions: [haehnchen(id: keptId, name: 'Fassung 2')],
    );

    final card = await tester.runAsync(() => cardPortion(app));

    expect(card!.values.kcal, 560);
    expect(card.estimated, isFalse);
  });

  testWidgets('F13: delete the kept Fassung: it leaves the menu; '
      '"Rückgängig" brings the Fassung and its values back', (tester) async {
    final app = await openKept(tester);
    await openMenu(tester);

    await tester.tap(find.byKey(key('recipe-version-delete-$keptId')));
    await settlePage(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Fassung löschen'),
      ),
    );
    await settlePage(tester);
    await tester.runAsync(app.settle);
    await openMenu(tester);
    expect(find.byKey(key('recipe-version-$keptId')), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await settlePage(tester);

    await tester.tap(find.text('Rückgängig'));
    await settlePage(tester);
    await tester.runAsync(app.settle);
    await openMenu(tester);
    await tester.tap(find.byKey(key('recipe-version-$keptId')));
    await settlePage(tester);

    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
    expect(
      txt('pro Portion · zuletzt gekocht am 22. Dez.', within: note),
      findsOneWidget,
    );
  });
}
