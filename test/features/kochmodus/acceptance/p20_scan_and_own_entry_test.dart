import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../../helpers/fake_mobile_scanner_platform.dart';
import 'p13_pick_harness.dart';

// P20: "Scannen" and "Selbst eintragen". Needs the window of #940. The camera
// itself, saving a new food and the scan of a product that is not in the
// Vorrat are not here: they are "as today" or phone only.

Future<PickWindow> _open(WidgetTester tester) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('800 g Spitzkohl'),
    stock: [macroFood('china', 'Chinakohl', 850, barcode: '4012345678901')],
  );
  await w.tapCard('Austauschen');
  return w;
}

void main() {
  group('P20', () {
    testWidgets('P20: "Scannen", a barcode of a food in my Vorrat with '
        'something free: that food is the pick', (tester) async {
      final scanner = FakeMobileScannerPlatform.install();
      final w = await _open(tester);

      await w.tap(find.descendant(of: w.sheet, matching: find.text('Scannen')));
      scanner.scan('4012345678901');
      await w.harness.idle(tester);

      expect(w.flat(w.row('l')), contains('800 g Chinakohl'));
      expect((await w.stored()).reservations, {'china': 800});
    });

    testWidgets('P20: "Scannen", cancel: the sheet as before', (tester) async {
      FakeMobileScannerPlatform.install();
      final w = await _open(tester);
      await w.tap(find.descendant(of: w.sheet, matching: find.text('Scannen')));

      w.harness.router.pop();
      await w.harness.idle(tester);

      expect(w.sheet, findsOneWidget);
      expect((await w.line('l')).settlement, isA<LineOpen>());
    });

    testWidgets('P20: "Selbst eintragen", leave without saving: the sheet as '
        'before', (tester) async {
      final w = await _open(tester);
      await w.tap(
        find.descendant(of: w.sheet, matching: find.text('Selbst eintragen')),
      );

      w.harness.router.pop();
      await w.harness.idle(tester);

      expect(w.sheet, findsOneWidget);
      expect((await w.line('l')).settlement, isA<LineOpen>());
      expect((await w.stored()).reservations, isEmpty);
    });
  });
}
