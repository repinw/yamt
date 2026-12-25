import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import 'p13_pick_harness.dart';
import 'vorbereiten_harness.dart';

// P17: while typing, my Vorrat, then the plain foods, then brands; and a swap
// searches by its new name. Needs the window of #940.

const _plain = PlainFood('china-roh', 'Chinakohl');
const _brand = BrandHit('b1', 'Chinakohl Bio', size: '500 g');

final _stock = <InventoryItem>[
  macroFood('china', 'Chinakohl', 850),
  macroFood('moehren', 'Möhren', 800),
];

Future<PickWindow> _open(
  WidgetTester tester,
  PickSeams seams, {
  String line = '800 g Spitzkohl',
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine(line),
    stock: _stock,
    seams: seams,
  );
  await w.tapCard('Austauschen');
  return w;
}

const _seams = PickSeams(plainFoods: [_plain], brandHits: [_brand]);

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f.first).dy;

void main() {
  group('P17', () {
    testWidgets('P17: typed "chinak": my Vorrat food with "850 g da", the card '
        'with the plain food, "Bestimmte Marke" with "je 100 g/ml" and the '
        'brand hit with its size, in this order', (tester) async {
      final w = await _open(tester, _seams);

      await w.type('chinak');

      expect(w.flat(w.pickRow('china')), contains('850 g da'));
      expect(w.pickRow('moehren'), findsNothing);
      final card = pickPlain('china-roh');
      expect(w.flat(card), contains('typische Werte'));
      expect(find.text('je 100 g/ml'), findsOneWidget);
      expect(w.flat(pickBrand('b1')), contains('500 g'));
      final order = [
        _top(tester, w.pickRow('china')),
        _top(tester, card),
        _top(tester, find.text('Bestimmte Marke')),
        _top(tester, pickBrand('b1')),
      ];
      expect(order, orderedEquals([...order]..sort()));
    });

    testWidgets('P17: the pack size stands at the bottom right of a brand '
        'hit only; the other rows have nothing there', (tester) async {
      final w = await _open(tester, _seams);
      await w.type('chinak');

      final size = RegExp(r'^\d[\d.,]* ?(g|kg|ml|l)$');
      Finder sizes(Finder row) => find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              size.hasMatch(
                widget.data ?? widget.textSpan?.toPlainText() ?? '',
              ),
        ),
      );
      expect(sizes(pickOwn('china')), findsNothing);
      expect(sizes(pickPlain('china-roh')), findsNothing);
      final brand = pickBrand('b1');
      final end = sizes(brand);
      expect(end, findsOneWidget);
      // At the right end of the second line: below the name, level with the
      // columns, right of them.
      expect(
        tester.getTopLeft(end).dy,
        greaterThan(
          tester
                  .getBottomLeft(
                    find.descendant(
                      of: brand,
                      matching: find.text('Chinakohl Bio'),
                    ),
                  )
                  .dy -
              1,
        ),
      );
      expect(
        tester.getTopLeft(end).dx,
        greaterThan(tester.getTopRight(macroColumn(brand, 'E')).dx - 1),
      );
    });

    testWidgets('P17: the "x" empties the field and the list of "Passt '
        'vielleicht" and "Alles im Vorrat" shows again', (tester) async {
      final w = await _open(tester, _seams);
      await w.type('chinak');

      await w.tap(find.byKey(pickClearKey));

      expect(w.screen, isNot(contains('Bestimmte Marke')));
      expect(w.pickRow('moehren'), findsOneWidget);
      expect(find.text('Alles im Vorrat'), findsOneWidget);
    });

    testWidgets('P17: a tap on a Vorrat food is the pick: "800 g Chinakohl", '
        '"statt Spitzkohl"', (tester) async {
      final w = await _open(tester, _seams);
      await w.type('chinak');

      await w.tap(w.pickRow('china'));

      expect(w.flat(w.row('l')), contains('800 g Chinakohl'));
      expect((await w.stored()).reservations, {'china': 800});
    });

    testWidgets('P17: one single hit is not taken by the app: the sheet '
        'stays, nothing is held', (tester) async {
      final w = await _open(tester, const PickSeams());

      await w.type('chinak');

      expect(w.pickRow('china'), findsOneWidget);
      expect(w.sheet, findsOneWidget);
      expect((await w.stored()).reservations, isEmpty);
    });

    testWidgets('P17: a swapped line searches by its new name, never by the '
        'old one', (tester) async {
      final queries = PickQueries();
      final run = runOf([pickedLine('l', '800 g Spitzkohl', 'china', 800)])
          .withSwap('l', 'Chinakohl');
      final w = await PickWindow.open(
        tester,
        run: run,
        stock: [
          macroFood('china', 'Chinakohl', 850),
          macroFood('chinabio', 'Chinakohl Bio', 500),
          macroFood('spitzrest', 'Spitzkohl Rest', 500),
        ],
        seams: PickSeams(
          plainFoods: const [_plain],
          brandHits: const [_brand],
          queries: queries,
        ),
      );
      await w.tapRowAction('l', 'Austauschen');
      await w.type('Chinakohl');

      expect(w.sheetText, contains('Für 800 g Chinakohl'));
      expect(queries.names, isNotEmpty);
      expect(queries.names.any((name) => name.contains('Spitzkohl')), isFalse);
    });

    testWidgets('P17: "Passt vielleicht" of a swapped line fits its new name', (
      tester,
    ) async {
      final run = runOf([pickedLine('l', '800 g Spitzkohl', 'china', 800)])
          .withSwap('l', 'Chinakohl');
      final w = await PickWindow.open(
        tester,
        run: run,
        stock: [
          macroFood('china', 'Chinakohl', 850),
          macroFood('chinabio', 'Chinakohl Bio', 500),
          macroFood('spitzrest', 'Spitzkohl Rest', 500),
        ],
      );

      await w.tapRowAction('l', 'Austauschen');

      final all = _top(tester, find.text('Alles im Vorrat'));
      expect(_top(tester, w.pickRow('chinabio')), lessThan(all));
      expect(_top(tester, w.pickRow('spitzrest')), greaterThan(all));
    });
  });
}
