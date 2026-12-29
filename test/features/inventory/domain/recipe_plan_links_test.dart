// relinkRecipePlans: which plans of a recipe follow which cooking (diary RP2,
// RP3, RP4, RP7, RP8, RP10, RP11). Today is Wednesday 2026-12-23.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../support/prepared_meal_test_data.dart'
    show
        labeledFoodTestData,
        labeledIngredientTestData,
        riceLabelTestData,
        sauceLabelTestData;
import 'recipe_plan_fixtures.dart';

void _real(CalorieEntry plan, {String? meal}) {
  expect(plan.totalKcal, 351, reason: '${plan.id} kcal');
  expect(plan.nutritionEstimated, isFalse, reason: '${plan.id} no "≈"');
  expect((plan.totalFat, plan.totalCarbs, plan.totalProtein), (22, 17, 22));
  expect(plan.bundleSourcePreparedMealId, meal, reason: '${plan.id} link');
}

void _estimate(CalorieEntry plan) {
  expect(plan.isRecipePlanLinked, isFalse, reason: '${plan.id} not linked');
  expect(plan.totalKcal, 324, reason: '${plan.id} kcal');
  expect(plan.nutritionEstimated, isTrue, reason: '${plan.id} "≈"');
}

final RecipeLastCook _cookedFriday = cookOf(cookedAt: dec(22, 18));

// Cooked for 3: 351 kcal, F 22, KH 17, E 22 per portion.
RecipeLastCook _threeCook() => cookOf(
  cookedAt: dec(22, 18),
  runPortions: 3,
  kcal: 1053,
  protein: 66,
  carbs: 51,
  fat: 66,
  meals: const [('m1', 3, false)],
);

