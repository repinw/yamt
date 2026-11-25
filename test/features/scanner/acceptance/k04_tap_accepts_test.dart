import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('K4: tapping the suggestion makes it the product of the line', (
    tester,
  ) async {
    final h = AcceptanceHarness()
      ..serverHits = [AcceptanceHarness.hit('Bananen lose')];
    h.catalog.catalog = [
      GlobalFoodItem.create(
        id: 'cat-bananen',
        name: 'Bananen',
        storeName: 'REWE',
        now: DateTime(2026, 11),
      ),
    ];
    h.aiReads(
      lines: [(id: 'l1', raw: 'Bananen Lose MT', name: 'Bananen lose')],
    );
    await h.pump(tester);
    await h.scan(tester);
    expect(h.isSelected(h.line(tester, 'l1')), isFalse);

    await tester.tap(find.byKey(suggestionKey('l1')));
    await tester.pumpAndSettle();

    final accepted = h.line(tester, 'l1');
    expect(h.isSelected(accepted), isTrue);
    expect(accepted.matchedProduct!.name, 'Bananen lose');
    expect(h.saveEnabled(tester), isTrue);
  });
}
