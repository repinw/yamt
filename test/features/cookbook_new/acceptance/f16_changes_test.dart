// F16: the rows of the table of "Für dieses Kochen ändern": what each change
// does to the stored cooking, and that the recipe and the Fassungen stay as
// they are. Neither the Original nor a Fassung is written, only the run.
//
// Red for the right reason: "Bearbeiten" is disabled while a cooking runs,
// so no page opens and no change reaches the run.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import 'f16_harness.dart';

void main() {
  // "Rinderhack" (line-0) is answered with a Vorrat item, "Spitzkohl" is open.
  CookRun cooking() => runOf(originalLines, settle: {0: takes('i-hack', 500)});

  final stock = [stockNamed('i-hack', 'Rinderhack')];

  // A recipe that ignores nothing: what it ignores from the start is no
  // change, so "ohne Kümmel" needs Kümmel to count at the start.
  final countsAll = pageOriginal().copyWith(
    ignoredRecipeIngredients: const <String>[],
  );

  Future<CookingEdit> editPage(
    WidgetTester tester, {
    bool ignoresNothing = false,
  }) async {
    final edit = await CookingEdit.open(
      tester,
      cooking(),
      stock: stock,
      recipe: ignoresNothing ? countsAll : null,
    );
    await edit.openEditPage();
    expect(edit.onEditPage, isTrue, reason: 'The page opens.');
    return edit;
  }

  testWidgets('F16: Rinderhack from 500 g to 400 g: the line counts with '
      '400 g and keeps its Vorrat item', (tester) async {
    final edit = await editPage(tester);

    await edit.setAmount('line-0', 400);
    await edit.apply();

    final run = (await edit.stored())!;
    final line = run.lineOf('line-0')!;
    expect(line.settlement, isA<LineAssigned>());
    expect(run.reservations, {'i-hack': 400});
    expect(edit.onEditPage, isFalse);
  });

  testWidgets('F16: the row then reads "400 g" with "Im Rezept 500 g"', (
    tester,
  ) async {
    final edit = await editPage(tester);
    await edit.setAmount('line-0', 400);
    await edit.apply();

    await edit.tapEdit();

    expect(textOf(find.byKey(amountKey('line-0'))), contains('400 g'));
    expect(txtHas('Im Rezept 500 g'), findsOneWidget);
  });

  testWidgets('F16: afterwards the page shows "Für dieses Kochen geändert: '
      'Rinderhack 400 statt 500 g"', (tester) async {
    final edit = await editPage(tester);
    await edit.setAmount('line-0', 400);
    await edit.apply();

    expect(
      txtHas('Für dieses Kochen geändert: Rinderhack 400 statt 500 g'),
      findsOneWidget,
    );
  });

  testWidgets('F16: "Entfernen" at Kümmel: the line is weggelassen, not '
      '"nicht gewogen", and it stays in the cooking', (tester) async {
    final edit = await editPage(tester, ignoresNothing: true);

    await edit.tapKey(removeKey('line-4'));
    await edit.apply();

    final run = (await edit.stored())!;
    expect(run.lineOf('line-4')!.settlement, isA<LineIgnored>());
    expect(run.isNotWeighed('line-4'), isFalse);
    expect(txtHas('Für dieses Kochen geändert: ohne Kümmel'), findsOneWidget);
  });

  testWidgets('F16: "Zutat hinzufügen", "50 g Sahne": a new open line, no '
      'Vorrat item chosen', (tester) async {
    final edit = await editPage(tester);

    await edit.addLine('50 g Sahne');
    await edit.apply();

    final run = (await edit.stored())!;
    final added = run.lines.where((line) => line.text == '50 g Sahne');
    expect(added, hasLength(1));
    expect(added.single.settlement, isA<LineOpen>());
    expect(added.single.origin, isNot(CookLineOrigin.recipe));
    expect(added.single.addedItemIds, isEmpty);
    expect(run.reservations, {'i-hack': 500});
    expect(txtHas('Für dieses Kochen geändert: + Sahne'), findsOneWidget);
  });

  testWidgets('E3/F16: comma and semicolon split an added line: three new '
      'open lines', (tester) async {
    final edit = await editPage(tester);

    await edit.addLine('1 Zwiebel, 2 Tomaten; 0,5 l Milch');
    await edit.apply();

    final run = (await edit.stored())!;
    final added = [
      for (final line in run.lines)
        if (line.origin != CookLineOrigin.recipe) line.text,
    ];
    expect(added, ['1 Zwiebel', '2 Tomaten', '0,5 l Milch']);
  });

  testWidgets('F16: the parts of the difference line, each against the '
      'Original', (tester) async {
    final edit = await editPage(tester, ignoresNothing: true);

    await edit.setAmount('line-0', 400);
    await edit.tapKey(removeKey('line-4'));
    await edit.apply();

    expect(txtHas('Rinderhack 400 statt 500 g'), findsOneWidget);
    expect(txtHas('ohne Kümmel'), findsOneWidget);
    expect(
      txtHas('Für dieses Kochen geändert: Rinderhack 400 statt 500 g'),
      findsOneWidget,
    );
  });

  testWidgets('F16: the Original and every Fassung stay as they were, no '
      'save sheet opens, the AI is not asked', (tester) async {
    final edit = await CookingEdit.open(
      tester,
      cooking(),
      stock: stock,
      versions: [haehnchen()],
    );
    await edit.openEditPage();
    final before = await edit.everythingButRuns();
    final recipeBefore = edit.app.templates.templates;
    final asked = edit.app.estimate.calls;

    await edit.setAmount('line-0', 400);
    await edit.tapKey(removeKey('line-4'));
    await edit.addLine('50 g Sahne');
    await edit.apply();

    expect(await edit.everythingButRuns(), before);
    expect(edit.app.templates.templates, recipeBefore);
    expect(edit.app.estimate.calls, asked);
    expect(find.text('Als Fassung speichern'), findsNothing);
    expect(find.text('Als neue Fassung'), findsNothing);
  });

  testWidgets('F16: the cooking keeps its Fassung and the base portions', (
    tester,
  ) async {
    final edit = await editPage(tester);
    await edit.setAmount('line-0', 400);
    await edit.apply();

    final run = (await edit.stored())!;
    expect(run.versionId, isNull);
    expect(run.basePortions, 4);
    expect(run.steps, originalSteps);
  });
}
