import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_harness.dart';

// P11: "Anderes nehmen" on a line swapped already shows the newest food's name
// with "statt <the recipe's name>", never the name of the earlier swap.

void main() {
  testWidgets('P11: "Austauschen" to Chinakohl, then "Anderes nehmen" to '
      'Wirsing: the row says "Wirsing", "statt Spitzkohl", not Chinakohl', (
    tester,
  ) async {
    final w = await PickWindow.open(
      tester,
      run: runOf([textLine('l', '800 g Spitzkohl'), textLine('m', 'Milch')]),
      stock: [
        macroFood('china', 'Chinakohl', 850),
        macroFood('wirsing', 'Wirsing', 900),
      ],
    );
    await w.tapCard('Austauschen');
    await w.tap(w.pickRow('china'));
    expect(w.flat(w.row('l')), contains('800 g Chinakohl'));

    // Back on the covered line: it offers another food.
    await w.tap(find.byKey(KochmodusEnteredCard.changeKey));
    await w.tapCard('Anderes nehmen');
    await w.tap(w.pickRow('wirsing'));
    // "Wie viel nimmst du?" asks, its head already names the newest food.
    expect(w.screen, contains('800 g Wirsing'));
    await w.tap(
      find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe)),
    );

    expect(w.flat(w.row('l')), contains('800 g Wirsing'));
    expect(w.textsOf(w.row('l')), contains('statt Spitzkohl'));
    expect(w.flat(w.row('l')), isNot(contains('Chinakohl')));
    final stored = await w.stored();
    expect(stored.swapOf('l'), 'Wirsing');
    expect(stored.reservations, {'wirsing': 800});
    expect((await w.line('l')).text, '800 g Spitzkohl');
  });
}
