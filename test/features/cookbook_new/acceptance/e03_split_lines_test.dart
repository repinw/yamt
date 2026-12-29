// E3: comma and semicolon split a typed line on the edit page too, as the
// table of T7 says. The new lines stand at the end of the list as rows; they
// belong to no line of the Original.
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart' show splitRows;
import 'edit_harness.dart';

void main() {
  for (final (typed, lines) in splitRows) {
    testWidgets('E3: "$typed" becomes ${lines.length} row(s) at the end', (
      tester,
    ) async {
      final edit = await openEditor(tester);

      await edit.addLine(typed);

      expect(edit.rowCount, 5 + lines.length);
      for (final (offset, line) in lines.indexed) {
        final row = edit.row(5 + offset);
        expect(row, findsOneWidget, reason: 'Row for "$line".');
        expect(plain(edit.rowText(5 + offset)), contains(line.split(' ').last));
        expect(
          find.descendant(
            of: row,
            matching: find.byKey(key('ingredient_amount_edit-${5 + offset}')),
          ),
          findsOneWidget,
        );
        expect(
          txtHas('Entfernen', within: row).evaluate().isNotEmpty ||
              find
                  .descendant(of: row, matching: find.byTooltip('Entfernen'))
                  .evaluate()
                  .isNotEmpty,
          isTrue,
        );
      }
      expect(
        txtHas('statt', within: edit.row(5)),
        findsNothing,
        reason: 'A new line replaces nothing.',
      );
    });
  }

  testWidgets('E3: "1 Zwiebel, 2 Tomaten; 0,5 l Milch" gives the note '
      '"Aus deiner Zeile haben wir 3 Zutaten gemacht." and "Als eine Zeile" '
      'takes the split back', (tester) async {
    final edit = await openEditor(tester);

    await edit.addLine('1 Zwiebel, 2 Tomaten; 0,5 l Milch');

    expect(edit.rowCount, 8);
    expect(
      txt('Aus deiner Zeile haben wir 3 Zutaten gemacht.'),
      findsOneWidget,
    );
    expect(plain(edit.rowText(5)), contains('Zwiebel'));
    expect(plain(edit.rowText(6)), contains('Tomaten'));
    expect(plain(edit.rowText(7)), contains('Milch'));

    await edit.tapLabel('Als eine Zeile');

    expect(edit.rowCount, 6);
    expect(plain(edit.rowText(5)), contains('Tomaten'));
    expect(txtHas('Aus deiner Zeile'), findsNothing);
  });

  testWidgets('E3: the split lines are new lines: the saved Fassung links '
      'none of them to a line of the Original', (tester) async {
    final edit = await openEditor(tester);
    await edit.addLine('1 Zwiebel, 2 Tomaten');

    await edit.next();
    await edit.tapLabel('Als neue Fassung');

    final saved = (await edit.stored()).single;
    expect(saved.ingredients, hasLength(7));
    expect(saved.ingredients.sublist(5), ['1 Zwiebel', '2 Tomaten']);
    expect(saved.originals.sublist(5), [null, null]);
    expect(saved.originals.sublist(0, 5), originalLines);
  });

  testWidgets('E3: a swap does not split: "Chinakohl, Wirsing" is one line, '
      'linked to the Spitzkohl of the Original', (tester) async {
    final edit = await openEditor(tester);

    await edit.swap(1, 'Chinakohl, Wirsing');

    expect(edit.rowCount, 5);
    expect(edit.rowText(1), contains('Chinakohl, Wirsing'));
    await edit.next();
    await edit.tapLabel('Als neue Fassung');
    final saved = (await edit.stored()).single;
    expect(saved.ingredients[1], '800 g Chinakohl, Wirsing');
    expect(saved.originals[1], lineKohl);
  });
}
