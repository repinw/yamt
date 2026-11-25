import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('K6: an ignored line with a suggestion writes no alias and '
      'sends no feedback', (tester) async {
    final h = AcceptanceHarness()
      ..serverHits = [AcceptanceHarness.hit('Treffer Server')]
      ..aiReads(
        lines: [
          (id: 'l1', raw: 'Bananen Lose MT', name: 'Bananen lose'),
          (id: 'l2', raw: 'Haferflocken Zart', name: 'Haferflocken'),
        ],
      );
    await h.pump(tester);
    await h.scan(tester);

    await tester.tap(find.byKey(suggestionKey('l1')));
    await tester.pumpAndSettle();
    h.controller(tester).toggleIgnore('l2');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(saveButtonKey));
    await tester.pumpAndSettle();

    final learnedLines = h.aliases.appended.map((a) => a.normalizedReceiptName);
    expect(learnedLines, contains('bananen lose mt'));
    expect(learnedLines, isNot(contains('haferflocken zart')));
    expect(h.feedbackBodies.map((b) => b['raw']), ['Bananen Lose MT']);
  });
}
