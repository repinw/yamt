import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_fixtures.dart';
import 'p43_harness.dart';
import 'vorbereiten_harness.dart';

// P43 (changed 2026-12-25, phone test): "Nicht wiegen" on a line without an
// amount of its own for which the page shows a suggestion ("≈ 3 g Salz", K17)
// estimates exactly that amount: the plain food first, else the AI, never a
// whole portion; offline it stays unknown. A line with no suggestion gets what
// "Mit KI schätzen" gives it (P19).

const _threeGrams = CookRoughWeight(
  amount: 3,
  unit: TemplateIngredientUnit.gram,
);

CookRunLine _salt() => textLine('s', 'Salz', roughWeight: _threeGrams);

int _taken(CookRunLine line) =>
    (line.settlement as LineAssigned).takes.single.amount;

void main() {
  testWidgets('P43: "≈ 3 g Salz", the plain food Salz is known: it takes '
      'exactly 3 g, "nicht gewogen" with the amount not twice', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([_salt(), textLine('k', '200 g Karotten')]),
      plainFoods: const [PlainFood('salz', 'Salz')],
    );

    await e.tapOnCard('Nicht wiegen');

    final run = await e.stored();
    final line = run.lineOf('s')!;
    expect(line.settlement, isA<LineAssigned>());
    expect(_taken(line), 3);
    expect(run.isNotWeighed('s'), isTrue);
    expect(e.queries.estimates, isEmpty, reason: 'the plain food comes first');
    final texts = e.textsOf(e.row('s'));
    expect(e.flat(e.row('s')), isNot(contains('nicht gewogen · ≈')));
    expect(e.flat(e.row('s')), contains('≈ 3 g Salz'));
    expect(texts, contains('nicht gewogen'));
  });

  testWidgets('P43: "≈ 3 g Salz", no plain food known: the AI is asked and '
      'the line takes exactly 3 g', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([_salt(), textLine('k', '200 g Karotten')]),
    );

    await e.tapOnCard('Nicht wiegen');

    final run = await e.stored();
    final line = run.lineOf('s')!;
    expect(e.queries.estimates, hasLength(1));
    expect(e.queries.estimates.single, contains('Salz'));
    expect(line.settlement, isA<LineAssigned>());
    expect(_taken(line), 3);
    expect(run.isNotWeighed('s'), isTrue);
    expect(e.flat(e.row('s')), isNot(contains('nicht gewogen · ≈')));
    expect(e.flat(e.row('s')), contains('≈ 3 g Salz'));
  });

  testWidgets('P43: "≈ 3 g Salz", offline: unknown, the row reads "≈ 3 g '
      'Salz" and "nicht gewogen"', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([_salt(), textLine('k', '200 g Karotten')]),
      offline: true,
    );

    await e.tapOnCard('Nicht wiegen');
    await e.waitAWhile();

    final run = await e.stored();
    expect(run.lineOf('s')!.settlement, const LineIgnored());
    expect(run.isNotWeighed('s'), isTrue);
    expect(e.flat(e.row('s')), contains('≈ 3 g Salz'));
    expect(e.textsOf(e.row('s')), contains('nicht gewogen'));
  });

  testWidgets('P43: "Salz und Pfeffer" without a suggestion: the row reads '
      '"Salz und Pfeffer" and "nicht gewogen"', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([
        textLine('s', 'Salz und Pfeffer'),
        textLine('k', '200 g Karotten'),
      ]),
    );

    await e.tapOnCard('Nicht wiegen');

    expect(e.flat(e.row('s')), contains('Salz und Pfeffer'));
    expect(e.textsOf(e.row('s')), saysStateRow);
    expect(e.flat(e.row('s')), isNot(contains('≈ 3 g')));
  });
}
