// F16, "Portions in this cooking": setting "Portionen" scales the lines of
// the cooking and keeps what the cook answered. Through the page and the
// stored run.
//
// Red for the right reason: "Bearbeiten" is disabled while a cooking runs,
// so no page opens, the portions stay at 4.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../helpers/recipe_ingredient_harness.dart';
import 'f16_harness.dart';

/// The amount in the ingredient row of [food].
String? _amountOf(WidgetTester tester, String food) {
  for (var i = 0; ; i++) {
    if (recipeRowFood(tester, i) == food) return recipeRowAmount(tester, i);
  }
}

void main() {
  // Lines: 0 Reis, 1 Rinderhack (400 g here, with its item), 2 Spitzkohl
  // swapped to Chinakohl (with its item), 3 Möhren (weighed 210 g), 4
  // Paprikapulver (Nicht wiegen), 5 Kümmel (weggelassen), and added Sahne.
  final recipe = originalRecipe().copyWith(
    recipeIngredients: portionLines,
    ignoredRecipeIngredients: const <String>[],
    recipeEstimate: null,
    recipeAiAssignment: null,
  );

  CookRun cooking({CookRunStep step = CookRunStep.assign}) {
    final base = runOf(
      portionLines,
      settle: {
        1: takes('i-hack', 400),
        2: takes('i-china', 800),
        5: const LineIgnored(),
      },
      swaps: {2: 'Chinakohl'},
      extra: [addedLine('added-1', '50 g Sahne')],
    );
    return withOwnAmount(
      base,
      1,
      400,
    ).weigh('line-3', 210).withNotWeighed('line-4').copyWith(step: step);
  }

  Future<CookingEdit> editPage(
    WidgetTester tester, {
    CookRunStep step = CookRunStep.assign,
  }) async {
    final edit = await CookingEdit.open(
      tester,
      cooking(step: step),
      recipe: recipe,
      stock: portionStock(),
    );
    await edit.openEditPage();
    expect(edit.onEditPage, isTrue, reason: 'The page opens.');
    return edit;
  }

  Future<void> changePortions(CookingEdit edit, {required bool up}) async {
    if (up) {
      await edit.portionsUp(2);
    } else {
      await edit.portionsDown(2);
    }
    await edit.apply();
  }

  testWidgets('F16: 4 to 6: the lines scale, what the cook answered stays', (
    tester,
  ) async {
    final edit = await editPage(tester);
    expect(edit.shownPortions, '4');

    await changePortions(edit, up: true);

    final run = (await edit.stored())!;
    expect(run.portions, 6);
    expect(run.basePortions, 4);
    // Rinderhack: 600 g, its item stays and holds 600 g instead of 400 g.
    expect(run.lineOf('line-1')!.settlement, isA<LineAssigned>());
    expect(run.reservations['i-hack'], 600);
    // Möhren keep their weight, Kümmel stays weggelassen, Paprikapulver
    // stays "nicht gewogen" (kochmodus P43; was "zählt nicht mit").
    expect(run.lineOf('line-3')!.weighed, 210);
    expect(run.lineOf('line-5')!.settlement, isA<LineIgnored>());
    expect(run.isNotWeighed('line-5'), isFalse);
    expect(run.isNotWeighed('line-4'), isTrue);
    expect(run.swapOf('line-2'), 'Chinakohl');
  });

  testWidgets('F16: 4 to 6: Chinakohl needs 1,2 kg, more than is free: the '
      'line is open again, the swap stays, no other food is picked', (
    tester,
  ) async {
    final edit = await editPage(tester);

    await changePortions(edit, up: true);

    final run = (await edit.stored())!;
    final line = run.lineOf('line-2')!;
    expect(line.settlement, isA<LineOpen>());
    expect(run.swapOf('line-2'), 'Chinakohl');
    expect(run.reservations.containsKey('i-china'), isFalse);
    expect(run.reservations.keys, ['i-hack']);
  });

  testWidgets('F16: 4 to 6: the page shows the new amounts and "Portionen" '
      'at 6', (tester) async {
    final edit = await editPage(tester);

    await changePortions(edit, up: true);

    expect(_amountOf(tester, 'Reis'), '360 g');
    expect(_amountOf(tester, 'Rinderhack'), '600 g');
    expect(_amountOf(tester, 'Sahne'), '75 g');
    // Paprikapulver stays "Nicht wiegen": its state word is "nicht gewogen".
    expect(txt('nicht gewogen'), findsOneWidget);
    expect(txtHas('zählt nicht mit'), findsNothing);
  });

  testWidgets('F16: 4 to 6: the difference line has all its parts', (
    tester,
  ) async {
    final edit = await editPage(tester);

    await changePortions(edit, up: true);

    final line = txtHas('Für dieses Kochen geändert: ');
    expect(line, findsOneWidget);
    final read = plain(
      (line.evaluate().single.widget as RichText).text.toPlainText(),
    );
    for (final part in [
      'Für 6',
      'Rinderhack 600 statt 750 g',
      'Chinakohl statt Spitzkohl',
      '+ Sahne',
      'ohne Kümmel',
    ]) {
      expect(read, contains(part), reason: part);
    }
  });

  testWidgets('F16: 6 back to 4: every amount as before, Rinderhack 400 g, '
      'the held amount goes back, Chinakohl stays open', (tester) async {
    final edit = await editPage(tester);
    await changePortions(edit, up: true);
    await edit.tapEdit();

    await changePortions(edit, up: false);

    final run = (await edit.stored())!;
    expect(run.portions, 4);
    expect(run.reservations['i-hack'], 400);
    expect(run.lineOf('line-2')!.settlement, isA<LineOpen>());
    expect(run.swapOf('line-2'), 'Chinakohl');
    expect(run.lineOf('line-3')!.weighed, 210);
    expect(_amountOf(tester, 'Reis'), '240 g');
    expect(_amountOf(tester, 'Sahne'), '50 g');
  });

  for (final step in [
    CookRunStep.assign,
    CookRunStep.paused,
    CookRunStep.cook,
  ]) {
    testWidgets('F16: 4 to 6 while the cooking is on ${step.name}: the same, '
        'and the step stays', (tester) async {
      final edit = await editPage(tester, step: step);

      await changePortions(edit, up: true);

      final run = (await edit.stored())!;
      expect(run.step, step);
      expect(run.portions, 6);
      expect(run.reservations['i-hack'], 600);
    });
  }

  testWidgets('F16: closing the page leaves the portions as they were', (
    tester,
  ) async {
    final edit = await editPage(tester);
    await edit.portionsUp(2);
    expect(edit.shownPortions, '6');

    await edit.app.tapLabel(tester, 'Schließen');

    expect((await edit.stored())!.portions, 4);
  });
}
