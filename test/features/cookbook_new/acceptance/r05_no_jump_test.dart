// R5: the page does not jump when the values arrive (and F1: nor when a
// cooking runs and the versions finish loading).
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

void main() {
  // The test font is one em wide per glyph, so its macros would wrap.
  setUpAll(loadRealFonts);

  /// Where the parts below the values line stand.
  List<Offset> places(WidgetTester tester) => [
    for (final finder in [
      find.byKey(key('recipe-version')),
      find.byKey(key('recipe-ingredient-0')),
      txtCi('Zubereitung'),
      txt('Das Hack anbraten.'),
    ])
      tester.getTopLeft(finder.first),
  ];

  testWidgets('R5: the waiting line stands in the first frame, and the '
      'parts stay where they were when the values come', (tester) async {
    final app = await openHousehold(
      tester,
      recipes: [pageOriginal(hasEstimate: false)],
    );
    app.estimates.hold();
    await showPage(tester, app);

    expect(txt('Nährwerte werden geschätzt …'), findsOneWidget);
    expect(find.byKey(key('recipe-values')), findsNothing);
    expect(txtHas('0 kcal'), findsNothing);
    final before = places(tester);
    final tableBefore = tester.getTopLeft(nutritionTable);

    app.estimates.release();
    await settlePage(tester);

    expect(txt('Nährwerte werden geschätzt …'), findsNothing);
    expect(textOf(find.byKey(key('recipe-values'))), startsWith('≈ 999 kcal'));
    expect(places(tester), before);
    expect(tester.getTopLeft(nutritionTable), tableBefore);
  });

  testWidgets('R5: the waiting line is as high as the values line', (
    tester,
  ) async {
    final app = await openHousehold(
      tester,
      recipes: [pageOriginal(hasEstimate: false)],
    );
    app.estimates.hold();
    await showPage(tester, app);
    final waiting = topOf(tester, find.byKey(key('recipe-version')));

    app.estimates.release();
    await settlePage(tester);

    expect(topOf(tester, find.byKey(key('recipe-version'))), waiting);
  });

  testWidgets('F1: while a cooking of a Fassung runs, the parts do not move '
      'from the first frame the body shows until the versions are loaded', (
    tester,
  ) async {
    final app = await openHousehold(
      tester,
      versions: [haehnchen()],
      runs: [runOf(haehnchenLines, versionId: 'v-haehnchen')],
    );
    await showPage(tester, app, settle: false);
    // The first frame in which the body of the page is there.
    final body = find.byKey(key('recipe-ingredient-0'));
    for (var i = 0; i < 100 && body.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
    }
    final first = places(tester);

    await settlePage(tester);

    expect(places(tester), first);
  });
}
