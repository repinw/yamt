import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'acceptance_harness.dart';

// Source: K77 in lib/features/shoppinglist/CRITERIA.md, part "What I ate
// before this change is treated the same" (table of old Vorrat items).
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

  final notSuggested = <(String, InventoryItem)>[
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
  for (final (label, item) in notSuggested) {
    testWidgets('K77 old item: by hand, nothing left, $label: not suggested', (
      tester,
    ) async {
      await pumpDirectDiaryEat(tester, items: [item]);

      await openShoppingPage(tester);

      expect(textWords('Vorschläge · 0'), findsOneWidget);
      await openTab(tester, 'Vorschläge · 0');
      expect(find.text('Lasagne'), findsNothing);
      expect(textWords('Aufgebraucht'), findsNothing);
      await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.addButton));
      expect(addLineRow('Lasagne'), findsNothing);
    });
  }

  final suggested = <(String, InventoryItem)>[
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
  for (final (label, item) in suggested) {
    testWidgets('K77 old item: $label: suggested as Aufgebraucht (K31)', (
      tester,
    ) async {
      await pumpDirectDiaryEat(tester, items: [item]);

      await openShoppingPage(tester);

      expect(textWords('Vorschläge · 1'), findsOneWidget);
      await openTab(tester, 'Vorschläge · 1');
      expect(find.text('Lasagne'), findsOneWidget);
      expect(textWords('Aufgebraucht'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.addButton));
      expect(addLineRow('Lasagne'), findsOneWidget);
    });
  }

  testWidgets('K77 old item: by hand, some of it still left: not suggested '
      'as Aufgebraucht', (tester) async {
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

    expect(textWords('Aufgebraucht'), findsNothing);
    expect(textWords('Vorschläge · 0'), findsOneWidget);
  });
}
