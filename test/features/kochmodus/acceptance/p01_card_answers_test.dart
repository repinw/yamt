import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import 'p13_pick_harness.dart' show PickWindow, oneLine;
import 'vorbereiten_harness.dart';

// P1 and P2: the card of one open line, its main answer and the four answers
// below it, and what each answer does to the line.
const _line = '800 g Spitzkohl';

void main() {
  testWidgets('P1: the card shows the line, "Hast du das da?", "Hab ich" '
      'across the card and four answers below in two columns', (tester) async {
    final v = await Vorbereiten.open(tester, ingredients: const [_line]);

    final texts = v.flat(v.card);
    expect(texts, contains(vorbereitenQuestion));
    expect(texts, contains('800 g'));
    expect(texts, contains('Spitzkohl'));

    Finder label(String text) =>
        find.descendant(of: v.card, matching: find.text(text));
    for (final answer in [
      'Hab ich',
      'Austauschen',
      'Kaufen',
      'Nicht wiegen',
      'Weglassen',
    ]) {
      expect(label(answer), findsOneWidget, reason: answer);
    }
    Finder button(String text) => find.ancestor(
      of: label(text),
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    );
    final cardBox = tester.getRect(v.card);
    // "Hab ich" stands across the card.
    expect(
      tester.getSize(button('Hab ich')).width,
      greaterThan(cardBox.width * 0.8),
    );
    // Below it, two columns and two rows: Austauschen, Kaufen / Nicht wiegen,
    // Weglassen.
    final have = tester.getRect(button('Hab ich'));
    final exchange = tester.getRect(button('Austauschen'));
    final shop = tester.getRect(button('Kaufen'));
    final notWeigh = tester.getRect(button('Nicht wiegen'));
    final skip = tester.getRect(button('Weglassen'));
    for (final other in [exchange, shop, notWeigh, skip]) {
      expect(other.top, greaterThanOrEqualTo(have.bottom));
    }
    expect(exchange.left, notWeigh.left);
    expect(shop.left, skip.left);
    expect(exchange.left, lessThan(shop.left));
    expect(exchange.top, shop.top);
    expect(notWeigh.top, skip.top);
    expect(exchange.top, lessThan(notWeigh.top));
  });

  testWidgets('P1: no explanation line under the answers', (tester) async {
    final v = await Vorbereiten.open(tester, ingredients: const [_line]);

    final texts = v.flat(v.card);
    expect(texts, isNot(contains('Etwas anderes nehmen')));
    expect(texts, isNot(contains('Kommt rein, wir schätzen die Menge')));
    expect(texts, isNot(contains('Kommt nicht rein')));
  });

  testWidgets('P2: "Weglassen" leaves the line out, holds nothing', (
    tester,
  ) async {
    final v = await Vorbereiten.open(tester, ingredients: const [_line]);

    await v.tapOnCard('Weglassen');

    final run = (await v.stored()).lines.single;
    expect(run.settlement, const LineIgnored());
    expect((await v.stored()).isNotWeighed(run.id), isFalse);
    expect((await v.stored()).reservations, isEmpty);
    expect(v.flat(v.row(run.id)), contains('weggelassen'));
  });

  testWidgets(
    'P2: "Nicht wiegen" keeps the line in the recipe, "nicht gewogen", '
    'holds nothing',
    (tester) async {
      final v = await Vorbereiten.open(tester, ingredients: const [_line]);

      await v.tapOnCard('Nicht wiegen');

      final stored = await v.stored();
      final line = stored.lines.single;
      expect(line.text, _line);
      // The estimate has come: the line is the estimated food, used up by
      // this cooking (P43), and stays in the list of not weighed lines.
      expect(line.settlement, isA<LineAssigned>());
      expect(stored.isNotWeighed(line.id), isTrue);
      // Nothing of my Vorrat: only the food the estimate made.
      expect(stored.reservations.keys, everyElement(isIn(line.addedItemIds)));
      expect(v.flat(v.row(line.id)), contains('nicht gewogen'));
    },
  );

  testWidgets('P2: "Kaufen" puts the line on the shopping list, holds '
      'nothing', (tester) async {
    final v = await Vorbereiten.open(tester, ingredients: const [_line]);

    await v.tapOnCard('Kaufen');

    final stored = await v.stored();
    expect(stored.lines.single.settlement, isA<LineShopping>());
    expect(stored.reservations, isEmpty);
  });

  testWidgets('P2: after an answer the card asks for the next open line', (
    tester,
  ) async {
    final v = await Vorbereiten.open(
      tester,
      ingredients: const [_line, '200 g Karotten'],
    );

    await v.tapOnCard('Nicht wiegen');

    final texts = v.flat(v.card);
    expect(texts, contains('Karotten'));
    expect(texts, isNot(contains('Spitzkohl')));
  });

  for (final answer in ['Hab ich', 'Austauschen']) {
    testWidgets('P2: "$answer" opens the pick window and never picks a '
        'Vorrat item itself; closing it leaves the line open', (tester) async {
      // The window needs the fakes of the search, which `PickWindow` installs.
      final w = await PickWindow.open(
        tester,
        run: oneLine(_line),
        stock: [
          food('kohl', 'Spitzkohl', 900),
          food('china', 'Chinakohl', 850),
        ],
      );

      await w.tapCard(answer);

      expect(w.sheet, findsOneWidget);
      w.harness.router.pop();
      await w.harness.idle(tester);
      expect(w.sheet, findsNothing);
      expect(w.flat(w.card), contains(vorbereitenQuestion));
      final run = await w.stored();
      expect(run.lineOf('l')!.settlement, const LineOpen());
      expect(run.reservations, isEmpty);
    });
  }
}
