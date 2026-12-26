import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'p13_pick_harness.dart' show PickSeams, pickOwn, pickSearchOverrides;
import 'recipe_step_acceptance_harness.dart';

// K51: "nein" takes a said weight on a left-out line or one that did not
// count back, and a said text with two weights asks twice, one after the
// other.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    // The window "Welches nimmst du?" needs the fakes of the search. The
    // estimate of "Nicht wiegen" fails here (P43), so such a line stays as
    // stored before the estimate: left out and marked.
    harness = await KochmodusCookingHarness.open()
      ..extraOverrides = pickSearchOverrides(
        const PickSeams(estimateFails: true),
      );
  });

  final stock = <InventoryItem>[
    stockItem('salt', 500).copyWith(name: 'Salz'),
    stockItem('meersalz', 500).copyWith(name: 'Meersalz'),
    stockItem('kuemmel', 500).copyWith(name: 'Kümmel'),
  ];

  Future<void> open(
    WidgetTester tester, {
    required List<String> lines,
    required List<String> foods,
    required List<LineSettlement> settlements,
  }) => openLines(
    tester,
    harness,
    lines: lines,
    foods: foods,
    settlements: settlements,
    stock: stock,
  );

  Future<void> say(WidgetTester tester, String text) async {
    await tapText(tester, harness, 'Sprechen');
    harness.voice.say(text);
    await harness.idle(tester);
  }

  final question = find.byKey(pickWindowKey);

  Future<void> pick(WidgetTester tester, String itemId) async {
    await tester.tap(pickOwn(itemId));
    await harness.idle(tester);
  }

  Future<CookRunLine> line(WidgetTester tester, String id) async =>
      (await stored(tester, harness)).lineOf(id)!;

  testWidgets('K51: "nein" after a pick takes a weight on a left-out line '
      'back: it is left out again, no new line', (tester) async {
    await open(
      tester,
      lines: const ['1 TL Kümmel'],
      foods: const ['Kümmel'],
      settlements: const [LineIgnored()],
    );
    await say(tester, '3 g Kümmel');
    await pick(tester, 'kuemmel');
    expect((await line(tester, 'line-0')).settlement, isA<LineAssigned>());

    await say(tester, 'nein');

    expect((await line(tester, 'line-0')).settlement, isA<LineIgnored>());
    expect((await stored(tester, harness)).lines, hasLength(1));
  });

  testWidgets('K51: "nein" after a pick takes a weight on a line that did '
      'not count back: "nicht gewogen" again', (tester) async {
    await open(
      tester,
      lines: const ['1 Prise Salz'],
      foods: const ['Salz'],
      settlements: const [LineIgnored()],
    );
    await say(tester, '5 g Salz');
    await pick(tester, 'salt');
    expect((await line(tester, 'line-0')).settlement, isA<LineAssigned>());

    await say(tester, 'nein');

    expect((await line(tester, 'line-0')).settlement, isA<LineIgnored>());
    expect(
      joined(tester, find.byKey(tileKey('line-0'))),
      contains('nicht gewogen'),
    );
    expect((await stored(tester, harness)).lines, hasLength(1));
  });

  testWidgets('K51: "nein" after the remembered item takes the weight back: '
      '"Nicht wiegen" again', (tester) async {
    await open(
      tester,
      lines: const ['1 Prise Salz'],
      foods: const ['Salz'],
      settlements: [
        assigned({'meersalz': 1}),
      ],
    );
    await tester.tap(find.byKey(tileKey('line-0')));
    await harness.idle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Nicht wiegen'),
      ),
    );
    await harness.idle(tester);
    await say(tester, '5 g Salz');
    expect(question, findsNothing);
    expect((await line(tester, 'line-0')).settlement, isA<LineAssigned>());

    await say(tester, 'nein');

    final run = await stored(tester, harness);
    // P28 (2026-12-26, "abziehen"): "Nicht wiegen" keeps the pick.
    expect(run.lineOf('line-0')!.settlement, isA<LineAssigned>());
    expect(run.isNotWeighed('line-0'), isTrue);
    expect(
      joined(tester, find.byKey(tileKey('line-0'))),
      contains('nicht gewogen'),
    );
  });

  testWidgets('K51: "5 g Salz und 3 g Kümmel" asks twice, one after the '
      'other, and each pick settles its own line', (tester) async {
    await open(
      tester,
      lines: const ['1 Prise Salz', '1 TL Kümmel'],
      foods: const ['Salz', 'Kümmel'],
      settlements: const [LineIgnored(), LineIgnored()],
    );

    await say(tester, '5 g Salz und 3 g Kümmel');
    expect(question, findsOneWidget);
    await pick(tester, 'salt');
    expect(question, findsOneWidget, reason: 'the second question follows');
    await pick(tester, 'kuemmel');

    final run = await stored(tester, harness);
    int? taken(String id, String item) {
      final settlement = run.lineOf(id)!.settlement;
      if (settlement is! LineAssigned) return null;
      return settlement.takes
          .where((take) => take.itemId == item)
          .map((take) => take.amount)
          .firstOrNull;
    }

    expect(taken('line-0', 'salt'), 5);
    expect(taken('line-1', 'kuemmel'), 3);
    expect(run.lines, hasLength(2));
  });
}
