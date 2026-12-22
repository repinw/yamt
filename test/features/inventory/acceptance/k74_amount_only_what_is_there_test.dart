import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';

// Source: K74 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041). The texts under the field are those of the
// criterion, "Texts 2026-12-22".

const _zero = 'Bitte eine Menge über 0 eingeben.';
const _whole = 'Bitte eine ganze Zahl über 0 eingeben.';

void main() {
  String onlyLeft(String number, String unit) =>
      'Nur noch ${withUnit(number, unit)} da.';
  final rows = <(String, InventoryItem, String, String)>[
    ('Skyr: nothing (empty field)', skyr(500), '', _whole),
    ('Skyr: 0 g', skyr(500), '0', _whole),
    ('Skyr: no number, only ","', skyr(500), ',', _whole),
    ('Skyr: 12,5 g', skyr(500), '12,5', _whole),
    ('Milch: 0 ml', milch(1000), '0', _whole),
    ('Eier: nothing (empty field)', eier(10), '', _zero),
    ('Eier: 0', eier(10), '0', _zero),
    ('Eier: no number, only ","', eier(10), ',', _zero),
    ('Skyr: 600 g', skyr(500), '600', onlyLeft('500', 'g')),
    ('Skyr: 501 g', skyr(500), '501', onlyLeft('500', 'g')),
    ('Milch: 1200 ml', milch(1000), '1200', onlyLeft('1000', 'ml')),
    ('Eier: 11', eier(10), '11', onlyLeft('10', 'Stk')),
    ('Eier: 10,5', eier(10), '10,5', onlyLeft('10', 'Stk')),
  ];
  for (final (label, item, entered, text) in rows) {
    testWidgets('K74: $label is not accepted: "$text" under the field, the '
        'dialog stays open and nothing changes', (tester) async {
      final world = await pumpDiscardFree(
        tester,
        items: [item],
        openItemId: item.id,
      );
      await tapTrash(tester);

      await typeAmount(tester, entered);
      await tapAmountConfirm(tester);

      expect(amountDialog, findsOneWidget, reason: 'the dialog stays open');
      expectInAmountDialog(text);
      expect(
        find.text('Bitte gültige Zahlen eingeben.'),
        findsNothing,
        reason: 'not the old text',
      );
      expect(questionIsOpen(), isFalse, reason: 'no question');
      expect(
        world.itemsNamed(item.name).single.currentAmount,
        item.currentAmount,
      );
      expect(find.text('Artikel aussortiert.'), findsNothing);
      expect(find.text('Artikel gelöscht.'), findsNothing);
    });
  }
}
