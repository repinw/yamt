import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';

// Source: K70 and K71 in lib/features/inventory/CRITERIA.md, section
// "Aussortieren ohne Gründe" (issue #1041).

void main() {
  // The rows of K70: the item, and the unit of its amount dialog.
  final k70Rows = <(String, InventoryItem, String)>[
    ('Skyr, 500 g', skyr(500), 'g'),
    ('Milch, 1000 ml', milch(1000), 'ml'),
    ('Eier, 10 Stück', eier(10), 'Stk'),
  ];
  for (final (label, item, unit) in k70Rows) {
    testWidgets('K70: the trash opens the amount dialog at once ($label)', (
      tester,
    ) async {
      await pumpDiscardFree(tester, items: [item], openItemId: item.id);

      await tapTrash(tester);

      expect(amountDialog, findsOneWidget, reason: 'the amount dialog');
      final title = tester.widget<AlertDialog>(amountDialog).title! as Text;
      expect(title.data, 'Aussortieren', reason: 'the title');
      expect(
        find.descendant(
          of: inAmountDialog('inventory_item_amount_dialog_fill_button'),
          matching: find.text('Alles/Rest'),
        ),
        findsOneWidget,
        reason: 'the quick fill',
      );
      expect(
        find.descendant(
          of: inAmountDialog('inventory_item_amount_dialog_confirm_button'),
          matching: find.text('Aussortieren'),
        ),
        findsOneWidget,
        reason: 'the button is named after the deed',
      );
      expect(
        find.descendant(of: amountDialog, matching: find.text(unit)),
        findsOneWidget,
        reason: 'the unit "$unit"',
      );
      expect(
        find.descendant(of: amountDialog, matching: find.text('Menge')),
        findsOneWidget,
        reason: 'the field is labelled "Menge" for every unit',
      );
      expect(
        find.descendant(of: amountDialog, matching: find.text('Gewicht')),
        findsNothing,
        reason: 'not the old label "Gewicht"',
      );
      expectNoReasons();
      expect(questionIsOpen(), isFalse);
    });
  }

  testWidgets('K70: "Abbrechen" changes nothing and the page stays open', (
    tester,
  ) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    expect(amountDialog, findsOneWidget);

    await tapAndBrief(
      tester,
      inAmountDialog('inventory_item_amount_dialog_cancel_button'),
    );

    expect(amountDialog, findsNothing, reason: 'the dialog is closed');
    expect(itemPage, findsOneWidget, reason: 'the item page stays open');
    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
    expect(find.text('Artikel aussortiert.'), findsNothing);
    expect(questionIsOpen(), isFalse);
  });

  // The rows of K71: item, what I enter, what is left.
  final k71Rows = <(InventoryItem, String, int, String)>[
    (skyr(500), '100', 400, '${withUnit('100', 'g')} Skyr aussortiert.'),
    (skyr(500), '499', 1, '${withUnit('499', 'g')} Skyr aussortiert.'),
    (milch(1000), '250', 750, '${withUnit('250', 'ml')} Milch aussortiert.'),
    (eier(10), '3', 7, '${withUnit('3', 'Stk')} Eier aussortiert.'),
  ];
  for (final (item, entered, left, message) in k71Rows) {
    testWidgets('K71: ${item.name}: $entered goes at once, $left left', (
      tester,
    ) async {
      final world = await pumpDiscardFree(
        tester,
        items: [item],
        openItemId: item.id,
      );
      await tapTrash(tester);

      await typeAmount(tester, entered);
      await tapAmountConfirm(tester);

      expect(questionIsOpen(), isFalse, reason: 'no confirm dialog');
      final stored = world.itemsNamed(item.name);
      expect(stored, hasLength(1), reason: 'the item stays');
      expect(stored.single.currentAmount, left * item.amountScale);
      expect(itemPage, findsNothing, reason: 'the item page closes');
      expectOneMessage(message);
      expect(find.text('Rückgängig'), findsOneWidget);
      expect(find.text('Auf die Liste'), findsNothing);
      expectNoReasons();
    });
  }

  testWidgets('K71: "Rückgängig" gives "Skyr" its 500 g back', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await typeAmount(tester, '100');
    await tapAmountConfirm(tester);
    expect(world.itemsNamed('Skyr').single.currentAmount, 400);

    await tapUndo(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
  });
}
