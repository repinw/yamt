import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'acceptance_harness.dart';

// Source: K6 in lib/features/inventory/CRITERIA.md (bug report and user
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
    testWidgets('K6: $label, no rest kept: no question after Ins Tagebuch', (
      tester,
    ) async {
      final app = await pumpDirectDiaryEat(tester);

      await eatStraightIntoDiary(tester, eatNowResult(food(), 200));

      expect(app.diary.entries, hasLength(1), reason: 'the entry is saved');
      expect(lowStockQuestion, findsNothing);
      expect(await openShoppingEntries(app), isEmpty);
    });
  }

  testWidgets('K6: "Kombinieren" with a catalog food Ketchup that is eaten: '
      'no question after Ins Tagebuch', (tester) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Magerquark').copyWith(receiptId: 'receipt-1')],
    );
    final stored = (await app.vorrat.readAll()).single;

    await eatCombinedWithFoundFood(
      tester,
      app,
      stored.id,
      200,
      foundFood('Ketchup'),
      50,
    );

    expect(app.diary.entries, hasLength(1), reason: 'the meal is eaten');
    expect(lowStockQuestion, findsNothing);
    final open = await openShoppingEntries(app);
    expect(open.map((item) => item.name), isNot(contains('Ketchup')));
  });
}
