// Source: K132 of lib/features/shoppinglist/CRITERIA.md (issue #1068): when
// the Vorrat items cannot be loaded. The page is the one the app shows
// (`InventoryShoppingListPage`), with a Vorrat that fails to load first and
// loads after the retry; so the test holds for any way the failure reaches
// the list page.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  Finder retry() => keyed('shopping_list_tray_retry');

  testWidgets('K132: "Geht aus" shows "Erneut versuchen" in place of its '
      'tiles; a tap loads them again', (tester) async {
    final vorrat = FlakyVorrat([
      nearlyEmptyPack('b1', 'Butter'),
    ], failing: true);
    await pumpAppShoppingPage(tester, vorrat: vorrat);

    await pickTrayWord(tester, TrayWord.stock);

    expect(retry(), findsOneWidget);
    expect(
      find.descendant(of: retry(), matching: find.text('Erneut versuchen')),
      findsOneWidget,
    );
    expect(trayNames(tester), isEmpty, reason: 'no tiles');
    expect(find.text('Im Vorrat geht gerade nichts aus.'), findsNothing);
    expect(find.textContaining('Vorschläge'), findsNothing);

    vorrat.failing = false;
    await tapAndSettle(tester, retry());

    expect(retry(), findsNothing);
    expect(trayTile('Butter'), findsOneWidget);
  });

  testWidgets('K132: "Zuletzt verwendet" shows the ticked entries and under '
      'them the same button', (tester) async {
    final vorrat = FlakyVorrat([], failing: true);
    await pumpAppShoppingPage(
      tester,
      vorrat: vorrat,
      stored: [storedTicked('Brot', at: hoursBefore(2))],
    );

    expect(trayTile('Brot'), findsOneWidget);
    expect(retry(), findsOneWidget);
    expect(
      tester.getTopLeft(retry()).dy,
      greaterThan(tester.getBottomLeft(trayTile('Brot')).dy - 1),
      reason: 'the button stands under the tiles',
    );
    expect(find.textContaining('Vorschläge'), findsNothing);
  });
}
