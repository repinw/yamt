import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'acceptance_harness.dart';

// Source: K77 in lib/features/shoppinglist/CRITERIA.md (bug report and user
// decision 2026-12-02). Every food from an AI photo, an AI text, the search
// or a barcode scan is eaten straight into the diary through the completion
// of the product search hub, with a result that only differs in the item the
// editor hands over; so the four ways differ here only in that item.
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
    testWidgets('K77: $label, no rest kept: Lasagne is not suggested', (
      tester,
    ) async {
      final app = await pumpDirectDiaryEat(tester);
      await eatStraightIntoDiary(tester, eatNowResult(food(), 200));
      expect(app.diary.entries, hasLength(1), reason: 'the entry is saved');

      await openShoppingPage(tester);

      expect(textWords('Vorschläge · 0'), findsOneWidget);
      await openTab(tester, 'Vorschläge · 0');
      expect(find.text('Lasagne'), findsNothing);
      expect(textWords('Aufgebraucht'), findsNothing);
      await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.addButton));
      expect(addLineRow('Lasagne'), findsNothing);
    });
  }

  testWidgets('K77: put into the Vorrat with "In den Vorrat", then eaten all '
      'from the Vorrat: suggested as Aufgebraucht (K31)', (tester) async {
    final app = await pumpDirectDiaryEat(tester);
    await putIntoVorrat(tester, toVorratResult(foundFood('Lasagne')));
    final stored = (await app.vorrat.readAll()).single;

    await eatFromVorrat(tester, app, stored.id, 500);

    expect(app.diary.entries, hasLength(1));
    await openShoppingPage(tester);
    expect(textWords('Vorschläge · 1'), findsOneWidget);
    await openTab(tester, 'Vorschläge · 1');
    expect(find.text('Lasagne'), findsOneWidget);
    expect(textWords('Aufgebraucht'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.addButton));
    expect(addLineRow('Lasagne'), findsOneWidget);
  });

  testWidgets('K77: put into the Vorrat by receipt, then eaten all from the '
      'Vorrat: suggested as Aufgebraucht (K31)', (tester) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Lasagne').copyWith(receiptId: 'receipt-1')],
    );
    final stored = (await app.vorrat.readAll()).single;

    await eatFromVorrat(tester, app, stored.id, 500);

    await openShoppingPage(tester);
    expect(textWords('Vorschläge · 1'), findsOneWidget);
    await openTab(tester, 'Vorschläge · 1');
    expect(find.text('Lasagne'), findsOneWidget);
    expect(textWords('Aufgebraucht'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.addButton));
    expect(addLineRow('Lasagne'), findsOneWidget);
  });

  testWidgets('K77: "Kombinieren" with a catalog food Ketchup that is eaten: '
      'Ketchup is not suggested, the used-up Magerquark is (K31)', (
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
    expect(textWords('Vorschläge · 1'), findsOneWidget);
    await openTab(tester, 'Vorschläge · 1');
    expect(find.text('Ketchup'), findsNothing);
    expect(find.text('Magerquark'), findsOneWidget);
    expect(textWords('Aufgebraucht'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.addButton));
    expect(addLineRow('Ketchup'), findsNothing);
    expect(addLineRow('Magerquark'), findsOneWidget);
  });
}
