// F9: on "Bearbeiten" each row can change its amount, be swapped, or be
// removed; none of it saves anything before "Weiter". "statt ..." compares
// with the line of the Original.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../kochmodus/pick_window_keys.dart';
import 'edit_harness.dart';

void main() {
  late EditApp edit;

  Future<void> open(WidgetTester tester) async {
    edit = await openEditor(tester);
  }

  testWidgets('F9: tap "500 g", enter 400 g: "400 g" Rinderhack, under it '
      '"statt 500 g"', (tester) async {
    await open(tester);

    await edit.setAmount(0, '400');

    expect(edit.rowText(0), contains('400 g'));
    expect(edit.rowText(0), contains('Rinderhack'));
    expect(edit.rowText(0), contains('statt 500 g'));
  });

  testWidgets('F9: 400 g, then 500 g again: "500 g" and nothing under it', (
    tester,
  ) async {
    await open(tester);

    await edit.setAmount(0, '400');
    await edit.setAmount(0, '500');

    expect(edit.rowText(0), contains('500 g'));
    expect(edit.rowText(0), isNot(contains('statt')));
  });

  testWidgets('F9: an amount of 0 or an empty field keeps "500 g"', (
    tester,
  ) async {
    await open(tester);

    await edit.setAmount(0, '0');
    expect(edit.rowText(0), contains('500 g'));
    expect(edit.rowText(0), isNot(contains('statt')));
    await edit.setAmount(0, '');
    expect(edit.rowText(0), contains('500 g'));
  });

  testWidgets('F9: the amount button opens a number field that holds the '
      'amount, with the keyboard open', (tester) async {
    await open(tester);

    await tester.tap(find.byKey(key('ingredient_amount_edit-0')));
    await edit.pump();

    expect(find.byKey(key('ingredient_amount_edit-field')), findsOneWidget);
    expect(edit.fieldText('ingredient_amount_edit-field'), '500');
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('F9: "Austauschen" at Spitzkohl, "Chinakohl": "800 g" Chinakohl, '
      'under it "statt Spitzkohl"', (tester) async {
    await open(tester);

    await edit.swap(1, 'Chinakohl');

    expect(edit.rowText(1), contains('800 g'));
    expect(edit.rowText(1), contains('Chinakohl'));
    expect(edit.rowText(1), contains('statt Spitzkohl'));
    expect(edit.rowCount, 5);
  });

  testWidgets('F9: "Austauschen" at Rinderhack, "400 g Hähnchenhack": "400 g" '
      'Hähnchenhack, under it "statt 500 g Rinderhack"', (tester) async {
    await open(tester);

    await edit.swap(0, '400 g Hähnchenhack');

    expect(edit.rowText(0), contains('400 g'));
    expect(edit.rowText(0), contains('Hähnchenhack'));
    expect(edit.rowText(0), contains('statt 500 g Rinderhack'));
  });

  testWidgets('F9: "Austauschen" with an empty field changes nothing', (
    tester,
  ) async {
    await open(tester);
    final before = edit.rowText(0);

    await edit.swap(0, '');

    expect(edit.rowText(0), before);
  });

  testWidgets('F9: "Chinakohl, Wirsing" stays one row, "800 g", under it '
      '"statt Spitzkohl"', (tester) async {
    await open(tester);

    await edit.swap(1, 'Chinakohl, Wirsing');

    expect(edit.rowCount, 5);
    expect(edit.rowText(1), contains('800 g'));
    expect(edit.rowText(1), contains('Chinakohl, Wirsing'));
    expect(edit.rowText(1), contains('statt Spitzkohl'));
  });

  testWidgets('F9: the swap sheet is a field for the new ingredient, not the '
      'Vorrat pick page, and offers no ready suggestions', (tester) async {
    await open(tester);

    await edit.tapLabel('Austauschen', within: edit.row(0));

    expect(find.byKey(key('recipe-editor-swap-field')), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.byKey(pickWindowKey), findsNothing);
    expect(find.textContaining('Hähnchenhack'), findsNothing);
    expect(find.textContaining('Sojahack'), findsNothing);
  });

  testWidgets('F9: "Entfernen" at Kümmel: the row leaves at once, without a '
      'question', (tester) async {
    await open(tester);

    await edit.remove(4);

    expect(edit.rowCount, 4);
    for (var i = 0; i < 4; i++) {
      expect(edit.rowText(i), isNot(contains('Kümmel')));
    }
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('F9: "Zutat hinzufügen", "50 g Sahne": a new row at the end; '
      '"Entfernen" at it removes it', (tester) async {
    await open(tester);

    await edit.addLine('50 g Sahne');

    expect(edit.rowCount, 6);
    expect(edit.rowText(5), contains('50 g'));
    expect(edit.rowText(5), contains('Sahne'));
    await edit.remove(5);
    expect(edit.rowCount, 5);
    expect(find.textContaining('Sahne'), findsNothing);
  });

  testWidgets('F9: nothing is saved, written, or taken from the Vorrat '
      'before "Weiter"', (tester) async {
    await open(tester);
    final before = edit.original;
    final writes = edit.app.templates.writeCount;

    await edit.setAmount(0, '400');
    await edit.swap(1, 'Chinakohl');
    await edit.remove(4);
    await edit.addLine('50 g Sahne');

    expect(await edit.stored(), isEmpty);
    expect(edit.app.templates.writeCount, writes);
    expect(edit.original, before);
    expect(edit.app.cookRuns.runs, isEmpty);
    expect(edit.app.estimates.calls, 0);
    expect(edit.app.assignments.calls, 0);
  });
}
