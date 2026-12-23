import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'tray_harness.dart';

// Source: K77 in the criteria of the shopping list, changed 2026-12-22: "Geht
// aus" and "Zuletzt verwendet" in place of "Vorschläge" and the add line
// (bug report and user decision 2026-12-02). Every food from an AI photo, an
// AI text, the search or a barcode scan is eaten straight into the diary
// through the completion of the product search hub, with a result that only
// differs in the item the editor hands over; so the four ways differ here
// only in that item.

void main() {
  final ways = <(String, InventoryItem Function())>[
    ('AI estimate by photo', () => foundFood('Lasagne')),
    ('AI estimate by text', () => foundFood('Lasagne')),
    ('product from the search', () => foundFood('Lasagne')),
    (
      'barcode scan, not in the Vorrat',
      () => foundFood('Lasagne').copyWith(barcode: '4006381333931'),
    ),
  ];
  for (final (label, food) in ways) {
    testWidgets('K77: $label, no rest kept: Lasagne is under neither word', (
      tester,
    ) async {
      final app = await pumpDirectDiaryEat(tester);
      await eatStraightIntoDiary(tester, eatNowResult(food(), 200));
      expect(app.diary.entries, hasLength(1), reason: 'the entry is saved');

      await openShoppingPage(tester);

      await expectNoTrayTile(tester, 'Lasagne');
    });
  }

  testWidgets('K77: put into the Vorrat with "In den Vorrat", then eaten all '
      'from the Vorrat: "Leer" under both words (K118, K115)', (tester) async {
    final app = await pumpDirectDiaryEat(tester);
    await putIntoVorrat(tester, toVorratResult(foundFood('Lasagne')));
    final stored = (await app.vorrat.readAll()).single;

    await eatFromVorrat(tester, app, stored.id, 500);

    expect(app.diary.entries, hasLength(1));
    await openShoppingPage(tester);
    await expectUsedUpInTray(tester, 'Lasagne');
  });

  testWidgets('K77: put into the Vorrat by receipt, then eaten all from the '
      'Vorrat: "Leer" under both words (K118, K115)', (tester) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Lasagne').copyWith(receiptId: 'receipt-1')],
    );
    final stored = (await app.vorrat.readAll()).single;

    await eatFromVorrat(tester, app, stored.id, 500);

    await openShoppingPage(tester);
    await expectUsedUpInTray(tester, 'Lasagne');
  });

  testWidgets('K77: "Kombinieren" with a catalog food Ketchup that is eaten: '
      'Ketchup is under neither word, the used-up Magerquark is under both', (
    tester,
  ) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Magerquark').copyWith(receiptId: 'receipt-1')],
    );
    final stored = (await app.vorrat.readAll()).single;

    await eatCombinedWithFoundFood(
      tester,
      app,
      stored.id,
      500,
      foundFood('Ketchup'),
      50,
    );

    expect(app.diary.entries, hasLength(1), reason: 'the meal is eaten');
    await openShoppingPage(tester);
    await expectNoTrayTile(tester, 'Ketchup');
    await expectUsedUpInTray(tester, 'Magerquark');
  });
}
