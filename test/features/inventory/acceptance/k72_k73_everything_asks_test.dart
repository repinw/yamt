import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';

// Source: K72 and K73 in lib/features/inventory/CRITERIA.md, section
// "Aussortieren ohne Gründe" (issue #1041; diary RA1, RA2).
//
// Not covered: the suggestion "Aufgebraucht" of the shopping list (the last
// "And" of K72). It follows from the item being gone, which these tests
// check; the shopping page is not opened here.

Future<void> _everythingOf(
  WidgetTester tester,
  InventoryItem item, {
  required bool byFillButton,
}) async {
  await tapTrash(tester);
  if (byFillButton) {
    await tapAmountFill(tester);
  } else {
    await typeAmount(tester, '${item.currentAmount ~/ item.amountScale}');
  }
  await tapAmountConfirm(tester);
}

void main() {
  // The rows of K72 that ask: item and the way to "everything".
  final k72Rows = <(String, InventoryItem, bool)>[
    ('Skyr 500 g: "Alles/Rest"', skyr(500), true),
    ('Skyr 500 g: typed 500', skyr(500), false),
    ('Eier 1 Stück: "Alles/Rest"', eier(1), true),
  ];
  for (final (label, item, byFill) in k72Rows) {
    testWidgets('K72: $label asks "${item.name} aussortieren?" and the item '
        'is still there while it is open', (tester) async {
      final world = await pumpDiscardFree(
        tester,
        items: [item],
        openItemId: item.id,
      );

      await _everythingOf(tester, item, byFillButton: byFill);

      expectItemQuestion(tester, item.name);
      final stored = world.itemsNamed(item.name);
      expect(stored, hasLength(1), reason: 'not gone before the deed button');
      expect(stored.single.currentAmount, item.currentAmount);
      expect(find.text('Auf die Liste'), findsNothing);
    });
  }

  testWidgets('K72: "Skyr": 100 g asks no question', (tester) async {
    await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await typeAmount(tester, '100');
    await tapAmountConfirm(tester);

    expect(questionIsOpen(), isFalse);
  });

  testWidgets('K72: tap "Aussortieren": "Skyr" is gone, the page closes, '
      '"Skyr aussortiert." with "Rückgängig"', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await _everythingOf(tester, skyr(500), byFillButton: true);

    await tapQuestionDeed(tester);

    expect(world.vorrat.items, isEmpty, reason: 'no empty "Skyr" with 0 g');
    expect(itemPage, findsNothing, reason: 'the item page closes');
    expectOneMessage('Skyr aussortiert.');
    expect(
      find.text('${withUnit('500', 'g')} Skyr aussortiert.'),
      findsNothing,
    );
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(find.text('Auf die Liste'), findsNothing);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('K72: ${way.name} keeps "Skyr" with 500 g and the page '
        'open', (tester) async {
      final world = await pumpDiscardFree(tester, items: [skyr(500)]);
      await _everythingOf(tester, skyr(500), byFillButton: true);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse, reason: 'the question closes');
      expect(amountDialog, findsNothing, reason: 'the amount dialog is closed');
      expect(world.itemsNamed('Skyr').single.currentAmount, 500);
      expect(itemPage, findsOneWidget, reason: 'the item page stays open');
    });
  }

  testWidgets('K72: "Rückgängig" after "Aussortieren" brings "Skyr" back '
      'with 500 g', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await _everythingOf(tester, skyr(500), byFillButton: true);
    await tapQuestionDeed(tester);
    expect(world.vorrat.items, isEmpty);

    await tapUndo(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
  });

  testWidgets('K73: the trash of a used-up "Skyr" asks at once, without '
      'an amount dialog', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(0)]);

    await tapTrash(tester);

    expect(amountDialog, findsNothing, reason: 'nothing to choose');
    expectItemQuestion(tester, 'Skyr');
    expect(world.itemsNamed('Skyr'), hasLength(1));
    expectNoReasons();
  });

  testWidgets('K73: tap "Aussortieren": "Skyr" is gone, the page closes, '
      '"Skyr aussortiert." with "Rückgängig"', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(0)]);
    await tapTrash(tester);

    await tapQuestionDeed(tester);

    expect(world.vorrat.items, isEmpty);
    expect(itemPage, findsNothing, reason: 'the page closes');
    expectOneMessage('Skyr aussortiert.');
    expect(find.text('Rückgängig'), findsOneWidget);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('K73: ${way.name} keeps "Skyr" used up and the page open', (
      tester,
    ) async {
      final world = await pumpDiscardFree(tester, items: [skyr(0)]);
      await tapTrash(tester);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(world.itemsNamed('Skyr').single.currentAmount, 0);
      expect(itemPage, findsOneWidget, reason: 'the page stays open');
    });
  }

  testWidgets('K73: "Rückgängig" brings the used-up "Skyr" back', (
    tester,
  ) async {
    final world = await pumpDiscardFree(tester, items: [skyr(0)]);
    await tapTrash(tester);
    await tapQuestionDeed(tester);
    expect(world.vorrat.items, isEmpty);

    await tapUndo(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 0);
  });
}
