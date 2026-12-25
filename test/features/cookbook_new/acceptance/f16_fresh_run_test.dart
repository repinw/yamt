// F16: the change goes onto the freshest stored run (another device may have
// changed it, or ended the cooking, while the page was open); a cooking of a
// Fassung is changed against its Fassung; the nutrition of an open line with
// an own amount counts that amount.
//
// Red for the right reason: "Bearbeiten" is disabled while a cooking runs,
// so no page opens and no change reaches the run.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import 'f16_harness.dart';

void main() {
  CookRun cooking() => runOf(originalLines, settle: {0: takes('i-hack', 500)});

  final stock = [
    stockNamed('i-hack', 'Rinderhack'),
    stockNamed('i-kohl', 'Spitzkohl'),
  ];

  Future<CookingEdit> editPage(WidgetTester tester) async {
    final edit = await CookingEdit.open(tester, cooking(), stock: stock);
    await edit.openEditPage();
    expect(edit.onEditPage, isTrue, reason: 'The page opens.');
    return edit;
  }

  testWidgets('F16: another device answered Spitzkohl while the page was '
      'open: my change keeps that answer', (tester) async {
    final edit = await editPage(tester);
    await edit.setAmount('line-0', 400);

    await edit.otherDevice(
      (run) => run.withTakes('line-1', [
        const ItemTake(itemId: 'i-kohl', amount: 800),
      ]),
    );
    await edit.apply();

    final run = (await edit.stored())!;
    expect(run.lineOf('line-1')!.settlement, isA<LineAssigned>());
    expect(run.reservations, {'i-hack': 400, 'i-kohl': 800});
  });

  testWidgets('F16: another device ended the cooking while the page was '
      'open: nothing is written, the cooking does not come back', (
    tester,
  ) async {
    final edit = await editPage(tester);
    await edit.setAmount('line-0', 400);

    await edit.otherDeviceEnds();
    await edit.apply();

    expect(await edit.stored(), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F16: another device changed the portions while the page was '
      'open: only my own changes are applied on top', (tester) async {
    final edit = await editPage(tester);
    await edit.tapKey(removeKey('line-4'));

    await edit.otherDevice((run) => run.copyWith(step: CookRunStep.cook));
    await edit.apply();

    final run = (await edit.stored())!;
    expect(run.step, CookRunStep.cook);
    expect(run.lineOf('line-4')!.settlement, isA<LineIgnored>());
  });

  testWidgets('F16: a cooking of "Mit Hähnchenhack": the difference line '
      'goes against that Fassung, and the cooking keeps it', (tester) async {
    final run = runOf(haehnchenLines, versionId: 'v-haehnchen');
    final edit = await CookingEdit.open(tester, run, versions: [haehnchen()]);
    await edit.openEditPage();
    expect(edit.onEditPage, isTrue, reason: 'The page opens.');

    await edit.setAmount('line-0', 400);
    await edit.apply();

    expect(
      txtHas('Für dieses Kochen geändert: Hähnchenhack 400 statt 500 g'),
      findsOneWidget,
    );
    final stored = (await edit.stored())!;
    expect(stored.versionId, 'v-haehnchen');
  });

  testWidgets('F19/F16: the Fassung was deleted meanwhile: the page still '
      'shows the cooking lines and a change reaches the cooking', (
    tester,
  ) async {
    final run = runOf(haehnchenLines, versionId: 'v-haehnchen');
    final edit = await CookingEdit.open(tester, run, versions: [haehnchen()]);
    await edit.showRecipe();
    await edit.tester.runAsync(
      () => edit.versionsRepository.delete(['v-haehnchen']),
    );
    await edit.app.settle(tester);

    await edit.tapEdit();
    expect(edit.onEditPage, isTrue, reason: 'The page opens.');
    expect(txtHas('Hähnchenhack'), findsWidgets);
    await edit.setAmount('line-0', 400);
    await edit.apply();

    final stored = (await edit.stored())!;
    expect(stored.versionId, 'v-haehnchen');
    expect(stored.lineOf('line-0')!.amount, isNotNull);
  });

  testWidgets('F16/R3: an open line with an own amount counts that amount: '
      '250 g of 500 g Rinderhack, one portion shows 300 kcal', (tester) async {
    // 1600 kcal in all, 800 of them in the Rinderhack: half of it leaves 1200
    // for 4 portions.
    final edit = await CookingEdit.open(tester, runOf(originalLines));
    await edit.openEditPage();
    expect(edit.onEditPage, isTrue, reason: 'The page opens.');

    await edit.setAmount('line-0', 250);
    await edit.apply();

    expect(textOf(find.byKey(key('recipe-values'))), startsWith('≈ 300 kcal'));
  });
}
