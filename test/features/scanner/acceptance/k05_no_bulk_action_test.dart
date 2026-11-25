import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('K5: no bulk action; saving stays blocked until the third line '
      'is handled', (tester) async {
    final h = AcceptanceHarness()
      ..serverHits = [AcceptanceHarness.hit('Treffer Server')];
    h.aliases.seed(
      store: 'REWE',
      printedLine: 'Bananen Lose MT',
      productId: 'bananen',
      productName: 'Bananen',
      own: true,
    );
    h.aiReads(
      lines: [
        (id: 'l1', raw: 'Bananen Lose MT', name: 'Bananen lose'),
        (id: 'l2', raw: 'Haferflocken Zart', name: 'Haferflocken'),
        (id: 'l3', raw: 'Milch 1,5%', name: 'Milch'),
      ],
    );
    await h.pump(tester);
    await h.scan(tester);

    // l1 pre-filled by own alias; l2 picked by the cook.
    expect(h.isSelected(h.line(tester, 'l1')), isTrue);
    h
        .controller(tester)
        .selectCandidate('l2', h.line(tester, 'l2').candidates.first);
    await tester.pumpAndSettle();
    expect(h.isSelected(h.line(tester, 'l2')), isTrue);

    expect(find.byKey(bulkButtonKey), findsNothing);
    expect(find.text('Alle Vorschläge übernehmen'), findsNothing);
    expect(h.isSelected(h.line(tester, 'l3')), isFalse);
    expect(h.saveEnabled(tester), isFalse);

    h.controller(tester).toggleIgnore('l3');
    await tester.pumpAndSettle();
    expect(h.saveEnabled(tester), isTrue);
  });
}
