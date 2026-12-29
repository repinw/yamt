import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../helpers/kcal_bar_handles.dart';
import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P7: the rows on "Alles bereit": amount and name, a second line, an arrow,
// no state word.

CookRun _run() =>
    vorbereitenRun([
          pickedLine('hack', '500 g Rinderhack', 'hack', 400, own: 400),
          pickedLine('kohl', '800 g Spitzkohl', 'china', 800),
          pickedLine('kohl6', '800 g Spitzkohl', 'china', 600, own: 600),
          textLine('paprika', '2 TL Paprikapulver'),
          textLine('kuemmel', '1 TL Kümmel', settlement: const LineIgnored()),
        ])
        .withSwap('kohl', 'Chinakohl')
        .withSwap('kohl6', 'Chinakohl')
        .withNotWeighed('paprika');

Future<Vorbereiten> _open(WidgetTester tester) => Vorbereiten.open(
  tester,
  run: _run(),
  stock: [food('hack', 'Rinderhack', 1000), food('china', 'Chinakohl', 2000)],
);

bool _struck(WidgetTester tester, Finder row) => tester
    .widgetList<RichText>(
      find.descendant(of: row, matching: find.byType(RichText)),
    )
    .any((rich) {
      var found = rich.text.style?.decoration == TextDecoration.lineThrough;
      rich.text.visitChildren((span) {
        if (span is TextSpan &&
            span.style?.decoration == TextDecoration.lineThrough) {
          found = true;
        }
        return true;
      });
      return found;
    });

void main() {
  for (final (id, name, second) in [
    ('hack', '400 g Rinderhack', 'Im Rezept 500 g, geändert auf 400 g'),
    ('kohl', '800 g Chinakohl', 'statt Spitzkohl'),
    ('kohl6', '600 g Chinakohl', 'statt 800 g Spitzkohl'),
    ('paprika', '2 TL Paprikapulver', 'nicht gewogen'),
    ('kuemmel', '1 TL Kümmel', 'weggelassen'),
  ]) {
    testWidgets('P7: the row of $id reads "$name" with "$second" and an '
        'arrow', (tester) async {
      final v = await _open(tester);

      expect(v.title(id), name);
      expect(v.textsOf(v.row(id)), contains(second));
      expect(
        find.descendant(of: v.row(id), matching: find.byKey(rowArrowKey(id))),
        findsOneWidget,
      );
    });
  }

  testWidgets('P7: no row has a state word at the right and no "Austauschen" '
      'or "Doch nehmen" button', (tester) async {
    final v = await _open(tester);

    for (final line in _run().lines) {
      final texts = v.textsOf(v.row(line.id));
      expect(texts, isNot(contains('bereit')), reason: line.id);
      expect(texts, isNot(contains('offen')), reason: line.id);
      expect(texts, isNot(contains('Austauschen')), reason: line.id);
      expect(texts, isNot(contains('Doch nehmen')), reason: line.id);
    }
  });

  testWidgets('P7: a line left out is struck through and muted, the others '
      'are not', (tester) async {
    final v = await _open(tester);

    expect(_struck(tester, v.row('kuemmel')), isTrue);
    expect(_struck(tester, v.row('hack')), isFalse);
  });

  testWidgets('P49: every row is the shared row with the values of its food, '
      'and has the arrow; P47: a card with one ingredient has no bar', (
    tester,
  ) async {
    final v = await _open(tester);

    for (final line in _run().lines) {
      final text = ingredientRowText(tester, 'assign-${line.id}');
      final counts = {'hack', 'kohl', 'kohl6'}.contains(line.id);
      expect(text.contains(' kcal'), counts, reason: text);
    }
    expect(
      ingredientRowText(tester, 'assign-hack'),
      startsWith('Rinderhack | 400 g | '),
    );
    expect(kcalBarsIn(v.card), findsNothing);
  });
}