void main() {
  group('which cooking counts', () {
    test('RP2: a cooking after planning links, real values of the meal', () {
      final plans = [planOf('thu', dec(24)), planOf('sat', dec(26))];

      final result = relink(
        plans,
        cooks: [_cookedFriday],
        meals: [mealOf('m1')],
      );

      _real(result['thu'], meal: 'm1');
      _real(result['sat'], meal: 'm1');
      expect(result['thu'].bundleConsumedPortions, 1);
      expect(result['thu'].bundleTotalPortions, 4);
    });

    test('RP2: a cooking of another version after planning links as well', () {
      final result = relink(
        [planOf('thu', dec(24))],
        cooks: [cookOf(versionId: 'scharf', cookedAt: dec(22, 18))],
        meals: [mealOf('m1')],
      );

      _real(result['thu'], meal: 'm1');
    });

    test('RP11: planned after cooking, the same version links at once', () {
      final result = relink(
        [planOf('thu', dec(24), madeAt: dec(23, 9))],
        cooks: [cookOf(cookedAt: dec(22, 18))],
        meals: [mealOf('m1', left: 2)],
      );

      _real(result['thu'], meal: 'm1');
    });

    test('RP11: planned after cooking, another version is not linked, keeps '
        'its values', () {
      final scharf = planOf(
        'thu',
        dec(24),
        versionId: 'scharf',
        madeAt: dec(23, 9),
        kcal: 380,
      );

      final result = relink(
        [scharf],
        cooks: [cookOf(cookedAt: dec(22, 18))],
        meals: [mealOf('m1')],
      );

      expect(result['thu'].isRecipePlanLinked, isFalse);
      expect(result['thu'].totalKcal, 380);
      expect(result['thu'].nutritionEstimated, isTrue);
      expect(result.changed, isEmpty);
    });

    test('RP11: planned after cooking, the original plan is not tied to a '
        'cooking of "Scharf"', () {
      final result = relink(
        [planOf('thu', dec(24), madeAt: dec(23, 9))],
        cooks: [cookOf(versionId: 'scharf', cookedAt: dec(22, 18))],
        meals: [mealOf('m1')],
      );

      _estimate(result['thu']);
      expect(result.changed, isEmpty);
    });

    test(
      'RP2: free cooking, another recipe and another name change nothing',
      () {
        final plans = [planOf('thu', dec(24))];

        final result = relink(
          plans,
          cooks: [
            cookOf(recipeId: 'free', cookedAt: dec(22, 18), cookingId: 'f1'),
            cookOf(recipeId: 'other', cookedAt: dec(22, 18), cookingId: 'o1'),
          ],
          meals: [mealOf('f1-m'), mealOf('o1-m')],
          templates: [
            recipeOf(),
            recipeOf(id: 'other'),
          ],
        );

        expect(result.changed, isEmpty);
        _estimate(result['thu']);
      },
    );

    test('RP2: a cooking without kcal links nothing', () {
      final result = relink(
        [planOf('thu', dec(24))],
        cooks: [cookOf(cookedAt: dec(22, 18), kcal: null)],
        meals: [mealOf('m1')],
      );

      expect(result.linked, isEmpty);
    });
  });

  group('free portions', () {
    final week = [
      planOf('sun', dec(27), mealType: MealType.lunch),
      planOf('sat', dec(26)),
      planOf('fri-dinner', dec(25)),
      planOf('thu', dec(24)),
      planOf('fri-lunch', dec(25), mealType: MealType.lunch),
    ];

    test('RP3: 3 portions go to the earliest plans, a day by its meals', () {
      final result = relink(
        week,
        cooks: [_threeCook()],
        meals: [
          mealOf(
            'm1',
            portions: 3,
            kcal: 1053,
            protein: 66,
            carbs: 51,
            fat: 66,
          ),
        ],
      );

      expect(result.linked, {'thu', 'fri-lunch', 'fri-dinner'});
      for (final id in ['thu', 'fri-lunch', 'fri-dinner']) {
        _real(result[id], meal: 'm1');
      }
    });

    test('GP14: on one day plans with a meal go first, then the older plan '
        'without one', () {
      CalorieEntry open(String id, {required int madeAt}) => planOf(
        id,
        dec(25),
        madeAt: dec(15, madeAt),
      ).copyWith(withoutMeal: true);
      Set<String> linked(List<CalorieEntry> plans) => relink(
        plans,
        cooks: [_cookedFriday],
        meals: [mealOf('m1', left: 2)],
      ).linked;

      expect(
        linked([
          open('open', madeAt: 10),
          planOf('dinner', dec(25)),
          planOf('lunch', dec(25), mealType: MealType.lunch),
        ]),
        {'lunch', 'dinner'},
      );
      expect(
        linked([
          open('ten', madeAt: 10),
          open('nine', madeAt: 9),
          planOf('snack', dec(25), mealType: MealType.snack),
        ]),
        {'snack', 'nine'},
      );
    });

    test('GP14: linking keeps a plan without a meal, and a meal keeps the '
        'link', () {
      final cooks = [_cookedFriday];
      final meals = [mealOf('m1', left: 1)];
      final open = relink(
        [planOf('open', dec(25)).copyWith(withoutMeal: true)],
        cooks: cooks,
        meals: meals,
      )['open'];
      expect(open.isWithoutMeal, isTrue);
      _real(open, meal: 'm1');

      final assigned = open.copyWith(mealType: MealType.snack);
      expect(relink([assigned], cooks: cooks, meals: meals).changed, isEmpty);
    });

    test('RP3: plans without a portion show the last cooking, no "≈"', () {
      final result = relink(
        week,
        cooks: [_threeCook()],
        meals: [
          mealOf(
            'm1',
            portions: 3,
            kcal: 1053,
            protein: 66,
            carbs: 51,
            fat: 66,
          ),
        ],
      );

      for (final id in ['sat', 'sun']) {
        _real(result[id]);
      }
    });

    test('RP3: a plan whose version was never cooked keeps its estimate', () {
      final scharf = [
        planOf('thu', dec(24), versionId: 'scharf'),
        planOf('fri', dec(25), versionId: 'scharf'),
      ];

      final result = relink(
        scharf,
        cooks: [cookOf(cookedAt: dec(22, 18), runPortions: 1, kcal: 351)],
        meals: [
          mealOf('m1', portions: 1, kcal: 351, protein: 22, carbs: 17, fat: 22),
        ],
      );

      expect(result.linked, {'thu'});
      expect(result['fri'].totalKcal, 324);
      expect(result['fri'].nutritionEstimated, isTrue);
      expect(result['fri'].bundleSourceVersionId, 'scharf');
    });

    test('RP2: all four portions eaten at once leave no meal; no link, last '
        'cooking values', () {
      final result = relink(
        [planOf('thu', dec(24)), planOf('fri', dec(25))],
        cooks: [_cookedFriday],
        meals: [mealOf('m1', left: 0)],
      );

      expect(result.linked, isEmpty);
      _real(result['thu']);
      _real(result['fri']);
    });

    test('RP11: no free portion because another plan of mine uses it', () {
      final first = relink(
        [planOf('wed', dec(23)), planOf('thu', dec(24))],
        cooks: [_cookedFriday],
        meals: [mealOf('m1', left: 2)],
      );
      expect(first.linked, {'wed', 'thu'});

      final friday = planOf('fri', dec(25), madeAt: dec(23, 10));
      final second = relink(
        [...first.plans, friday],
        cooks: [_cookedFriday],
        meals: [mealOf('m1', left: 2)],
      );

      expect(second.linked, {'wed', 'thu'});
      _real(second['fri']);
    });

    test('RP11: the meal being eaten up is not linked', () {
      final result = relink(
        [planOf('thu', dec(24), madeAt: dec(23, 9))],
        cooks: [cookOf(cookedAt: dec(22, 18))],
        meals: [mealOf('m1', left: 0)],
      );

      expect(result.linked, isEmpty);
      _real(result['thu']);
    });

    test('RP2: a meal with open rows is not linked', () {
      final result = relink(
        [planOf('thu', dec(24))],
        cooks: [_cookedFriday],
        meals: [
          mealOf('m1', pending: const ['2 Eier']),
        ],
      );

      expect(result.linked, isEmpty);
    });

    test('RP10: cooking again links the plans not linked yet', () {
      final first = relink(
        [planOf('thu', dec(24)), planOf('sat', dec(26))],
        cooks: [
          cookOf(
            cookedAt: dec(20, 18),
            kcal: 351,
            runPortions: 1,
            meals: [('m1', 1, false)],
          ),
        ],
        meals: [
          mealOf('m1', portions: 1, kcal: 351, protein: 22, carbs: 17, fat: 22),
        ],
      );
      expect(first.linked, {'thu'});

      final second = relink(
        first.plans,
        cooks: [
          cookOf(
            cookedAt: dec(22, 18),
            cookingId: 'c2',
            meals: [('m2', 4, false)],
          ),
        ],
        meals: [
          mealOf('m1', portions: 1, kcal: 351, protein: 22, carbs: 17, fat: 22),
          mealOf('m2'),
        ],
      );

      expect(second['thu'].bundleSourcePreparedMealId, 'm1');
      expect(second['sat'].bundleSourcePreparedMealId, 'm2');
    });

    test(
      'newest cooking first, an older one when the newest has no portion',
      () {
        final cooks = [
          cookOf(cookedAt: dec(19, 18)),
          cookOf(
            versionId: 'scharf',
            cookedAt: dec(22, 18),
            cookingId: 'c2',
            meals: [('m2', 4, false)],
          ),
        ];
        final plans = [planOf('thu', dec(24), madeAt: dec(10))];

        final newest = relink(
          plans,
          cooks: cooks,
          meals: [mealOf('m1'), mealOf('m2')],
        );
        expect(newest['thu'].bundleSourcePreparedMealId, 'm2');

        final older = relink(
          plans,
          cooks: cooks,
          meals: [mealOf('m1'), mealOf('m2', left: 0)],
        );
        expect(older['thu'].bundleSourcePreparedMealId, 'm1');
      },
    );
  });

  group('keep, unlink', () {
    CalorieEntry linkedRelink(Relinked result, String id) => result[id];

    Relinked threeLinked() => relink(
      [planOf('thu', dec(24)), planOf('fri', dec(25)), planOf('sat', dec(26))],
      cooks: [_threeCook()],
      meals: [
        mealOf('m1', portions: 3, kcal: 1053, protein: 66, carbs: 51, fat: 66),
      ],
    );

    test('RP8: while portions are left every plan stays linked', () {
      final result = relink(
        threeLinked().plans,
        cooks: [_threeCook()],
        meals: [
          mealOf(
            'm1',
            portions: 3,
            left: 3,
            kcal: 1053,
            protein: 66,
            carbs: 51,
            fat: 66,
          ),
        ],
      );

      expect(result.changed, isEmpty);
      expect(result.linked, {'thu', 'fri', 'sat'});
    });

    test('RP8: 1 portion left, the earliest stays, the latest fall back to '
        'the last cooking', () {
      final result = relink(
        threeLinked().plans,
        cooks: [_threeCook()],
        meals: [
          mealOf(
            'm1',
            portions: 3,
            left: 1,
            kcal: 1053,
            protein: 66,
            carbs: 51,
            fat: 66,
          ),
        ],
      );

      expect(result.linked, {'thu'});
      _real(result['fri']);
      _real(result['sat']);
    });

    test('RP7: the meal is discarded, the unticked plans show the last '
        'cooking and the recipe portions again', () {
      final linked = threeLinked();
      expect(linkedRelink(linked, 'thu').bundleTotalPortions, 3);

      final result = relink(linked.plans, cooks: [_threeCook()]);

      expect(result.linked, isEmpty);
      for (final id in ['thu', 'fri', 'sat']) {
        _real(result[id]);
        expect(result[id].bundleTotalPortions, 4);
        expect(result[id].bundleConsumedPortions, 1);
      }
    });

    test('RP7: the meal is eaten up, plans fall back as when it is gone', () {
      final result = relink(
        threeLinked().plans,
        cooks: [_threeCook()],
        meals: [mealOf('m1', portions: 3, left: 0)],
      );

      expect(result.linked, isEmpty);
      _real(result['thu']);
    });

    test('RP7: a plan of a never cooked version shows its estimate '
        'again', () {
      final linked = relink(
        [planOf('thu', dec(24))],
        cooks: [_cookedFriday],
        meals: [mealOf('m1')],
      );
      expect(linked.linked, {'thu'});

      final result = relink(linked.plans);

      _estimate(result['thu']);
    });

    test('RP7: with no recipe and no record, the plan keeps its values', () {
      final linked = relink(
        [planOf('thu', dec(24))],
        cooks: [_cookedFriday],
        meals: [mealOf('m1')],
      );
      expect(linked.linked, {'thu'});

      final result = relink(linked.plans, templates: const []);

      expect(result.linked, isEmpty);
      _real(result['thu']);
    });

    test('RP7: the recipe is removed, linked plans stay linked', () {
      final linked = relink(
        [planOf('thu', dec(24))],
        cooks: [_cookedFriday],
        meals: [mealOf('m1')],
      );

      final result = relink(
        linked.plans,
        meals: [mealOf('m1')],
        templates: const [],
      );

      expect(result.changed, isEmpty);
      expect(result.linked, {'thu'});
    });

    test('RP7: a meal with open rows ends the link', () {
      final result = relink(
        threeLinked().plans,
        cooks: [_threeCook()],
        meals: [
          mealOf('m1', portions: 3, kcal: 1053, pending: const ['2 Eier']),
        ],
      );

      expect(result.linked, isEmpty);
    });
  });

  group('days', () {
    test('RP4: a plan of a past day is not linked, one of today is', () {
      final plans = [
        planOf('mon', dec(21)),
        planOf('today', dec(23, 8), mealType: MealType.breakfast),
        planOf('thu', dec(24)),
      ];

      final result = relink(
        plans,
        cooks: [_cookedFriday],
        meals: [mealOf('m1')],
      );

      expect(result.linked, {'today', 'thu'});
      _estimate(result['mon']);
      expect(result.changed.map((plan) => plan.id), isNot(contains('mon')));
    });

    test('RP4: a past plan that is linked stays linked and holds its '
        'portion', () {
      final linked = relink(
        [planOf('mon', dec(21)), planOf('thu', dec(24))],
        cooks: [cookOf(cookedAt: dec(19, 18))],
        meals: [mealOf('m1', left: 1)],
        today: dec(20),
      );
      expect(linked.linked, {'mon'});

      final result = relink(
        linked.plans,
        cooks: [cookOf(cookedAt: dec(19, 18))],
        meals: [mealOf('m1', left: 1)],
      );

      expect(result.linked, {'mon'});
      _real(result['thu']);
    });

    test('RP4: a past linked plan whose meal is gone is unlinked, values '
        'follow the last cooking', () {
      final linked = relink(
        [planOf('mon', dec(21))],
        cooks: [cookOf(cookedAt: dec(19, 18))],
        meals: [mealOf('m1')],
        today: dec(20),
      );

      final result = relink(
        linked.plans,
        cooks: [cookOf(cookedAt: dec(19, 18))],
      );

      expect(result.linked, isEmpty);
      _real(result['mon']);
    });
  });

  group('what is not a recipe plan', () {
    test('a Vorlage plan and a plan of food stay as they are', () {
      final vorlage = planOf('vorlage', dec(24), recipeId: 'soup');
      final food = planOf(
        'food',
        dec(24),
      ).copyWith(bundleSourceTemplateId: null);

      final result = relink(
        [vorlage, food],
        cooks: [
          _cookedFriday,
          cookOf(recipeId: 'soup', cookedAt: dec(22, 18), cookingId: 'c2'),
        ],
        meals: [mealOf('m1'), mealOf('c2-m')],
        templates: [recipeOf(), vorlageOf('soup')],
      );

      expect(result.changed, isEmpty);
    });

    test('a plan of a recipe with the same name but another id', () {
      final other = planOf('other', dec(24), recipeId: 'other');

      final result = relink(
        [other],
        cooks: [_cookedFriday],
        meals: [mealOf('m1')],
        templates: [
          recipeOf(),
          recipeOf(id: 'other'),
        ],
      );

      expect(result.linked, isEmpty);
      expect(result.changed, isEmpty);
    });
  });

  test('a second run changes nothing', () {
    final plans = [
      planOf('thu', dec(24)),
      planOf('fri', dec(25)),
      planOf('sat', dec(26)),
      planOf('mon', dec(21)),
    ];
    final cooks = [
      cookOf(
        cookedAt: dec(22, 18),
        runPortions: 2,
        kcal: 702,
        meals: [('m1', 2, false)],
      ),
    ];
    final meals = [
      mealOf('m1', portions: 2, kcal: 702, protein: 44, carbs: 34, fat: 44),
    ];

    final first = relink(plans, cooks: cooks, meals: meals);
    final second = relink(first.plans, cooks: cooks, meals: meals);

    expect(first.changed, isNotEmpty);
    expect(second.changed, isEmpty);
  });

  group('all nutrients of the cooked portion (inventory K152, diary AM8)', () {
    test('RP2: a plan linked to a cooked meal takes over every nutrient of '
        'one portion; a minimum where a food lacks the value', () {
      // Two portions: 200 g rice (per 100 g: saturated fat 0.5, sugar 1,
      // fibre 2, salt 0.25) and 100 g sauce that lists none of them.
      final rice = labeledIngredientTestData(
        labeledFoodTestData(
          id: 'rice',
          name: 'Reis',
          grams: 1000,
          label: riceLabelTestData,
        ),
        200,
      );
      final sauce = labeledIngredientTestData(
        labeledFoodTestData(
          id: 'sauce',
          name: 'Sauce',
          grams: 1000,
          label: sauceLabelTestData,
        ),
        100,
      );
      final meal = mealOf(
        'm1',
        portions: 2,
        kcal: 750,
        protein: 17.5,
        carbs: 156,
        fat: 4,
      ).copyWith(components: [rice, sauce]);

      final result = relink(
        [planOf('thu', dec(24))],
        cooks: [
          cookOf(
            cookedAt: dec(22, 18),
            runPortions: 2,
            kcal: 750,
            protein: 17.5,
            carbs: 156,
            fat: 4,
            meals: const [('m1', 2, false)],
          ),
        ],
        meals: [meal],
      );

      final details = result['thu'].nutrientDetails!;
      expect(details.per100SaturatedFat, closeTo(0.5, 1e-9));
      expect(details.per100Sugar, closeTo(1, 1e-9));
      expect(details.per100Fiber, closeTo(2, 1e-9));
      expect(details.per100Salt, closeTo(0.25, 1e-9));
      expect(details.per100PolyunsaturatedFat, isNull);
      expect(details.atLeast, {
        Nutrient.saturatedFat,
        Nutrient.sugar,
        Nutrient.fiber,
        Nutrient.salt,
      });
    });

    test('RP2: a plan linked to a cooking of several meals takes over every '
        'nutrient of one portion of that cooking', () {
      final cooking = RecipeLastCook(
        recipeId: 'shakshuka',
        versionId: null,
        cookedAt: dec(22, 18),
        cookingId: 'c1',
        runPortions: 4,
        meals: [
          RecipeLastCookMeal(mealId: 'm1', portions: 2, inPieces: false),
          RecipeLastCookMeal(mealId: 'm2', portions: 2, inPieces: false),
        ],
        total: const NutritionFacts(
          kcal: 1404,
          fat: 88,
          saturatedFat: 24,
          carbs: 68,
          sugar: 12,
          fiber: 10,
          protein: 88,
          salt: 2,
        ),
        lines: const [],
      );

      final result = relink(
        [planOf('thu', dec(24))],
        cooks: [cooking],
        meals: [mealOf('m1', portions: 2), mealOf('m2', portions: 2)],
      );

      final plan = result['thu'];
      expect(plan.isRecipePlanLinked, isTrue);
      expect(plan.totalKcal, 351);
      final details = plan.nutrientDetails!;
      expect(details.per100SaturatedFat, 6);
      expect(details.per100Sugar, 3);
      expect(details.per100Fiber, 2.5);
      expect(details.per100Salt, 0.5);
    });
  });
}
