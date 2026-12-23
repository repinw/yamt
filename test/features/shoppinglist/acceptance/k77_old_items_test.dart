import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

// Source: K77 in the criteria of the shopping list (changed 2026-12-22), part
// "What I ate before this change is treated the same" (table of old Vorrat
// items).
//
// The items are stored the way the app stored them before the change: no
// mark of any kind. The app starts with them in the Vorrat and a known
// update status (a one-time migration of stored data may run then), and the
// shopping page is opened. Nothing here depends on how the migration is
// built, only on what the page shows afterwards.
void main() {
  final added = DateTime.now().subtract(const Duration(days: 1));

  // Added by hand, nothing left, last used [lastUse].
  InventoryItem byHand({DateTime? lastUse}) => foundFood('Lasagne').copyWith(
    entryDate: added,
    origin: InventoryItemOrigin.manualAdd,
    quantity: 0,
    currentAmount: 0,
    lastConsumedAt: lastUse,
  );

  final notOffered = <(String, InventoryItem)>[
    ('used up at the moment it was added', byHand(lastUse: added)),
    (
      'last use 30 seconds after adding',
      byHand(lastUse: added.add(const Duration(seconds: 30))),
    ),
    (
      'last use exactly 1 minute after adding',
      byHand(lastUse: added.add(const Duration(minutes: 1))),
    ),
    (
      'last use at breakfast time, added in the evening',
      byHand(lastUse: added.subtract(const Duration(hours: 12))),
    ),
  ];
  for (final (label, item) in notOffered) {
    testWidgets('K77 old item: by hand, nothing left, $label: under neither '
        'word', (tester) async {
      await pumpDirectDiaryEat(tester, items: [item]);

      await openShoppingPage(tester);

      await expectNoTrayTile(tester, 'Lasagne');
    });
  }

  final offered = <(String, InventoryItem)>[
    (
      'last use 2 minutes after adding',
      byHand(lastUse: added.add(const Duration(minutes: 2))),
    ),
    (
      'used up later than the moment it was added',
      byHand(lastUse: added.add(const Duration(hours: 5))),
    ),
    (
      'added from a receipt, nothing left',
      foundFood('Lasagne').copyWith(
        entryDate: added,
        receiptId: 'receipt-1',
        quantity: 0,
        currentAmount: 0,
        lastConsumedAt: added,
      ),
    ),
  ];
  for (final (label, item) in offered) {
    testWidgets('K77 old item: $label: "Leer" under both words (K118, '
        'K115)', (tester) async {
      await pumpDirectDiaryEat(tester, items: [item]);

      await openShoppingPage(tester);

      await expectUsedUpInTray(tester, 'Lasagne');
    });
  }

  testWidgets('K77 old item: by hand, some of it still left: not as "Leer" '
      '(not used up)', (tester) async {
    await pumpDirectDiaryEat(
      tester,
      items: [
        foundFood('Lasagne').copyWith(
          entryDate: added,
          origin: InventoryItemOrigin.manualAdd,
          currentAmount: 200,
          lastConsumedAt: added,
        ),
      ],
    );

    await openShoppingPage(tester);

    for (final word in [TrayWord.stock, TrayWord.recent]) {
      await pickTrayWord(tester, word);
      if (trayTile('Lasagne').evaluate().isNotEmpty) {
        expect(trayLines(tester, 'Lasagne'), isNot(contains('Leer')));
      }
    }
  });
}
