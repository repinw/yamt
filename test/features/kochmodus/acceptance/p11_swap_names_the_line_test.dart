import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'p13_pick_harness.dart';
import 'vorbereiten_harness.dart';

// P11: "Austauschen" gives the line the pick's name, for this cooking only,
// and what each pick does to the amount. Needs the window of #940.

Future<PickWindow> _open(
  WidgetTester tester,
  String line,
  List<InventoryItem> stock,
) => PickWindow.open(tester, run: oneLine(line), stock: stock);

Future<void> _pick(PickWindow w, String answer, String itemId) async {
  await w.tapCard(answer);
  await w.tap(w.pickRow(itemId));
}

void main() {
  group('P11', () {
    testWidgets('P11: "Austauschen", pick "Chinakohl" (850 g): the line is '
        '"800 g Chinakohl" with "statt Spitzkohl", nothing asked', (
      tester,
    ) async {
      final w = await _open(tester, '800 g Spitzkohl', [
        macroFood('china', 'Chinakohl', 850),
      ]);
      await w.tapCard('Austauschen');
      expect(w.flat(w.pickRow('china')), contains('Chinakohl'));

      await w.tap(w.pickRow('china'));

      expect(w.flat(w.row('l')), contains('800 g Chinakohl'));
      expect(w.textsOf(w.row('l')), contains('statt Spitzkohl'));
      expect(w.screen, isNot(contains('Wie viel nimmst du?')));
      final stored = await w.stored();
      expect(stored.reservations, {'china': 800});
      expect(stored.swapOf('l'), 'Chinakohl');
    });

    testWidgets('P11: the recipe still says "800 g Spitzkohl"', (tester) async {
      final w = await _open(tester, '800 g Spitzkohl', [
        macroFood('china', 'Chinakohl', 850),
      ]);

      await _pick(w, 'Austauschen', 'china');

      expect((await w.line('l')).text, '800 g Spitzkohl');
    });

    testWidgets('P11: "Hab ich" with "Chinakohl" keeps the name "Spitzkohl" '
        'and shows no "statt"', (tester) async {
      final w = await _open(tester, '800 g Spitzkohl', [
        macroFood('china', 'Chinakohl', 850),
      ]);

      await _pick(w, 'Hab ich', 'china');

      expect(w.flat(w.row('l')), contains('Spitzkohl'));
      expect(w.flat(w.row('l')), isNot(contains('Chinakohl')));
      expect(w.flat(w.row('l')), isNot(contains('statt')));
      expect((await w.stored()).swapOf('l'), isNull);
    });

    testWidgets('P11: the same name: "800 g Spitzkohl", no "statt"', (
      tester,
    ) async {
      final w = await _open(tester, '800 g Spitzkohl', [
        macroFood('spitz', 'Spitzkohl', 900),
      ]);

      await _pick(w, 'Austauschen', 'spitz');

      expect(w.flat(w.row('l')), contains('800 g Spitzkohl'));
      expect(w.flat(w.row('l')), isNot(contains('statt')));
    });

    for (final (line, pick, unit, amount, name, held) in [
      ('200 ml Sahne', 'Schmand', InventoryAmountUnit.gram, 200, '200 ml', 200),
      ('1 Zwiebel', 'Schalotten', InventoryAmountUnit.piece, 3, '1', 1),
    ]) {
      testWidgets('P11: "$line", pick "$pick" ($amount ${unit.code}): '
          '"$name $pick", nothing asked, $held held', (tester) async {
        final w = await _open(tester, line, [
          macroFood('p', pick, amount, unit: unit),
        ]);

        await _pick(w, 'Austauschen', 'p');

        expect(w.flat(w.row('l')), contains('$name $pick'));
        expect(w.screen, isNot(contains('Wie viel nimmst du?')));
        expect((await w.stored()).reservations, {'p': held});
      });
    }

    for (final (line, pick, unit, amount, answer) in [
      ('1 Zwiebel', 'Schalotten', InventoryAmountUnit.gram, 250, null),
      ('2 EL Sojasoße', 'Würze', InventoryAmountUnit.gram, 188, null),
      (
        '800 g Spitzkohl',
        'Chinakohl',
        InventoryAmountUnit.piece,
        1,
        '1 Stück · alles',
      ),
    ]) {
      testWidgets('P11: "$line", pick "$pick" ($amount ${unit.code}): '
          '"Wie viel nimmst du?" opens', (tester) async {
        final w = await _open(tester, line, [
          macroFood('p', pick, amount, unit: unit),
        ]);

        await _pick(w, 'Austauschen', 'p');

        expect(w.screen, contains('Wie viel nimmst du?'));
        if (answer != null) expect(w.screen, contains(answer));
      });
    }

    testWidgets('P11: "Austauschen" on a line with a pick releases the old '
        'pick and holds the new one', (tester) async {
      final run = runOf([pickedLine('l', '800 g Spitzkohl', 'spitz', 800)]);
      final w = await PickWindow.open(
        tester,
        run: run,
        stock: [
          macroFood('spitz', 'Spitzkohl', 1000),
          macroFood('china', 'Chinakohl', 850),
        ],
      );

      await w.tapRowAction('l', 'Austauschen');
      await w.tap(w.pickRow('china'));

      expect((await w.stored()).reservations, {'china': 800});
    });

    testWidgets('P11 and P44: after "Austauschen" to a food kept by weight '
        'the sheet "Wie viel nimmst du?" names the new food everywhere, '
        'amount first', (tester) async {
      final w = await _open(tester, '2 EL Mayonnaise', [
        macroFood('remo', 'Remoulade', 250),
      ]);

      await _pick(w, 'Austauschen', 'remo');

      final sheet = w.screen;
      expect(sheet, contains('Wie viel nimmst du?'));
      expect(sheet, contains('2 EL Remoulade'));
      expect(sheet, contains('statt Mayonnaise'));
      expect(sheet, contains('250 g Remoulade da'));
      expect(sheet, contains('250 g · alles'));
      expect(sheet, isNot(contains('Mayonnaise da')));
      expect(sheet, isNot(contains('Alles ·')));
      expect(sheet, isNot(contains('Remoulade · 250 g da')));
    });

    testWidgets('P11: a second "Austauschen" says "statt" with the recipe\'s '
        'name, not the first pick', (tester) async {
      final w = await _open(tester, '800 g Spitzkohl', [
        macroFood('china', 'Chinakohl', 850),
        macroFood('wirsing', 'Wirsing', 900),
      ]);

      await _pick(w, 'Austauschen', 'china');
      await w.tapRowAction('l', 'Austauschen');
      await w.tap(w.pickRow('wirsing'));

      expect(w.flat(w.row('l')), contains('800 g Wirsing'));
      expect(w.textsOf(w.row('l')), contains('statt Spitzkohl'));
      expect(w.flat(w.row('l')), isNot(contains('Chinakohl')));
    });
  });
}
