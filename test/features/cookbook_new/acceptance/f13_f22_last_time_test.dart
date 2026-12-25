// F13: "Wie letztes Mal" stays when the Fassung cooked last is deleted;
// F22: "Vorbereiten" hands over "Wie letztes Mal" and the portions shown;
// Z7: choosing or cooking it never asks the AI.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';

import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  Map<String, String> startedWith(PageApp page) =>
      Uri.parse(page.location).queryParameters;

  testWidgets('F13: the Fassung cooked last is deleted: "Wie letztes Mal" '
      "stays with that cooking's values, the page shows the Original", (
    tester,
  ) async {
    await openLastTimePage(
      tester,
      lastCooks: [lastCook(versionId: 'v-haehnchen', perPortion: fourValues)],
      versions: [haehnchen()],
    );
    expect(txtHas('Mit Hähnchenhack', within: button), findsOneWidget);
    await openMenu(tester);

    await tester.tap(find.byKey(key('recipe-version-delete-v-haehnchen')));
    await settlePage(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Fassung löschen'),
      ),
    );
    await settlePage(tester);
    await openMenu(tester);

    expect(find.byKey(key('recipe-version-v-haehnchen')), findsNothing);
    expect(
      txtHas('Wie letztes Mal · 22. Dez.', within: lastEntry),
      findsOneWidget,
    );
    expect(textOf(lastEntry), contains('560 kcal F 14 g KH 62 g E 46 g'));
    expect(find.byKey(key('recipe-version-delete-last-cook')), findsNothing);
  });

  testWidgets('F22: "Vorbereiten" at "Wie letztes Mal" starts the cooking '
      'for 6 portions with that Fassung', (tester) async {
    final page = await openLastTimePage(
      tester,
      lastCooks: [sixCook()],
      choose: lastCookId,
    );

    await tester.tap(find.byKey(key('recipe-cook')));
    await settlePage(tester);

    expect(page.location, startsWith('/home/cook/'));
    expect(startedWith(page)[AppRoutes.homeCookVersionParam], lastCookId);
    expect(startedWith(page)[AppRoutes.homeCookPortionsParam], '6');
  });

  testWidgets('F22: after "Bei 850 g bleiben" at 4 portions "Vorbereiten" '
      'starts for 4 with "Wie letztes Mal"', (tester) async {
    final page = await openLastTimePage(
      tester,
      lastCooks: [sixCook()],
      choose: lastCookId,
    );
    await tester.tap(find.byTooltip('Eine Portion weniger'));
    await settlePage(tester);
    await tester.tap(find.byTooltip('Eine Portion weniger'));
    await settlePage(tester);
    await tester.tap(txt('Bei 850 g bleiben'));
    await settlePage(tester);

    await tester.tap(find.byKey(key('recipe-cook')));
    await settlePage(tester);

    expect(startedWith(page)[AppRoutes.homeCookVersionParam], lastCookId);
    expect(startedWith(page)[AppRoutes.homeCookPortionsParam], '4');
  });

  testWidgets('Z7: opening the page at "Wie letztes Mal" asks the AI for '
      'neither the estimate nor the steps', (tester) async {
    final app = await openLastTimeHousehold(tester, lastCooks: [sixCook()]);
    await showPage(tester, app, choose: lastCookId);
    await tester.runAsync(app.settle);

    expect(app.estimates.calls, 0);
    expect(app.assignments.calls, 0);
  });
}
