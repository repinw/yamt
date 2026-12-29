import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import 'p13_pick_harness.dart';

// P14: before typing, "Passt vielleicht", the plain food, "Alles im Vorrat";
// and the trap that the app never picks a Vorrat food. Needs #940.

const _rice = PlainFood('reis-roh', 'Reis, roh');
const _seams = PickSeams(plainFoods: [_rice]);

final _stock = <InventoryItem>[
  macroFood('lang', 'Langkornreis', 800),
  macroFood('basmati', 'Basmatireis', 180),
  macroFood('moehren', 'Möhren', 800),
  macroFood('joghurt', 'Naturjoghurt', 500),
];

Future<PickWindow> _open(
  WidgetTester tester, {
  String line = '240 g Reis (roh)',
  List<InventoryItem>? stock,
  PickSeams seams = _seams,
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine(line),
    stock: stock ?? _stock,
    seams: seams,
  );
  await w.tapCard('Hab ich');
  return w;
}

double _top(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder.first).dy;

void main() {
  setUpAll(loadRealFonts);
  group('P14', () {
    testWidgets('P14: from the top: "Passt vielleicht", the fitting rice '
        'foods, the card with the plain food, "Alles im Vorrat", the other '
        'foods', (tester) async {
      final w = await _open(tester);

      final heading = find.text('Passt vielleicht');
      expect(heading, findsOneWidget);
      final order = [
        _top(tester, heading),
        _top(tester, w.pickRow('lang')),
        _top(tester, w.pickRow('basmati')),
        _top(tester, pickPlain('reis-roh')),
        _top(tester, find.text('Alles im Vorrat')),
        _top(tester, w.pickRow('moehren')),
        _top(tester, w.pickRow('joghurt')),
      ];
      expect(order, orderedEquals([...order]..sort()));
    });

    testWidgets('P14: the card shows "Reis, roh" with its values and "typische '
        'Werte"', (tester) async {
      final w = await _open(tester);

      final card = pickPlain('reis-roh');
      expect(w.flat(card), contains('Reis, roh'));
      expect(w.flat(card), contains('typische Werte'));
      expect(w.flat(card), matches(RegExp(r'F\s*0,6\s*KH\s*78\s*E\s*7')));
    });

    testWidgets('P14: a food under "Passt vielleicht" does not stand again '
        'under "Alles im Vorrat"', (tester) async {
      final w = await _open(tester);

      expect(w.pickRow('lang'), findsOneWidget);
      expect(w.pickRow('basmati'), findsOneWidget);
    });

    testWidgets('P14: nothing fits: no heading "Passt vielleicht", the card '
        'and "Alles im Vorrat" stay', (tester) async {
      final w = await _open(
        tester,
        line: '800 g Spitzkohl',
        stock: [macroFood('moehren', 'Möhren', 800)],
        seams: const PickSeams(plainFoods: [PlainFood('spitz', 'Spitzkohl')]),
      );

      expect(find.text('Passt vielleicht'), findsNothing);
      expect(pickPlain('spitz'), findsOneWidget);
      expect(find.text('Alles im Vorrat'), findsOneWidget);
      expect(w.pickRow('moehren'), findsOneWidget);
    });

    testWidgets('P14: the server knows no plain food: no card, no error', (
      tester,
    ) async {
      final w = await _open(tester, seams: const PickSeams());

      expect(w.screen, isNot(contains('typische Werte')));
      expect(find.byKey(pickMessageKey), findsNothing);
      expect(w.pickRow('lang'), findsOneWidget);
    });

    testWidgets('P14: the server fails: no card, no error', (tester) async {
      final w = await _open(tester, seams: const PickSeams(plainFails: true));

      expect(w.screen, isNot(contains('typische Werte')));
      expect(find.byKey(pickMessageKey), findsNothing);
    });

    testWidgets('P14: a food that is eaten up is not listed', (tester) async {
      final w = await _open(
        tester,
        stock: [
          ..._stock,
          macroFood('leer', 'Reis leer', 800).copyWith(currentAmount: 0),
        ],
      );

      expect(w.pickRow('leer'), findsNothing);
    });

    testWidgets('P14: a Vorrat food is never picked by the app, also when only '
        'one fits: the sheet stays, the line stays open, nothing is held', (
      tester,
    ) async {
      final w = await _open(
        tester,
        stock: [macroFood('lang', 'Langkornreis', 800)],
        seams: const PickSeams(),
      );

      expect(w.sheet, findsOneWidget);
      expect((await w.line('l')).settlement, isA<LineOpen>());
      expect((await w.stored()).reservations, isEmpty);
    });
  });

  testWidgets('P46: each food shows its comparison bar, the headings carry '
      'no "je 100 g/ml"', (tester) async {
    final w = await _open(
      tester,
      stock: [
        macroFood('lang', 'Langkornreis', 800, kcal: 349),
        macroFood(
          'milch',
          'Milch',
          500,
          kcal: 47,
          unit: InventoryAmountUnit.milliliter,
        ),
      ],
    );

    expect(kcalBarLines(tester, w.pickRow('lang')), ['349 kcal', 'je 100 g']);
    expect(kcalBarLines(tester, w.pickRow('milch')), ['47 kcal', 'je 100 ml']);
    expect(kcalBarLines(tester, pickPlain('reis-roh')).last, 'je 100 g');
    expect(find.text('Passt vielleicht'), findsOneWidget);
    expect(w.screen, isNot(contains('je 100 g/ml')));
  });
}
