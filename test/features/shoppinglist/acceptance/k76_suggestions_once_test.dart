// Source: K76 of lib/features/shoppinglist/CRITERIA.md (phone findings of the
// user 2026-11-25; changed 2026-12-22: "Geht aus" and "Zuletzt verwendet" in
// place of the tab "Vorschläge"). The suggestions come from the Vorrat, as on
// the page the app shows.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  // Räucherlachs of 3 brands, Magerquark of 4 brands, Lasagne 4 times, all
  // used up, plus 38 other used up foods: counted once each that makes 41.
  FakeInventoryItemRepository vorrat() => FakeInventoryItemRepository([
    usedUpPack('s1', 'Räucherlachs', brand: 'Marke A'),
    usedUpPack('s2', 'Räucherlachs', brand: 'Marke B'),
    usedUpPack('s3', 'Räucherlachs', brand: 'Marke C'),
    usedUpPack('q1', 'Magerquark', brand: 'Marke A'),
    usedUpPack('q2', 'Magerquark', brand: 'Marke B'),
    usedUpPack('q3', 'Magerquark', brand: 'Marke C'),
    usedUpPack('q4', 'Magerquark', brand: 'Marke D'),
    usedUpPack('l1', 'Lasagne'),
    usedUpPack('l2', 'Lasagne'),
    usedUpPack('l3', 'Lasagne'),
    usedUpPack('l4', 'Lasagne'),
    for (var i = 1; i <= 38; i++)
      usedUpPack('o$i', 'Vorrat ${i.toString().padLeft(2, '0')}'),
  ]);

  for (final word in [TrayWord.stock, TrayWord.recent]) {
    testWidgets(
      'K76: under "${word == TrayWord.stock ? 'Geht aus' : 'Zuletzt'}" '
      'each item stands once and "Alle N" counts it once',
      (tester) async {
        await pumpAppShoppingPage(tester, vorrat: vorrat());
        await pickTrayWord(tester, word);

        expect(trayMoreWord(tester), 'Alle 41');
        await tapAndSettle(tester, keyed('shopping_list_tray_more'));
        final names = await collectTrayNames(tester);
        expect(names, hasLength(41));
        for (final name in ['Räucherlachs', 'Magerquark', 'Lasagne']) {
          expect(
            names.where((tile) => tile == name),
            hasLength(1),
            reason: name,
          );
        }
      },
    );
  }
}
