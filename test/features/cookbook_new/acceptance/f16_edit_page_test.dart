// F16: "Bearbeiten" on the recipe page while a cooking runs opens the page
// "Für dieses Kochen ändern", and nothing changes before "Für dieses Kochen
// übernehmen".
//
// Red for the right reason: today "Bearbeiten" is disabled while a cooking
// runs, so the page and its texts are missing.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import 'f16_harness.dart';

void main() {
  // "Rinderhack" is answered with a Vorrat item, "Spitzkohl" is open.
  CookRun cooking() => runOf(originalLines, settle: {0: takes('i-hack', 500)});

  final stock = [stockNamed('i-hack', 'Rinderhack')];

  Future<CookingEdit> editPage(WidgetTester tester) async {
    final edit = await CookingEdit.open(tester, cooking(), stock: stock);
    await edit.openEditPage();
    return edit;
  }

  testWidgets('F16: "Bearbeiten" opens "Für dieses Kochen ändern" with the '
      'box, the portions, the rows, the row to add, and the button', (
    tester,
  ) async {
    final edit = await editPage(tester);

    expect(edit.onEditPage, isTrue);
    expect(txtHas(editBox), findsOneWidget);
    expect(txtHas('Portionen'), findsWidgets);
    expect(edit.shownPortions, '4');
    for (final food in ['Rinderhack', 'Spitzkohl', 'Möhren', 'Kümmel']) {
      expect(txtHas(food), findsWidgets, reason: 'A row of $food.');
    }
    expect(find.text('Zutat hinzufügen'), findsWidgets);
    expect(find.text(applyLabel), findsOneWidget);
  });

  testWidgets('F16: no name field, no photo, no steps on the page', (
    tester,
  ) async {
    final edit = await editPage(tester);

    expect(edit.onEditPage, isTrue);
    expect(find.text('Wie heißt dein Gericht?'), findsNothing);
    expect(find.text('Hack-Spitzkohl-Pfanne mit Reis'), findsNothing);
    expect(labelled('Foto'), findsNothing);
    expect(find.text('Wie machst du es?'), findsNothing);
    expect(find.text('Schritt hinzufügen'), findsNothing);
    expect(find.text('Weiter'), findsNothing);
    expect(find.text('Rezept speichern'), findsNothing);
  });

  testWidgets('F16: nothing changes in the cooking before "übernehmen": '
      'portions and an amount set, the page left open', (tester) async {
    final edit = await editPage(tester);
    final before = await edit.stored();

    await edit.portionsUp(2);
    await edit.setAmount('line-0', 400);

    expect(await edit.stored(), before);
    expect(edit.onEditPage, isTrue);
  });

  testWidgets('F16: nothing changed, then "übernehmen": nothing is written '
      'and the page closes', (tester) async {
    final edit = await editPage(tester);
    final before = await edit.stored();
    final dump = edit.app.kitchen.firestore.dump();

    await edit.apply();

    expect(edit.onEditPage, isFalse);
    expect(await edit.stored(), before);
    expect(edit.app.kitchen.firestore.dump(), dump);
    expect(txtHas('Für dieses Kochen geändert'), findsNothing);
  });

  testWidgets('F16: "Schließen" without changes closes at once, the cooking '
      'stays as it was', (tester) async {
    final edit = await editPage(tester);
    final before = await edit.stored();

    await edit.app.tapLabel(tester, 'Schließen');

    expect(edit.onEditPage, isFalse);
    expect(find.byType(Dialog), findsNothing);
    expect(await edit.stored(), before);
  });

  testWidgets('F16: "Schließen" with changes asks first and changes nothing '
      'in the cooking', (tester) async {
    final edit = await editPage(tester);
    final before = await edit.stored();
    await edit.setAmount('line-0', 400);

    await edit.app.tapLabel(tester, 'Schließen');

    expect(find.byType(Dialog), findsOneWidget);
    expect(await edit.stored(), before);
  });

  testWidgets('F21/F16: at text scale 2.0 on 320 px the button label is '
      'whole and nothing overflows', (tester) async {
    final edit = await CookingEdit.open(tester, cooking(), stock: stock);
    edit.narrowLarge();
    await edit.openEditPage();

    edit.expectWhole(find.text(applyLabel));
  });
}
