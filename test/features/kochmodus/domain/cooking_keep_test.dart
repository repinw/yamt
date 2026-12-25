// P33, P34, P37: what a finished cooking can be kept as (`cookingKeep`): the
// two gates that give no card, the content of the new Fassung, the Original's
// line of each of its lines, and when the AI is asked for the steps.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/domain/cooking_keep.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../acceptance/kochen_harness.dart';
import '../acceptance/p33_harness.dart';
import '../acceptance/version_cooking_harness.dart' show cookVersion;
import '../presentation/kochmodus_cooking_harness.dart';

CookingKeep? _keep(
  CookRun run, {
  RecipeVersion? version,
  PreparedMeal? recipe,
}) => cookingKeep(
  run: run,
  recipe: recipe ?? kochenRecipe(),
  version: version,
  last: null,
);

CookRun _withSahne(CookRun run) => run.addLine(
  cookedLine(
    'a1',
    '50 g Sahne',
    settlement: LineAssigned(const [ItemTake(itemId: 'cream', amount: 50)]),
  ),
);

void main() {
  group('the two gates: no card', () {
    test('P34: nothing counts as a change: no card', () {
      expect(_keep(endRun()), isNull);
      expect(_keep(endRun(change: (r) => r.weigh(lineId(hack), 503))), isNull);
      expect(_keep(endRun(portions: 6)), isNull);
    });

    test('P34: the cooking changes the Fassung it started with, but equals '
        'the Original: no card (F12)', () {
      // "Ohne Kümmel" is the Original without Kümmel; the cooking brings
      // Kümmel back.
      final lines = [...kochenLines]..removeAt(kuemmel);
      final version = cookVersion(
        id: 'v-ohne',
        name: 'Ohne Kümmel',
        portions: 4,
        ingredients: lines,
        originals: lines,
        steps: kochenSteps,
      );
      final run = endRun(
        lines: lines,
        versionId: 'v-ohne',
        originals: lines,
        change: (r) => r.addLine(
          cookedLine(
            'a1',
            '1 TL Kümmel',
            settlement: LineAssigned(const [
              ItemTake(itemId: 'kuemmel', amount: 5),
            ]),
          ),
        ),
      );

      expect(_keep(run, version: version), isNull);
    });
  });

  group('P37: the content of the new Fassung', () {
    test('Hack 400 g, Kümmel left out: the base with the changes, at the '
        "cooked portions, with the base's steps", () {
      final keep = _keep(changedRun())!;

      expect(keep.content.portions, 4);
      expect(keep.content.ingredients, [
        for (final (i, line) in kochenLines.indexed)
          if (i == hack) '400 g Hack' else if (i != kuemmel) line,
      ]);
      expect(keep.content.steps, kochenSteps);
      expect(keep.changes, isNotEmpty);
      expect(keep.difference.parts, isNotEmpty);
    });

    test("P37: the Original's line of each line, null for an added one", () {
      final keep = _keep(
        endRun(change: (r) => _withSahne(r.weigh(lineId(hack), 400))),
      )!;

      final ingredients = keep.content.ingredients;
      expect(ingredients.last, '50 g Sahne');
      expect(keep.content.originals, hasLength(ingredients.length));
      expect(keep.content.originals.last, isNull);
      expect(keep.content.originals[hack], '500 g Hack');
      expect(keep.content.originals[reis], '240 g Reis');
    });

    test('P37: the AI is never asked for its estimate', () {
      for (final change in <CookRun Function(CookRun)>[
        (r) => r.weigh(lineId(hack), 400),
        _withSahne,
        (r) => r.withSwap(lineId(spitzkohl), 'Chinakohl'),
      ]) {
        expect(_keep(endRun(change: change))!.content.needsEstimate, isFalse);
      }
    });

    test('Z7: the step assignment is asked only when a food was swapped or '
        'added, not for amounts or a line left out', () {
      bool assigns(CookRun Function(CookRun) change) =>
          _keep(endRun(change: change))!.content.needsAssignment;

      expect(assigns((r) => r.weigh(lineId(hack), 400)), isFalse);
      expect(
        assigns((r) => r.settle(lineId(kuemmel), const LineIgnored())),
        isFalse,
      );
      expect(assigns(_withSahne), isTrue);
      expect(
        assigns((r) => r.withSwap(lineId(spitzkohl), 'Chinakohl')),
        isTrue,
      );
    });
  });

  group('P33: lines the recipe itself leaves out', () {
    // The Original leaves "1 TL Kümmel" out before cooking; the cooking keeps
    // it out.
    PreparedMeal recipe() => kochenRecipe().copyWith(
      ignoredRecipeIngredients: const ['1 TL Kümmel'],
    );

    CookRun cooked([CookRun Function(CookRun)? change]) => endRun(
      change: (r) {
        final out = r.settle(lineId(kuemmel), const LineIgnored());
        return change == null ? out : change(out);
      },
    );

    test('a line the base leaves out and the cooking leaves out is no '
        'change: no card', () {
      expect(_keep(cooked(), recipe: recipe()), isNull);
    });

    test('with another change it stays out of the new Fassung and out of '
        'the card line', () {
      final keep = _keep(
        cooked((r) => r.weigh(lineId(hack), 400)),
        recipe: recipe(),
      )!;

      expect(keep.content.ignoredIngredients, ['1 TL Kümmel']);
      expect(keep.content.ingredients, contains('400 g Hack'));
      expect(keep.changes.whereType<RecipeFoodRemoved>(), isEmpty);
    });
  });
}
