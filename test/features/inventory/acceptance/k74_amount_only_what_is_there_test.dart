import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';

// Source: K74 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041).

void main() {
  const rows = <(String, String)>[
    ('nothing (empty field)', ''),
    ('0 g', '0'),
    ('600 g', '600'),
  ];
  for (final (label, entered) in rows) {
    testWidgets('K74: $label is not accepted, the dialog stays open and '
        'nothing changes', (tester) async {
      final world = await pumpDiscardFree(tester, items: [skyr(500)]);
      await tapTrash(tester);

      await typeAmount(tester, entered);
      await tapAmountConfirm(tester);

      expect(amountDialog, findsOneWidget, reason: 'the dialog stays open');
      expect(questionIsOpen(), isFalse, reason: 'no question');
      expect(world.itemsNamed('Skyr').single.currentAmount, 500);
      expect(find.text('Artikel aussortiert.'), findsNothing);
      expect(find.text('Artikel gelöscht.'), findsNothing);
    });
  }
}
