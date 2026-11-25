import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets("K9: others' exact alias is only the suggestion", (tester) async {
    final h = AcceptanceHarness()
      ..serverHits = [AcceptanceHarness.hit('Bananen lose')];
    h.aliases.seed(
      store: 'REWE',
      printedLine: 'Bananen Lose MT',
      productId: 'bio-bananen',
      productName: 'Bio Bananen',
      own: false,
      users: 2,
    );
    h.aiReads(
      lines: [(id: 'l1', raw: 'Bananen Lose MT', name: 'Bananen lose')],
    );
    await h.pump(tester);
    await h.scan(tester);

    expect(h.isSelected(h.line(tester, 'l1')), isFalse);
    expect(
      find.descendant(
        of: find.byKey(suggestionKey('l1')),
        matching: find.text('Bio Bananen'),
      ),
      findsOneWidget,
    );
    expect(h.saveEnabled(tester), isFalse);
  });
}
