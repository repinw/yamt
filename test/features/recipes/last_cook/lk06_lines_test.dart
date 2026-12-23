// LK6: the lines of the last cooking are kept (corrected 2026-12-23: an
// assigned line is "taken", weighed or not; "zählt nicht mit" is "not
// weighed"; any other ignored line is "left out").
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import 'last_cook_harness.dart';

void main() {
  test(
    'LK6: text, position, changed amount, food, and state of every line',
    () async {
      final h = await LastCookHarness.open();
      final run = cookRunWith(
        recipeRun(
          lines: [
            textLine(
              'l1',
              '200 g Linsen',
              amount: 200,
              unit: _gram,
              settlement: LineAssigned(const [
                ItemTake(itemId: 'i-linsen', amount: 250),
              ]),
              weighed: 250,
            ),
            textLine(
              'l2',
              '1 Zwiebel',
              amount: 1,
              unit: _piece,
              settlement: LineAssigned(const [
                ItemTake(itemId: 'i-zwiebel', amount: 80),
              ]),
            ),
            textLine('l3', '1 TL Salz', settlement: const LineIgnored()),
            textLine('l4', '1 TL Kümmel', settlement: const LineIgnored()),
            textLine(
              'l5',
              '1 Karotte',
              origin: CookLineOrigin.added,
              amount: 1,
              unit: _piece,
              settlement: LineAssigned(const [
                ItemTake(itemId: 'i-karotte', amount: 60),
              ]),
              weighed: 60,
            ),
          ],
        ),
        notWeighed: const {'l3'},
      );
      final meal = cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [
          Food('i-linsen', 'Rote Linsen', kcal: 800),
          Food('i-zwiebel', 'Zwiebeln', kcal: 30),
          Food('i-karotte', 'Karotten', kcal: 25),
        ],
      );

      await h.record(run, [meal]);

      final last = (await h.own('linsensuppe'))!;
      expect(keptLines(last), [
        (
          text: '200 g Linsen',
          index: 1,
          amount: 250,
          unit: 'gram',
          food: 'Rote Linsen',
          state: 'taken',
        ),
        (
          text: '1 Zwiebel',
          index: 2,
          amount: null,
          unit: null,
          food: 'Zwiebeln',
          state: 'taken',
        ),
        (
          text: '1 TL Salz',
          index: 3,
          amount: null,
          unit: null,
          food: null,
          state: 'notWeighed',
        ),
        (
          text: '1 TL Kümmel',
          index: 4,
          amount: null,
          unit: null,
          food: null,
          state: 'omitted',
        ),
        (
          text: '1 Karotte',
          index: null,
          amount: 60,
          unit: 'gram',
          food: 'Karotten',
          state: 'taken',
        ),
      ]);
    },
  );

  test('LK6: an added line that is "not weighed" is kept, without an '
      'index', () async {
    final h = await LastCookHarness.open();
    final run = cookRunWith(
      recipeRun(
        lines: [
          textLine('l1', '200 g Linsen'),
          textLine(
            'l2',
            'eine Prise Pfeffer',
            origin: CookLineOrigin.added,
            settlement: const LineIgnored(),
          ),
        ],
      ),
      notWeighed: const {'l2'},
    );

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [Food('i-1', 'X', kcal: 8)],
      ),
    ]);

    final kept = keptLines((await h.own('linsensuppe'))!);
    expect(kept.map((line) => line.text), contains('eine Prise Pfeffer'));
    final pepper = kept.singleWhere((l) => l.text == 'eine Prise Pfeffer');
    expect(pepper.index, isNull);
    expect(pepper.state, 'notWeighed');
    expect(pepper.food, isNull);
  });

  test('LK6: no line keeps which Vorrat item it came from', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun(
      lines: [
        textLine(
          'l1',
          '200 g Linsen',
          amount: 200,
          unit: _gram,
          settlement: LineAssigned(const [
            ItemTake(itemId: 'i-linsen-secret', amount: 250),
          ]),
          weighed: 250,
        ),
      ],
    );

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [Food('i-linsen-secret', 'Rote Linsen', kcal: 800)],
      ),
    ]);

    final last = (await h.own('linsensuppe'))!;
    expect(jsonEncode(last.toJson()), isNot(contains('i-linsen-secret')));
  });

  test(
    'LK6: an unchanged amount keeps no amount, a changed one keeps it',
    () async {
      final h = await LastCookHarness.open();
      final run = recipeRun(
        lines: [
          textLine(
            'l1',
            '200 g Linsen',
            amount: 200,
            unit: _gram,
            settlement: LineAssigned(const [
              ItemTake(itemId: 'i-1', amount: 200),
            ]),
            weighed: 200,
          ),
        ],
      );

      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 4,
          foods: const [Food('i-1', 'Linsen', kcal: 800)],
        ),
      ]);

      final line = keptLines((await h.own('linsensuppe'))!).single;
      expect(line.amount, isNull, reason: 'taken as written: unchanged');
      expect(line.food, 'Linsen');
      expect(line.state, 'taken');
    },
  );

  test('LK6: the lines survive storing and reading', () async {
    final h = await LastCookHarness.open();
    final run = cookRunWith(
      recipeRun(
        lines: [textLine('l3', '1 TL Kümmel', settlement: const LineIgnored())],
      ),
    );
    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [Food('i-1', 'X', kcal: 8)],
      ),
    ]);

    final read = (await h.all()).single;

    expect(keptLines(read).single.state, 'omitted');
  });
}

const TemplateIngredientUnit _gram = TemplateIngredientUnit.gram;
const TemplateIngredientUnit _piece = TemplateIngredientUnit.piece;
