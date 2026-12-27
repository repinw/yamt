// RP12 (counting): how a cooking of several meals or a meal in pieces counts
// for plans. Six plans (Thursday to Tuesday) are made after the cooking; how
// many of them are linked is the count "left". Today is Wednesday 2026-12-23.
import 'package:flutter_test/flutter_test.dart';

import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

// Nudeln 1.800 kcal and Soße 1.000 kcal, 4 portions each, cooked for 4.
Pot _nudeln(int left) => Pot('nudeln', 4, 1800, left: left);
Pot _sosse(int left) => Pot('sosse', 4, 1000, left: left);

// Frikadellen, 12 pieces, 2.400 kcal, cooked for 4.
Pot _frikadellen(int left) =>
    Pot('frikadellen', 12, 2400, inPieces: true, left: left);

Future<(PlanWorld, List<PlanRow>)> _counted(
  WidgetTester tester,
  List<Pot> pots,
) async {
  final world = await PlanWorld.open(tester);
  await world.start(tester);
  await world.cook(tester, pots: pots);
  final ids = await world.planOnPage(tester, [24, 25, 26, 27, 28, 29]);
  return (world, [for (final id in ids) await world.plan(id)]);
}

void main() {
  const rows = <(String, List<Pot>, int)>[
    (
      'Nudeln and Soße all left',
      [Pot('nudeln', 4, 1800), Pot('sosse', 4, 1000)],
      4,
    ),
    (
      'half of the kcal left',
      [Pot('nudeln', 4, 1800, left: 2), Pot('sosse', 4, 1000, left: 2)],
      2,
    ),
    (
      'only Soße (1.000 kcal) left',
      [Pot('nudeln', 4, 1800, left: 0), Pot('sosse', 4, 1000)],
      1,
    ),
    (
      'Frikadellen, 12 pieces left',
      [Pot('frikadellen', 12, 2400, inPieces: true)],
      4,
    ),
    (
      'Frikadellen, 5 pieces (1.000 kcal)',
      [Pot('frikadellen', 12, 2400, inPieces: true, left: 5)],
      1,
    ),
    (
      'Frikadellen, 1 piece: at least 1',
      [Pot('frikadellen', 12, 2400, inPieces: true, left: 1)],
      1,
    ),
    (
      'Frikadellen, nothing left',
      [Pot('frikadellen', 12, 2400, inPieces: true, left: 0)],
      0,
    ),
  ];

  for (final (label, pots, linked) in rows) {
    testWidgets('RP12: $label counts as $linked left', (tester) async {
      final (_, plans) = await _counted(tester, pots);

      expect(plans.where((plan) => plan.linkedMealId != null).length, linked);
    });
  }

  testWidgets('RP12: a linked plan of Nudeln and Soße shows 700 kcal', (
    tester,
  ) async {
    final (_, plans) = await _counted(tester, [_nudeln(4), _sosse(4)]);

    expect(plans.first.kcal, 700);
    expect(plans.first.linkedMealId, isNotNull);
  });

  testWidgets('RP12: a linked plan of the Frikadellen shows 600 kcal', (
    tester,
  ) async {
    final (_, plans) = await _counted(tester, [_frikadellen(12)]);

    expect(plans.first.kcal, 600);
  });
}
