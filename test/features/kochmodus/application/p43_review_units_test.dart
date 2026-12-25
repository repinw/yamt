import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_finish_meals.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_take_ask.dart';
import 'package:yamt/features/kochmodus/domain/cook_pot_split.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_texts.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../acceptance/kochen_harness.dart' show pan;
import '../kochmodus_fixtures.dart';

// P43, P19: the amount the page suggests for a line without one follows the
// portions like any other estimate; what the cook set stays; a food made for
// the line is taken unasked; each pot knows its own lines.

const _three = RecipeLineWeight(
  amount: 3,
  unit: RecipeLineWeightUnit.gram,
  source: RecipeLineWeightSource.ai,
);

// "Salz" of a recipe for 2 portions, cooked for [portions].
CookRun _salt({
  int portions = 2,
  int? amount,
  CookLineOrigin origin = CookLineOrigin.recipe,
  List<String> added = const [],
  bool notWeighed = true,
  String text = 'Salz',
}) {
  final run = buildCookRun(
    portions: portions,
    basePortions: 2,
    lines: [
      textLine(
        's',
        text,
        origin: origin,
        amount: amount,
        settlement: assigned({'est': 3}),
        addedItemIds: added,
      ),
    ],
  );
  return notWeighed ? run.withEstimateNotWeighed('s') : run;
}

InventoryItem _estimate() =>
    stockItem('est', 3).copyWith(aiEstimated: true, neverStocked: true);

