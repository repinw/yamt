import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_source.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_cooking_edit_controller.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_nutrition_label.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_vorrat_lists.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'p43_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// P43 (review 2026-12-25): (a) on "Fertig gekocht" the note about unknown
// values belongs to the pot whose lines hold the unknown line; (b) the
// estimate of a "nicht gewogen" line with a suggested amount ("≈ 3 g Salz")
// follows the portions like that of every other such line.

const _note = 'Wir konnten die Nährwerte noch nicht schätzen.';

GlobalFoodNutrition _values(double kcal) => GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: kcal,
  per100Protein: 1,
  per100Carbs: 1,
  per100Fat: 1,
);

const _pot2 = CookPot(
  id: 'pot2',
  name: 'Topf',
  emptyWeight: 500,
  imageStoragePath: null,
);
const _pot3 = CookPot(
  id: 'pot3',
  name: 'Schale',
  emptyWeight: 300,
  imageStoragePath: null,
);

String _textOf(WidgetTester tester, Finder of) => [
  for (final rich in tester.widgetList<RichText>(
    find.descendant(of: of, matching: find.byType(RichText)),
  ))
    rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' ').trim(),
].join(' ');

void main() {
  group('a) the note on "Fertig gekocht" is per pot', () {
    late KochmodusCookingHarness harness;

    setUp(() async {
      harness = await KochmodusCookingHarness.open();
      harness.utensils.utensils = [];
    });

    testWidgets('P43: Wok (Hack, Zwiebeln, Salz unknown): "Salz: Nährwerte '
        'fehlen"; Topf (Reis, Wasser, all known): no note; Schale (only '
        'Paprikapulver, unknown): the general note', (tester) async {
      const lines = [
        'Hack',
        'Zwiebeln',
        'Salz',
        'Reis',
        'Wasser',
        'Paprikapulver',
      ];
      final recipe = assignedRecipe(
        ingredients: lines,
        steps: const ['Alles zugeben.'],
        stepLines: [
          [for (var i = 0; i < lines.length; i++) (i, lines[i])],
        ],
        lineWeights: const {},
      );
      addRecipe(harness, recipe);
      await harness.stock(tester, [
        stockItem('hack', 1000, nutrition: _values(250)).copyWith(name: 'Hack'),
        stockItem(
          'zwiebeln',
          1000,
          nutrition: _values(40),
        ).copyWith(name: 'Zwiebeln'),
        stockItem('reis', 1000, nutrition: _values(350)).copyWith(name: 'Reis'),
        stockItem(
          'wasser',
          1000,
          nutrition: _values(0),
        ).copyWith(name: 'Wasser'),
      ]);
      var run = buildCookRun(
        step: CookRunStep.portion,
        pots: CookPotsChosen(pots: const [pan, _pot2, _pot3], inCans: false),
        steps: recipe.recipeInstructions,
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Wok',
            count: 2,
            inPieces: false,
            grossWeight: 1077 + 400,
          ),
          CookMealDraft(
            potId: 'pot2',
            name: 'Beilage',
            count: 2,
            inPieces: false,
            grossWeight: 500 + 300,
          ),
          CookMealDraft(
            potId: 'pot3',
            name: 'Gewürz',
            count: 1,
            inPieces: false,
            grossWeight: 300 + 5,
          ),
        ],
        lines: [
          textLine(
            'l0',
            'Hack',
            settlement: assigned({'hack': 200}),
            potId: 'pan',
          ),
          textLine(
            'l1',
            'Zwiebeln',
            settlement: assigned({'zwiebeln': 100}),
            potId: 'pan',
          ),
          textLine('l2', 'Salz', potId: 'pan'),
          textLine(
            'l3',
            'Reis',
            settlement: assigned({'reis': 150}),
            potId: 'pot2',
          ),
          textLine(
            'l4',
            'Wasser',
            settlement: assigned({'wasser': 150}),
            potId: 'pot2',
          ),
          textLine('l5', 'Paprikapulver', potId: 'pot3'),
        ],
      ).useGuide(on: false);
      run = run
          .settle('l2', const LineIgnored())
          .withNotWeighed('l2')
          .settle('l5', const LineIgnored())
          .withNotWeighed('l5');
      await harness.store(tester, run);
      await harness.pumpRun(tester, run.id, locale: const Locale('de'));

      final labels = find.byType(KochmodusNutritionLabel);
      expect(labels, findsNWidgets(3));
      final wok = _textOf(tester, labels.at(0));
      final topf = _textOf(tester, labels.at(1));
      final schale = _textOf(tester, labels.at(2));
      expect(wok, contains('Salz: Nährwerte fehlen'));
      expect(wok, isNot(contains(_note)));
      expect(topf, isNot(contains('Nährwerte fehlen')));
      expect(topf, isNot(contains(_note)));
      expect(schale, contains(_note));
      expect(schale, isNot(contains('Nährwerte fehlen')));
    });
  });

  group('b) the estimate of "≈ 3 g Salz" follows the portions', () {
    late FakeCookRunRepository repository;
    late ProviderContainer container;

    // "Salz", 3 g suggested at 2 portions; "Nicht wiegen" gave it the food
    // `est` taking 3 g. [onRun]: the 3 g stand on the run line.
    CookRun salt({required bool onRun}) => buildCookRun(
      portions: 2,
      basePortions: 2,
      lines: [
        textLine(
          's',
          'Salz',
          settlement: assigned({'est': 3}),
          addedItemIds: const ['est'],
          roughWeight: onRun
              ? const CookRoughWeight(
                  amount: 3,
                  unit: TemplateIngredientUnit.gram,
                )
              : null,
        ),
      ],
    ).withEstimateNotWeighed('s');

    Future<KochmodusCookingEditController> open({required bool onRun}) async {
      repository = FakeCookRunRepository(runs: [salt(onRun: onRun)]);
      final estimate = stockItem(
        'est',
        3,
      ).copyWith(name: 'Salz', aiEstimated: true, neverStocked: true);
      final recipe = onRun
          ? null
          : PreparedMeal(
              id: 't1',
              name: 'Eintopf',
              totalPortions: 2,
              remainingPortions: 2,
              totalKcal: 0,
              totalProtein: 0,
              totalCarbs: 0,
              totalFat: 0,
              createdAt: kochmodusTestStart,
              updatedAt: kochmodusTestStart,
              components: const [],
              recipeIngredients: const ['Salz'],
              recipeLineWeights: const {
                'Salz': RecipeLineWeight(
                  amount: 3,
                  unit: RecipeLineWeightUnit.gram,
                  source: RecipeLineWeightSource.ai,
                ),
              },
            );
      container = ProviderContainer(
        overrides: [
          cookRunRepositoryProvider.overrideWithValue(repository),
          inventoryItemsProvider.overrideWith(
            () => FakeInventoryItems(Stream.value([estimate])),
          ),
          kitchenUtensilListProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          cookRecipeTemplateProvider.overrideWith((ref, recipeId) => recipe),
          recipeVersionsProvider.overrideWith(
            (ref, recipeId) => Stream.value(const []),
          ),
        ],
      );
      addTearDown(container.dispose);
      final provider = kochmodusCookingEditControllerProvider('recipe-t1');
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      return await container.read(provider.notifier);
    }

    int take() =>
        (repository.runs.single.lineOf('s')!.settlement as LineAssigned)
            .takes
            .single
            .amount;

    Future<void> portions(
      KochmodusCookingEditController controller,
      int count,
    ) async {
      controller.change(CookingPortionsChange(count));
      expect(await controller.apply(), isTrue);
    }

    for (final onRun in [true, false]) {
      final source = onRun ? 'on the run line' : 'only on the recipe';
      test('P43: the 3 g stand $source: 4 portions give 6 g, back to 2 give '
          '3 g again', () async {
        final controller = await open(onRun: onRun);

        await portions(controller, 4);
        expect(take(), 6);
        expect(repository.runs.single.isNotWeighed('s'), isTrue);

        await portions(controller, 2);
        expect(take(), 3);
      });

      test('P43: the 3 g stand $source: 2 → 3 → 2 → 4 → 2 portions drift '
          'nowhere', () async {
        final controller = await open(onRun: onRun);

        await portions(controller, 3);
        expect(take(), anyOf(4, 5), reason: '4.5 g, whole grams');
        await portions(controller, 2);
        expect(take(), 3);
        await portions(controller, 4);
        expect(take(), 6);
        await portions(controller, 2);
        expect(take(), 3);
      });
    }

    testWidgets('P43: at 4 portions the row reads "≈ 6 g Salz" and '
        '"nicht gewogen", the amount once', (tester) async {
      final run = salt(onRun: true)
          .copyWith(portions: 4)
          .withTakes('s', [const ItemTake(itemId: 'est', amount: 6)]);
      final e = await Estimating.open(
        tester,
        run: run,
        stock: [
          stockItem(
            'est',
            6,
          ).copyWith(name: 'Salz', aiEstimated: true, neverStocked: true),
        ],
      );

      final row = e.flat(e.row('s'));
      expect(row, contains('≈ 6 g Salz'));
      expect(e.textsOf(e.row('s')), contains('nicht gewogen'));
      expect(row, isNot(contains('nicht gewogen · ≈')));
    });
  });

  group('c) "≈" belongs to the pot whose lines are estimated', () {
    late KochmodusCookingHarness harness;

    setUp(() async {
      harness = await KochmodusCookingHarness.open();
      harness.utensils.utensils = [];
    });

    // The cooking at "Fertig gekocht": the Wok holds Hack, Zwiebeln and
    // [wokLast]; the Topf (when [twoPots]) holds Reis and Wasser, all known.
    // [salt]: the Wok's last line is "Salz", "nicht gewogen" and unknown;
    // else "2 EL Öl", a guessed weight.
    Future<void> open(
      WidgetTester tester, {
      required bool salt,
      bool twoPots = true,
    }) async {
      final names = ['Hack', 'Zwiebeln', if (salt) 'Salz' else '2 EL Öl'];
      final lines = [
        ...names,
        if (twoPots) ...['150 g Reis', '150 g Wasser'],
      ];
      final recipe = assignedRecipe(
        ingredients: lines,
        steps: const ['Alles zugeben.'],
        stepLines: [
          [for (var i = 0; i < lines.length; i++) (i, lines[i])],
        ],
        lineWeights: const {},
      );
      addRecipe(harness, recipe);
      await harness.stock(tester, [
        stockItem('hack', 1000, nutrition: _values(250)).copyWith(name: 'Hack'),
        stockItem(
          'zwiebeln',
          1000,
          nutrition: _values(40),
        ).copyWith(name: 'Zwiebeln'),
        stockItem('oil', 1000, nutrition: _values(800)).copyWith(name: 'Öl'),
        stockItem('reis', 1000, nutrition: _values(350)).copyWith(name: 'Reis'),
        stockItem(
          'wasser',
          1000,
          nutrition: _values(1),
        ).copyWith(name: 'Wasser'),
      ]);
      CookRunLine inPot(CookRunLine line, String potId) =>
          line.copyWith(potId: () => potId);
      var run = buildCookRun(
        step: CookRunStep.portion,
        pots: CookPotsChosen(pots: [pan, if (twoPots) _pot2], inCans: false),
        steps: recipe.recipeInstructions,
        meals: [
          const CookMealDraft(
            potId: 'pan',
            name: 'Wok',
            count: 2,
            inPieces: false,
            grossWeight: 1077 + 400,
          ),
          if (twoPots)
            const CookMealDraft(
              potId: 'pot2',
              name: 'Beilage',
              count: 2,
              inPieces: false,
              grossWeight: 500 + 300,
            ),
        ],
        lines: [
          inPot(
            textLine('l0', 'Hack', settlement: assigned({'hack': 200})),
            'pan',
          ),
          inPot(
            textLine('l1', 'Zwiebeln', settlement: assigned({'zwiebeln': 100})),
            'pan',
          ),
          if (salt)
            inPot(textLine('l2', 'Salz'), 'pan')
          else
            inPot(
              textLine('l2', '2 EL Öl', settlement: assigned({'oil': 30})),
              'pan',
            ),
          if (twoPots) ...[
            inPot(
              textLine('l3', '150 g Reis', settlement: assigned({'reis': 150})),
              'pot2',
            ),
            inPot(
              textLine(
                'l4',
                '150 g Wasser',
                settlement: assigned({'wasser': 150}),
              ),
              'pot2',
            ),
          ],
        ],
      ).useGuide(on: false);
      if (salt) {
        run = run.settle('l2', const LineIgnored()).withNotWeighed('l2');
      }
      await harness.store(tester, run);
      await harness.pumpRun(tester, run.id, locale: const Locale('de'));
    }

    Future<List<String>> finishedJes(WidgetTester tester) async {
      await tester.ensureVisible(find.text('In den Vorrat legen'));
      await harness.idle(tester);
      await tester.tap(find.text('In den Vorrat legen'));
      await harness.idle(tester);
      final text = joined(tester, find.byType(Scaffold));
      return [
        for (final match in RegExp(r'je (≈ )?\d[\d.,]* kcal').allMatches(text))
          match.group(0)!,
      ];
    }

    testWidgets('K72: an unknown Salz in the Wok: the Wok table carries "≈", '
        'the Topf table none', (tester) async {
      await open(tester, salt: true);

      final labels = find.byType(KochmodusNutritionLabel);
      expect(labels, findsNWidgets(2));
      expect(_textOf(tester, labels.at(0)), contains('≈'));
      expect(_textOf(tester, labels.at(1)), isNot(contains('≈')));
    });

    testWidgets('K77: the end screen says "je ≈ … kcal" for the Wok and '
        '"je … kcal" for the Topf', (tester) async {
      await open(tester, salt: true);

      final jes = await finishedJes(tester);

      expect(jes, hasLength(2));
      expect(jes[0], contains('≈'));
      expect(jes[1], isNot(contains('≈')));
    });

    testWidgets('K72: a guessed weight (2 EL Öl) only in the Wok: the Wok '
        'table carries "≈", the Topf table none', (tester) async {
      await open(tester, salt: false);

      final labels = find.byType(KochmodusNutritionLabel);
      expect(labels, findsNWidgets(2));
      expect(_textOf(tester, labels.at(0)), contains('≈'));
      expect(_textOf(tester, labels.at(1)), isNot(contains('≈')));
    });

    testWidgets('K77: a guessed weight only in the Wok: the end screen has '
        '"≈" for the Wok only', (tester) async {
      await open(tester, salt: false);

      final jes = await finishedJes(tester);

      expect(jes, hasLength(2));
      expect(jes[0], contains('≈'));
      expect(jes[1], isNot(contains('≈')));
    });

    testWidgets('K72: with one pot nothing changes: an unknown Salz marks '
        'its table', (tester) async {
      await open(tester, salt: true, twoPots: false);

      final labels = find.byType(KochmodusNutritionLabel);
      expect(labels, findsOneWidget);
      expect(_textOf(tester, labels), contains('≈'));
    });

    testWidgets('K77: with one pot the end screen keeps "je ≈ … kcal"', (
      tester,
    ) async {
      await open(tester, salt: true, twoPots: false);

      final jes = await finishedJes(tester);

      expect(jes, hasLength(1));
      expect(jes.single, contains('≈'));
    });
  });
}
