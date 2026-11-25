import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  const printed = 'Bananen Lose MT';

  AcceptanceHarness own({String store = 'REWE'}) {
    final h = AcceptanceHarness();
    h.aliases.seed(
      store: 'REWE',
      printedLine: printed,
      productId: 'bananen',
      productName: 'Bananen',
      own: true,
    );
    h.serverHits = [AcceptanceHarness.hit('Bananen lose')];
    return h;
  }

  testWidgets('K2: own exact alias pre-fills the same line, case and space '
      'do not count', (tester) async {
    final h = own()
      ..aiReads(
        lines: [
          (id: 'l1', raw: 'BANANEN  LOSE MT', name: 'Bananen lose'),
          (id: 'l2', raw: 'Haferflocken Zart', name: 'Haferflocken'),
        ],
      );
    await h.pump(tester);
    await h.scan(tester);

    final prefilled = h.line(tester, 'l1');
    expect(h.isSelected(prefilled), isTrue);
    expect(prefilled.matchedProduct!.name, 'Bananen');
  });

  testWidgets('K2: a line without own alias has no selected product, however '
      'good the best candidate is', (tester) async {
    final h = own()
      ..aiReads(
        lines: [
          (id: 'l1', raw: 'BANANEN  LOSE MT', name: 'Bananen lose'),
          (id: 'l2', raw: 'Haferflocken Zart', name: 'Haferflocken'),
        ],
      );
    await h.pump(tester);
    await h.scan(tester);

    expect(h.isSelected(h.line(tester, 'l2')), isFalse);
    expect(h.saveEnabled(tester), isFalse);
  });

  testWidgets('K2: the same printed line from another store is not '
      'pre-filled', (tester) async {
    final h = own()
      ..aiReads(
        store: 'Lidl',
        lines: [(id: 'l1', raw: printed, name: 'Bananen lose')],
      );
    await h.pump(tester);
    await h.scan(tester);

    expect(h.isSelected(h.line(tester, 'l1')), isFalse);
  });
}