void main() {
  group('cookSuggestedNeed', () {
    test('P43: the weight of the recipe follows the portions, and back', () {
      expect(
        cookSuggestedNeed(_salt(), _salt().lines.single, _three)?.amount,
        3,
      );
      for (final (portions, grams) in [(4, 6), (6, 9), (2, 3), (1, 2)]) {
        final run = _salt(portions: portions);
        expect(
          cookSuggestedNeed(run, run.lines.single, _three)?.amount,
          grams,
          reason: '$portions portions',
        );
      }
    });

    test('P43: 2 → 3 → 2 portions give 3 g again, no drift', () {
      final amounts = [
        for (final portions in [2, 3, 2])
          cookSuggestedNeed(
            _salt(portions: portions),
            _salt(portions: portions).lines.single,
            _three,
          )?.amount,
      ];

      expect(amounts.first, 3);
      expect(amounts.last, 3);
    });

    test('P43: milliliters stay milliliters; the amount is at least 1', () {
      const ml = RecipeLineWeight(
        amount: 1,
        unit: RecipeLineWeightUnit.milliliter,
        source: RecipeLineWeightSource.ai,
      );
      final run = _salt(portions: 1);

      final need = cookSuggestedNeed(run, run.lines.single, ml);

      expect(need?.unit, TemplateIngredientUnit.milliliter);
      expect(need?.amount, 1);
    });

    test('P43: a line without a suggestion has none', () {
      expect(cookSuggestedNeed(_salt(), _salt().lines.single, null), isNull);
    });

    test('P43: an amount the cook set stays: no suggestion', () {
      final run = _salt(portions: 4, amount: 5);

      expect(cookSuggestedNeed(run, run.lines.single, _three), isNull);
    });

    test('P43: a line the cook added has none', () {
      final run = _salt(origin: CookLineOrigin.added);

      expect(cookSuggestedNeed(run, run.lines.single, _three), isNull);
    });
  });

  group('cookNeedOfEstimate', () {
    TemplateIngredientRequirement? need(
      CookRun run, {
      TemplateIngredientRequirement? own,
      List<InventoryItem>? items,
      RecipeLineWeight? weight = _three,
    }) => cookNeedOfEstimate(
      run,
      run.lines.single,
      own,
      items ?? [_estimate()],
      weight,
    );

    test('P43: a "nicht gewogen" line on its estimated food takes the '
        'suggestion of the portions', () {
      final run = _salt(portions: 4, added: const ['est']);

      expect(need(run)?.amount, 6);
    });

    test('P43: an own need stays as it is', () {
      final run = _salt(portions: 4, added: const ['est']);
      const own = TemplateIngredientRequirement(
        amount: 5,
        unit: TemplateIngredientUnit.gram,
        name: 'Salz',
      );

      expect(need(run, own: own), same(own));
    });

    test('P43: a line with a real food (not estimated, in the Vorrat) is not '
        'touched', () {
      final run = _salt(portions: 4, added: const ['real']);
      final real = stockItem('real', 500);

      expect(need(run, items: [real]), isNull);
    });

    test('P43: a line that is weighed, or not "nicht gewogen", is not '
        'touched', () {
      final run = _salt(portions: 4, added: const ['est'], notWeighed: false);

      expect(need(run), isNull);
    });

    test('P43: no suggestion: nothing to take', () {
      final run = _salt(portions: 4, added: const ['est']);

      expect(need(run, weight: null), isNull);
    });

    test('P43: two foods on the line: not touched', () {
      final run = _salt(portions: 4, added: const ['est']);

      expect(need(run, items: [_estimate(), stockItem('x', 5)]), isNull);
    });
  });

  group('cookTakeUnasked', () {
    const need = TemplateIngredientRequirement(
      amount: 3,
      unit: TemplateIngredientUnit.gram,
      name: 'Salz',
    );

    test('P19: a food made for the line is taken with its need, unasked', () {
      final line = _salt().lines.single;

      final result = cookTakeUnasked(
        line: line,
        need: need,
        item: _estimate(),
        there: 40,
      );

      expect(result, isNotNull);
      expect(result!.whole, isNull);
    });

    test('P19: without a need it takes all it holds', () {
      final result = cookTakeUnasked(
        line: _salt().lines.single,
        need: null,
        item: _estimate(),
        there: 40,
      );

      expect(result?.whole, 40);
    });

    test('P19: a real food of the Vorrat is asked about', () {
      expect(
        cookTakeUnasked(
          line: _salt().lines.single,
          need: need,
          item: stockItem('real', 500),
          there: 500,
        ),
        isNull,
      );
    });

    test('P19: a line the cook weighed is asked about', () {
      final line = textLine('s', 'Salz', weighed: 3);

      expect(
        cookTakeUnasked(line: line, need: need, item: _estimate(), there: 40),
        isNull,
      );
    });
  });

  group('cookPotIdOf', () {
    final two = CookPotsChosen(
      pots: const [
        pan,
        CookPot(
          id: 'pot2',
          name: 'Topf',
          emptyWeight: 500,
          imageStoragePath: null,
        ),
      ],
      inCans: false,
    );

    test('P43: no pots chosen: no pot', () {
      expect(cookPotIdOf(textLine('a', 'Salz'), null), isNull);
    });

    test('P43: counted: the counted meal', () {
      expect(
        cookPotIdOf(textLine('a', 'Salz'), const CookCounted()),
        countedMealPotId,
      );
    });

    test('P43: two pots: the line goes to its pot; an unknown or missing '
        'pot gives the first', () {
      expect(cookPotIdOf(textLine('a', 'Salz', potId: 'pot2'), two), 'pot2');
      expect(cookPotIdOf(textLine('a', 'Salz', potId: 'gone'), two), 'pan');
      expect(cookPotIdOf(textLine('a', 'Salz'), two), 'pan');
    });
  });

  group('kochmodusUnknownNote with potId', () {
    final l10n = lookupAppLocalizations(const Locale('de'));
    final pots = CookPotsChosen(
      pots: const [
        pan,
        CookPot(
          id: 'pot2',
          name: 'Topf',
          emptyWeight: 500,
          imageStoragePath: null,
        ),
        CookPot(
          id: 'pot3',
          name: 'Schale',
          emptyWeight: 300,
          imageStoragePath: null,
        ),
      ],
      inCans: false,
    );

    // Salz (pan) and Paprikapulver (pot3) unknown; Reis (pot2) known.
    final view = buildKochmodusView(
      run:
          buildCookRun(
                pots: pots,
                lines: [
                  textLine('l0', 'Salz', potId: 'pan'),
                  textLine(
                    'l1',
                    'Reis',
                    potId: 'pot2',
                    settlement: assigned({'r': 100}),
                  ),
                  textLine('l2', 'Paprikapulver', potId: 'pot3'),
                ],
              )
              .settle('l0', const LineIgnored())
              .withNotWeighed('l0')
              .settle('l2', const LineIgnored())
              .withNotWeighed('l2'),
      saved: true,
      ended: false,
      busy: false,
      reopened: false,
      finished: null,
      tab: null,
      items: [stockItem('r', 500)],
      otherReservations: const {},
      utensils: const [],
      parser: const TemplateIngredientParser(),
    );

    test('P43: a pot with an unknown line names it', () {
      expect(
        kochmodusUnknownNote(l10n, view, kcal: 100, potId: 'pan'),
        'Salz: Nährwerte fehlen',
      );
    });

    test('P43: a pot whose lines are all known has no note', () {
      expect(
        kochmodusUnknownNote(l10n, view, kcal: 100, potId: 'pot2'),
        isNull,
      );
    });

    test('P43: a pot without any values says the general note', () {
      expect(
        kochmodusUnknownNote(l10n, view, kcal: 0, potId: 'pot3'),
        'Wir konnten die Nährwerte noch nicht schätzen.',
      );
    });

    test('P43: without a pot the whole cooking is meant', () {
      final note = kochmodusUnknownNote(l10n, view, kcal: 100);

      expect(note, contains('Salz: Nährwerte fehlen'));
      expect(note, contains('Paprikapulver: Nährwerte fehlen'));
    });
  });

  group('kochmodusMealIsApproximate', () {
    const pot2 = CookPot(
      id: 'pot2',
      name: 'Topf',
      emptyWeight: 500,
      imageStoragePath: null,
    );

    KochmodusView viewOf(CookPotChoice? pots, List<CookRunLine> lines) =>
        buildKochmodusView(
          run: buildCookRun(
            pots: pots,
            lines: lines,
          ).settle('salt', const LineIgnored()).withNotWeighed('salt'),
          saved: true,
          ended: false,
          busy: false,
          reopened: false,
          finished: null,
          tab: null,
          items: [stockItem('r', 500)],
          otherReservations: const {},
          utensils: const [],
          parser: const TemplateIngredientParser(),
        );

    final twoPots = CookPotsChosen(pots: const [pan, pot2], inCans: false);

    test('K72: only the pot with the "nicht gewogen" line is approximate', () {
      final view = viewOf(twoPots, [
        textLine('salt', 'Salz', potId: 'pan'),
        textLine(
          'rice',
          '150 g Reis',
          potId: 'pot2',
          settlement: assigned({'r': 150}),
        ),
      ]);

      expect(kochmodusMealIsApproximate(view, 'pan'), isTrue);
      expect(kochmodusMealIsApproximate(view, 'pot2'), isFalse);
    });

    test('K72: a line of an unknown pot belongs to the first pot', () {
      final view = viewOf(twoPots, [
        textLine('salt', 'Salz', potId: 'gone'),
        textLine(
          'rice',
          '150 g Reis',
          potId: 'pot2',
          settlement: assigned({'r': 150}),
        ),
      ]);

      expect(kochmodusMealIsApproximate(view, 'pan'), isTrue);
      expect(kochmodusMealIsApproximate(view, 'pot2'), isFalse);
    });

    test('K72: with one pot, or counted, every line counts for the meal', () {
      final lines = [textLine('salt', 'Salz')];

      expect(
        kochmodusMealIsApproximate(
          viewOf(CookPotsChosen(pots: const [pan], inCans: false), lines),
          'pan',
        ),
        isTrue,
      );
      expect(
        kochmodusMealIsApproximate(
          viewOf(const CookCounted(), lines),
          countedMealPotId,
        ),
        isTrue,
      );
    });

    test('K72: nothing estimated: not approximate', () {
      final view = viewOf(twoPots, [
        textLine(
          'rice',
          '150 g Reis',
          potId: 'pan',
          settlement: assigned({'r': 150}),
        ),
        textLine('salt', 'Salz', potId: 'pot2'),
      ]);

      expect(kochmodusMealIsApproximate(view, 'pan'), isFalse);
      expect(kochmodusMealIsApproximate(view, 'pot2'), isTrue);
    });
  });

  group('cookMealId', () {
    test('P43: the id is the cooking id and the pot, so two pots differ', () {
      final run = buildCookRun();

      expect(cookMealId(run, 'pan'), '${run.cookingId}-pan');
      expect(cookMealId(run, 'pot2'), '${run.cookingId}-pot2');
      expect(cookMealId(run, 'pan'), isNot(cookMealId(run, 'pot2')));
    });
  });

  group('cookTakeUnasked: a line in a measure', () {
    // The take of the line "[text]" of a food made for it, in pieces of a
    // thousand each ([pieces] of them): the need counts, nothing is "all".
    int? taken(String text, int pieces) {
      final run = buildCookRun(lines: [textLine('z', text)]);
      final line = run.lines.single;
      final item = stockItem(
        'est',
        pieces * 1000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
      ).copyWith(aiEstimated: true, neverStocked: true);
      final need = cookLineNeed(
        run,
        line,
        parseKochmodusLine(const TemplateIngredientParser(), run, line),
      );

      final unasked = cookTakeUnasked(
        line: line,
        need: need,
        item: item,
        there: pieces * 1000,
      );

      expect(unasked, isNotNull);
      expect(unasked!.whole, isNull);
      return cookEstimateAmount(need, item, line.conversion);
    }

    test('"1/2 Handvoll Nüsse" takes 500 of 1000', () {
      expect(taken('1/2 Handvoll Nüsse', 1), 500);
    });

    test('"1,5 Tassen Reis" takes 1500 of 2000', () {
      expect(taken('1,5 Tassen Reis', 2), 1500);
    });

    test('control: "1 Handvoll Nüsse" takes 1000', () {
      expect(taken('1 Handvoll Nüsse', 1), 1000);
    });
  });
}
