import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';
import 'k80_outside_change_steps.dart';

// Source: K80 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041), the rows about a Vorrat item.

void main() {
  testWidgets('K80: the page is open, Anna ate 100 g: the trash and '
      '"Alles/Rest" fill 400 g and ask "Skyr aussortieren?"', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await openItemPage(tester);
    await annaSetsItems(tester, world, [skyr(400)]);

    await tapAndBrief(tester, itemPage);
    await tapAmountFill(tester);

    expect(amountFieldText(tester), '400', reason: 'what is left');
    await tapAmountConfirm(tester);
    expectItemQuestion(tester, 'Skyr');
  });

  testWidgets('K80: the page is open, Anna ate 100 g: 450 g is not '
      'accepted, the dialog stays, nothing changes', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await openItemPage(tester);
    await annaSetsItems(tester, world, [skyr(400)]);
    await tapAndBrief(tester, itemPage);

    await typeAmount(tester, '450');
    await tapAmountConfirm(tester);

    expect(amountDialog, findsOneWidget, reason: 'the dialog stays open');
    expectInAmountDialog('Nur noch ${withUnit('400', 'g')} da.');
    expect(questionIsOpen(), isFalse);
    expect(world.itemsNamed('Skyr').single.currentAmount, 400);
    expectNoItemMessages();
  });

  for (final entered in ['450', '500', '400']) {
    testWidgets('K80: the dialog is open, Anna ate 100 g: $entered g asks '
        '"Skyr aussortieren?", the deed removes "Skyr"', (tester) async {
      final world = await pumpDiscardFree(tester, items: [skyr(500)]);
      await tapTrash(tester);
      await annaSetsItems(tester, world, [skyr(400)]);

      await typeAmount(tester, entered);
      await tapAmountConfirm(tester);

      expectItemQuestion(tester, 'Skyr');
      expect(
        world.itemsNamed('Skyr').single.currentAmount,
        400,
        reason: 'not gone before the deed button',
      );

      await tapQuestionDeed(tester);

      expect(world.itemsNamed('Skyr'), isEmpty, reason: '"Skyr" is gone');
      expectOneMessage('Skyr aussortiert.');
      expect(
        find.text('${withUnit(entered, 'g')} Skyr aussortiert.'),
        findsNothing,
        reason: 'no amount: what went turned into everything',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('K80: "Behalten" keeps "Skyr" with the 400 g left at that '
      'moment', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await annaSetsItems(tester, world, [skyr(400)]);
    await typeAmount(tester, '450');
    await tapAmountConfirm(tester);
    expectItemQuestion(tester, 'Skyr');

    await leaveQuestionBy(tester, QuestionWayOut.safeButton);

    expect(world.itemsNamed('Skyr').single.currentAmount, 400);
    expect(amountDialog, findsNothing, reason: 'the dialog is closed');
    expect(itemPage, findsOneWidget, reason: 'the page stays open');
  });

  testWidgets('K80: the dialog is open, Anna ate 100 g: 100 g goes at once, '
      '300 g are left', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await annaSetsItems(tester, world, [skyr(400)]);

    await typeAmount(tester, '100');
    await tapAmountConfirm(tester);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(world.itemsNamed('Skyr').single.currentAmount, 300);
    expectOneMessage('${withUnit('100', 'g')} Skyr aussortiert.');
  });

  for (final byFill in [false, true]) {
    testWidgets('K80: "Skyr" is gone while the dialog is open '
        '(${byFill ? 'Alles/Rest' : '100 g'}): no success message, no '
        'crash, nothing comes back, the error shows', (tester) async {
      final world = await pumpDiscardFree(tester, items: [skyr(500)]);
      await tapTrash(tester);
      await annaSetsItems(tester, world, []);

      if (byFill) {
        await tapAmountFill(tester);
      } else {
        await typeAmount(tester, '100');
      }
      await tapAmountConfirm(tester);
      if (questionIsOpen()) {
        await tapQuestionDeed(tester);
      }

      expect(tester.takeException(), isNull, reason: 'no crash');
      expect(world.vorrat.items, isEmpty, reason: 'nothing comes back');
      expect(find.text('Artikel aussortiert.'), findsNothing);
      expect(find.text('Artikel gelöscht.'), findsNothing);
      for (final text in [
        'Skyr aussortiert.',
        '${withUnit('100', 'g')} Skyr aussortiert.',
      ]) {
        expect(find.text(text), findsNothing, reason: 'no "$text"');
      }
      expect(
        find.text('Aktion fehlgeschlagen. Bitte erneut versuchen.'),
        findsOneWidget,
        reason: 'nothing was taken out, and the app says so',
      );
    });
  }
}
