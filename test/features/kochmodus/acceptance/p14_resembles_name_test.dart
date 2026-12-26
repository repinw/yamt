import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'p13_pick_harness.dart';

// P14 (changed 2026-12-25): a food stands under "Passt vielleicht" only when
// its name resembles the food of the line, never because of a word for how
// much, which measure, or how it is cut or prepared. No word list decides it,
// so these tests name the kinds of words, not a list.
//
// The user's case (phone test "Kochen und Fertig"): for a line with Lauch the
// window listed Band-Nudeln, Tilsiter, Milch twice and passierte Tomaten. The
// matcher scores the whole line against name and brand, and a word that both
// share counts, whichever word it is: "g" and "1" of a size in the name
// ("Milch 1 l", "Tilsiter 500 g"), "in", "geschnitten", "Scheiben", "Stange".

InventoryItem _food(
  String id,
  String name,
  int amount, {
  String? brand,
  bool ml = false,
}) {
  final item = macroFood(
    id,
    name,
    amount,
    unit: ml ? InventoryAmountUnit.milliliter : InventoryAmountUnit.gram,
  );
  return brand == null ? item : item.copyWith(brand: brand);
}

/// The ids of the foods under "Passt vielleicht": those above the heading
/// "Alles im Vorrat".
Set<String> _suggested(WidgetTester tester, PickWindow w, List<String> ids) {
  final all = find.text('Alles im Vorrat');
  final limit = all.evaluate().isEmpty
      ? double.infinity
      : tester.getTopLeft(all.first).dy;
  return {
    for (final id in ids)
      if (w.pickRow(id).evaluate().isNotEmpty &&
          tester.getTopLeft(w.pickRow(id).first).dy < limit)
        id,
  };
}

Future<Set<String>> _open(
  WidgetTester tester,
  String line,
  List<InventoryItem> stock,
) async {
  final w = await PickWindow.open(tester, run: oneLine(line), stock: stock);
  await w.tapCard('Hab ich');
  final ids = [for (final item in stock) item.id];
  for (final id in ids) {
    expect(w.pickRow(id), findsOneWidget, reason: 'Every food stays offered.');
  }
  final suggested = _suggested(tester, w, ids);
  // The heading is there exactly when something is suggested.
  expect(
    w.sheetText.contains('Passt vielleicht'),
    suggested.isNotEmpty,
    reason: 'The heading "Passt vielleicht" only with a food under it.',
  );
  return suggested;
}

