import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import 'p13_pick_harness.dart';

// K18 and P11 (changed 2026-12-25): closing "Wie viel nimmst du?" (back, a
// tap beside it, pulling it down) or the keypad behind "Andere Menge" stores
// nothing: the line, the Vorrat and its held amounts stay exactly as before
// the pick. "Beim Kochen wiegen" stays a real answer. The ways in: "Hab ich",
// "Austauschen" and a new food from the search.

const _asked = 'Wie viel nimmst du?';
const _line = '1 Zwiebel';
const _spoons = '2 EL Mayonnaise';
const _mayo = PlainFood('mayo', 'Mayonnaise');

/// What the cooking and the Vorrat hold, to compare before and after.
@immutable
class _State {
  const new(this.reservations, this.amounts, this.settlement, this.swap);

  final Map<String, int> reservations;
  final Map<String, num> amounts;
  final LineSettlement settlement;
  final String? swap;

  @override
  bool operator ==(Object other) =>
      other is _State &&
      mapEquals(other.reservations, reservations) &&
      mapEquals(other.amounts, amounts) &&
      other.settlement == settlement &&
      other.swap == swap;

  @override
  int get hashCode => Object.hash(settlement, swap, reservations.length);

  @override
  String toString() => '$reservations $amounts $settlement swap=$swap';
}

bool mapEquals<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

Future<_State> _state(PickWindow w) async {
  final run = await w.stored();
  return _State(
    Map.of(run.reservations),
    {
      for (final item in w.harness.cook.inventory.items)
        item.id: item.currentAmount,
    },
    run.lineOf('l')!.settlement,
    run.swapOf('l'),
  );
}

/// The ways to close a sheet: name and what the user does.
final _closings = <String, Future<void> Function(WidgetTester)>{
  'the back gesture': (tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  },
  'a tap beside it': (tester) async {
    await tester.tapAt(const Offset(180, 10));
    await tester.pumpAndSettle();
  },
  'pulling it down': (tester) async {
    await tester.drag(find.text(_asked), const Offset(0, 1500));
    await tester.pumpAndSettle();
  },
};

Future<PickWindow> _openAsked(
  WidgetTester tester, {
  required String answer,
  List<InventoryItem>? stock,
  String pickId = 'zw',
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine(_line),
    stock:
        stock ??
        [
          macroFood('zw', 'Zwiebel rot', 500),
          macroFood('sch', 'Schalotten', 250),
        ],
  );
  await w.tapCard(answer);
  await w.tap(w.pickRow(pickId));
  expect(w.screen, contains(_asked), reason: 'The sheet should have opened.');
  return w;
}

void main() {
  for (final (answer, pickId) in [('Hab ich', 'zw'), ('Austauschen', 'sch')]) {
    for (final MapEntry(key: how, value: close) in _closings.entries) {
      testWidgets('K18: "$answer", pick, then $how: nothing is stored, the '
          'line is as before the pick', (tester) async {
        final w = await PickWindow.open(
          tester,
          run: oneLine(_line),
          stock: [
            macroFood('zw', 'Zwiebel rot', 500),
            macroFood('sch', 'Schalotten', 250),
          ],
        );
        final before = await _state(w);
        await w.tapCard(answer);
        await w.tap(w.pickRow(pickId));
        expect(w.screen, contains(_asked));

        await close(tester);
        await w.harness.idle(tester);

        expect(w.screen, isNot(contains(_asked)));
        expect(await _state(w), before);
        expect((await w.stored()).reservations, isEmpty);
        expect(w.flat(w.row('l')), isNot(contains('Schalotten')));
        expect(w.flat(w.row('l')), contains('Zwiebel'));
      });
    }
  }

  testWidgets('K18: "Andere Menge", then the keypad closed by the back '
      'gesture: nothing is stored', (tester) async {
    final w = await _openAsked(tester, answer: 'Hab ich');
    final before = await _state(w);
    await w.tap(find.text('Andere Menge'));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await w.harness.idle(tester);
    // Back to "Wie viel nimmst du?" or out of the flow: both store nothing.
    expect(await _state(w), before);
    if (w.screen.contains(_asked)) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await w.harness.idle(tester);
    }

    expect(w.screen, isNot(contains(_asked)));
    expect(await _state(w), before);
    expect((await w.stored()).reservations, isEmpty);
  });

  testWidgets('K18: "Andere Menge", then the keypad closed by a tap beside '
      'it: nothing is stored', (tester) async {
    final w = await _openAsked(tester, answer: 'Hab ich');
    final before = await _state(w);
    await w.tap(find.text('Andere Menge'));

    await tester.tapAt(const Offset(180, 10));
    await tester.pumpAndSettle();
    await w.harness.idle(tester);

    expect(await _state(w), before);
    expect((await w.stored()).reservations, isEmpty);
  });

  testWidgets('K18: "Beim Kochen wiegen" stays a real answer: the food is '
      "the line's pick, with no weight", (tester) async {
    final w = await _openAsked(tester, answer: 'Hab ich');

    await w.tap(find.text('Beim Kochen wiegen'));

    final run = await w.stored();
    expect(run.reservations.keys, ['zw']);
    expect(run.lineOf('l')!.settlement, isNot(isA<LineOpen>()));
    expect(w.screen, isNot(contains(_asked)));
  });

  testWidgets('K18: a new food from the search, then closing "Wie viel '
      'nimmst du?" by the back gesture: no food in the Vorrat, the line is '
      'as before', (tester) async {
    final w = await PickWindow.open(
      tester,
      run: oneLine(_spoons),
      seams: const PickSeams(plainFoods: [_mayo]),
    );
    final before = await _state(w);
    await w.tapCard('Hab ich');
    await w.tap(pickPlain('mayo'));
    expect(w.screen, contains(_asked), reason: 'The sheet should open.');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await w.harness.idle(tester);

    expect(w.screen, isNot(contains(_asked)));
    expect(w.harness.cook.inventory.items, isEmpty);
    expect(await _state(w), before);
  });

  for (final MapEntry(key: how, value: close) in _closings.entries) {
    if (how == 'the back gesture') continue;
    testWidgets('K18: a new food from the search, then $how: no food in the '
        'Vorrat, the line is as before', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: oneLine(_spoons),
        seams: const PickSeams(plainFoods: [_mayo]),
      );
      final before = await _state(w);
      await w.tapCard('Hab ich');
      await w.tap(pickPlain('mayo'));
      expect(w.screen, contains(_asked), reason: 'The sheet should open.');

      await close(tester);
      await w.harness.idle(tester);

      expect(w.harness.cook.inventory.items, isEmpty);
      expect(await _state(w), before);
    });
  }
}
