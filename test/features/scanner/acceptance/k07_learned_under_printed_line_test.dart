import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  const printed = 'Bananen Lose MT';

  Future<AcceptanceHarness> start(WidgetTester tester) async {
    final h = AcceptanceHarness()
      ..serverHits = [AcceptanceHarness.hit('Bananen lose')]
      ..aiReads(lines: [(id: 'l1', raw: printed, name: 'Bananen lose')]);
    await h.pump(tester);
    await h.scan(tester);
    return h;
  }

  void expectLearnedUnderPrintedLine(AcceptanceHarness h) {
    expect(h.aliases.appended, hasLength(1));
    expect(h.aliases.appended.single.receiptName, printed);
    expect(h.aliases.appended.single.normalizedReceiptName, 'bananen lose mt');
    expect(h.feedbackBodies, hasLength(1));
    expect(h.feedbackBodies.single['raw'], printed);
  }

  testWidgets('K7: an accepted suggestion is learned under the printed line', (
    tester,
  ) async {
    final h = await start(tester);
    await tester.tap(find.byKey(suggestionKey('l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(saveButtonKey));
    await tester.pumpAndSettle();

    expectLearnedUnderPrintedLine(h);
  });

  testWidgets('K7: a picked product is learned under the printed line', (
    tester,
  ) async {
    final h = await start(tester);
    h
        .controller(tester)
        .selectCandidate('l1', h.line(tester, 'l1').candidates.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(saveButtonKey));
    await tester.pumpAndSettle();

    expectLearnedUnderPrintedLine(h);
  });

  testWidgets('K7: the next receipt with the printed line is pre-filled', (
    tester,
  ) async {
    final h = await start(tester);
    await tester.tap(find.byKey(suggestionKey('l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(saveButtonKey));
    await tester.pumpAndSettle();

    h.aiReads(
      id: 'receipt-2',
      lines: [(id: 'n1', raw: 'bananen  lose mt', name: 'Bananen lose')],
    );
    await tester.pumpAndSettle();
    await h.scan(tester);

    final next = h.line(tester, 'n1');
    expect(h.isSelected(next), isTrue);
    expect(next.matchedProduct!.name, 'Bananen lose');
  });
}
