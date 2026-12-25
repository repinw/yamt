import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'p13_pick_harness.dart';

// P17 with #940 K15: a Vorrat food is an own pack for a typed search when its
// name or brand contains every typed word, apart from case; a blank word is
// no search.

final _stock = <InventoryItem>[
  macroFood('basmati', 'Basmati Reis', 500),
  macroFood('plain', 'Reis', 800),
  macroFood('noodles', 'Nudeln', 400),
];

Future<PickWindow> _open(WidgetTester tester) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis'),
    stock: _stock,
  );
  await w.tapCard('Hab ich');
  return w;
}

void main() {
  group('P17 typed words', () {
    testWidgets('P17: the case of the typed word does not matter', (
      tester,
    ) async {
      final w = await _open(tester);

      await w.type('REIS');

      expect(w.pickRow('basmati'), findsOneWidget);
      expect(w.pickRow('plain'), findsOneWidget);
      expect(w.pickRow('noodles'), findsNothing);
    });

    testWidgets('P17: every typed word must be in the name: "reis basmati" '
        'finds only "Basmati Reis"', (tester) async {
      final w = await _open(tester);

      await w.type('reis basmati');

      expect(w.pickRow('basmati'), findsOneWidget);
      expect(w.pickRow('plain'), findsNothing);
    });

    testWidgets('P17: a word that fits no Vorrat food leaves no row of the '
        'Vorrat', (tester) async {
      final w = await _open(tester);

      await w.type('zzz');

      expect(w.pickRow('basmati'), findsNothing);
      expect(w.pickRow('plain'), findsNothing);
      expect(w.pickRow('noodles'), findsNothing);
    });

    testWidgets('P17: a blank word is no search: the list of before typing '
        'stays', (tester) async {
      final w = await _open(tester);

      await w.type('  ');

      expect(find.text('Alles im Vorrat'), findsOneWidget);
      expect(w.pickRow('noodles'), findsOneWidget);
    });
  });
}