void main() {
  group('P14 table of the criterion', () {
    testWidgets('P14: "1 Stange Lauch, in Ringe geschnitten", Vorrat '
        'Band-Nudeln, Tilsiter, Milch, Milch, passierte Tomaten: the part '
        '"Passt vielleicht" is missing', (tester) async {
      final suggested = await _open(
        tester,
        '1 Stange Lauch, in Ringe geschnitten',
        [
          _food('nudeln', 'Band-Nudeln', 500),
          _food('tilsiter', 'Tilsiter', 300),
          _food('milch1', 'Milch', 1000, ml: true),
          _food('milch2', 'Milch', 1000, ml: true),
          _food('tomaten', 'passierte Tomaten', 500),
        ],
      );

      expect(suggested, isEmpty);
    });

    testWidgets('P14: the same line, Vorrat Lauch, Band-Nudeln, Milch: '
        '"Passt vielleicht" lists Lauch only', (tester) async {
      final suggested = await _open(
        tester,
        '1 Stange Lauch, in Ringe geschnitten',
        [
          _food('lauch', 'Lauch', 400),
          _food('nudeln', 'Band-Nudeln', 500),
          _food('milch', 'Milch', 1000, ml: true),
        ],
      );

      expect(suggested, {'lauch'});
    });

    testWidgets('P14: "400 g passierte Tomaten", Vorrat passierte Tomaten, '
        'Milch: "Passt vielleicht" lists passierte Tomaten only', (
      tester,
    ) async {
      final suggested = await _open(tester, '400 g passierte Tomaten', [
        _food('tomaten', 'passierte Tomaten', 500),
        _food('milch', 'Milch', 1000, ml: true),
      ]);

      expect(suggested, {'tomaten'});
    });
  });

  group('P14 the user case: what is not the food never suggests', () {
    // The packs of the user's Vorrat, as a Vorrat row names them: with the
    // size of the pack in the name.
    final sized = [
      _food('nudeln', 'Band-Nudeln 500 g', 500),
      _food('tilsiter', 'Tilsiter 500 g', 500),
      _food('milch1', 'Milch 1 l', 1000, ml: true),
      _food('milch2', 'Milch 1 l', 1000, ml: true),
      _food('tomaten', 'passierte Tomaten 500 g', 500),
    ];
    for (final line in [
      '1 Stange Lauch (ca. 250 g), in feine Ringe geschnitten',
      '1 Stange Lauch, in Ringe geschnitten',
      '2 Stangen Lauch (ca. 300 g)',
      '250 g Lauch',
    ]) {
      testWidgets('P14: "$line": a size in the name ("500 g", "1 l") is no '
          'resemblance: no "Passt vielleicht"', (tester) async {
        final suggested = await _open(tester, line, sized);

        expect(suggested, isEmpty);
      });
    }

    for (final (how, name, brand, line) in [
      (
        'how it is cut, in the name',
        'Tilsiter in Scheiben',
        null,
        'Lauch in Scheiben geschnitten',
      ),
      (
        'how it is cut, in the brand',
        'Tilsiter',
        'geschnitten',
        '1 Stange Lauch, in Ringe geschnitten',
      ),
      (
        'how it is cut, brand and line share "Ringe"',
        'Tilsiter',
        'Ringe',
        '1 Stange Lauch, in Ringe geschnitten',
      ),
      (
        'a measure word in the brand',
        'Milch 3,5 %',
        'Stange',
        '1 Stange Lauch',
      ),
      (
        'a small word of the line in the brand',
        'Passierte Tomaten',
        'in Stücken',
        '1 Stange Lauch, in Ringe geschnitten',
      ),
    ]) {
      testWidgets('P14: "$line", Vorrat "$name" ($brand): $how, no '
          '"Passt vielleicht"', (tester) async {
        final suggested = await _open(tester, line, [
          _food('other', name, 500, brand: brand),
        ]);

        expect(suggested, isEmpty);
      });
    }

    testWidgets('P14: with Lauch in the Vorrat too, only Lauch stands under '
        '"Passt vielleicht", whatever the other packs are called', (
      tester,
    ) async {
      final suggested = await _open(
        tester,
        '1 Stange Lauch (ca. 250 g), in feine Ringe geschnitten',
        [_food('lauch', 'Lauch', 400), ...sized],
      );

      expect(suggested, {'lauch'});
    });
  });

  group('P14 guards: what resembles the food stays', () {
    testWidgets('P14: "240 g Reis (roh)": Langkornreis and Basmatireis stay '
        'under "Passt vielleicht", Milch 1 l does not', (tester) async {
      final suggested = await _open(tester, '240 g Reis (roh)', [
        _food('lang', 'Langkornreis', 800),
        _food('basmati', 'Basmatireis', 500),
        _food('milch', 'Milch 1 l', 1000, ml: true),
      ]);

      expect(suggested, {'lang', 'basmati'});
    });

    testWidgets('P14: "500 g Hackfleisch": Rinderhackfleisch stays, '
        'Tilsiter 500 g does not', (tester) async {
      final suggested = await _open(tester, '500 g Hackfleisch', [
        _food('rind', 'Rinderhackfleisch', 1000),
        _food('tilsiter', 'Tilsiter 500 g', 500),
      ]);

      expect(suggested, {'rind'});
    });

    testWidgets('P14: "1 Zwiebel": "Zwiebel rot" stays, "Milch 1 l" does '
        'not', (tester) async {
      final suggested = await _open(tester, '1 Zwiebel', [
        _food('rot', 'Zwiebel rot', 500),
        _food('milch', 'Milch 1 l', 1000, ml: true),
      ]);

      expect(suggested, {'rot'});
    });

    testWidgets('P14: "200 g Nudeln": Band-Nudeln stays, passierte Tomaten '
        '500 g does not', (tester) async {
      final suggested = await _open(tester, '200 g Nudeln', [
        _food('nudeln', 'Band-Nudeln', 500),
        _food('tomaten', 'passierte Tomaten 500 g', 500),
      ]);

      expect(suggested, {'nudeln'});
    });
  });

  group('P14 the name of the food in the Vorrat stands in the line', () {
    final rows = <(String, List<InventoryItem>, Set<String>)>[
      (
        'Saft einer Zitrone',
        [
          _food('zitronen', 'Zitronen', 500),
          _food('milch', 'Milch', 1000, ml: true),
        ],
        {'zitronen'},
      ),
      (
        'Abrieb einer Zitrone',
        [
          _food('bio', 'Bio-Zitronen', 500),
          _food('milch', 'Milch 1 l', 1000, ml: true),
        ],
        {'bio'},
      ),
      (
        'Butter für die Form',
        [_food('butter', 'Butter', 250), _food('form', 'Backform', 1)],
        {'butter'},
      ),
      (
        '1 Lauch in feinen Streifen',
        [
          _food('lauch', 'Lauch', 400),
          _food('puten', 'Putenstreifen', 300),
          _food('speck', 'Speck Streifen', 200),
        ],
        {'lauch'},
      ),
      (
        '200 g Philadelphia',
        [
          _food('frisch', 'Frischkäse', 400, brand: 'Philadelphia'),
          _food('milch', 'Milch', 1000, ml: true),
        ],
        {'frisch'},
      ),
      (
        '1 stange lauch in ringe geschnitten',
        [
          _food('lauch', 'Lauch', 400),
          _food('tilsiter', 'Tilsiter', 300, brand: 'Ringe'),
        ],
        {'lauch'},
      ),
      ('200 g', [_food('tilsiter', 'Tilsiter 200 g', 200)], <String>{}),
    ];
    for (final (line, stock, expected) in rows) {
      testWidgets('P14: "$line", Vorrat ${[for (final i in stock) i.name]}: '
          '"Passt vielleicht" lists $expected', (tester) async {
        final suggested = await _open(tester, line, stock);

        expect(suggested, expected);
      });
    }
  });
}
