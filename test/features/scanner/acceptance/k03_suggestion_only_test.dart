import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

import 'acceptance_harness.dart';

void main() {
  const printed = 'Bananen Lose MT';

  testWidgets('K3: a poorly fitting server hit is shown as a suggestion and '
      'stays unselected', (tester) async {
    final h = AcceptanceHarness()
      ..serverHits = [
        AcceptanceHarness.hit(
          'Protein Knuspermüsli mit Bananen & Zartbitterschokolade',
        ),
      ]
      ..aiReads(lines: [(id: 'l1', raw: printed, name: 'Bananen lose')]);
    await h.pump(tester);
    await h.scan(tester);

    expect(
      find.descendant(
        of: find.byKey(suggestionKey('l1')),
        matching: find.text(
          'Protein Knuspermüsli mit Bananen & Zartbitterschokolade',
        ),
      ),
      findsOneWidget,
    );
    expect(h.isSelected(h.line(tester, 'l1')), isFalse);
    expect(h.saveEnabled(tester), isFalse);
  });

  testWidgets('K3: the suggestion is the first candidate in the order of '
      'B8', (tester) async {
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
    h.aiReads(lines: [(id: 'l1', raw: printed, name: 'Bananen lose')]);
    await h.pump(tester);
    await h.scan(tester);

    expect(
      find.descendant(
        of: find.byKey(suggestionKey('l1')),
        matching: find.text('Bananen lose'),
      ),
      findsOneWidget,
    );
    expect(h.isSelected(h.line(tester, 'l1')), isFalse);
  });

  testWidgets('K3: a line without candidates shows no suggestion and stays '
      'open', (tester) async {
    final h = AcceptanceHarness()
      ..aiReads(lines: [(id: 'l1', raw: printed, name: 'Bananen lose')]);
    await h.pump(tester);
    await h.scan(tester);

    expect(find.byKey(suggestionKey('l1')), findsNothing);
    expect(h.isSelected(h.line(tester, 'l1')), isFalse);
    expect(find.byType(FilledButton), findsWidgets);
  });
}
