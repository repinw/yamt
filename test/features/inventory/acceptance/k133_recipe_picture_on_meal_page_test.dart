// K133 (recipe picture): the eat page of a cooked meal of a recipe's last
// cooking shows the picture of the recipe, its four heaviest ingredients
// while it has no photo, not the pictures of the foods of the meal. A meal of
// an older cooking keeps what it showed.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../cookbook_new/acceptance/acceptance_harness.dart'
    show acceptanceNow, savedRecipe;
import '../../cookbook_new/acceptance/picture_fakes.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import 'acceptance_harness.dart' as vorrat;
import 'eat_head_handles.dart';

const _lines = [
  ('500 g Hackfleisch', 'hack'),
  ('1 Spitzkohl', 'kohl'),
  ('200 g Reis', 'reis'),
  ('2 Karotten', 'karotte'),
];

Future<void> _open(WidgetTester tester, {required String meal}) async {
  final fakes = PictureFakes();
  final kitchen = await CookHarness.open();
  final recipe =
      savedRecipe(
        id: 'linsensuppe',
        name: 'Linsensuppe',
        lines: [for (final line in _lines) line.$1],
      ).copyWith(
        recipeLineIcons: {
          for (final line in _lines)
            recipeLineIconKey(line.$1): ItemIcon(name: line.$2, generation: 1),
        },
      );
  final scope = (
    householdId: 'h1',
    firestore: kitchen.firestore,
    cipher: kitchen.cipher,
  );
  final lastCooks = RecipeLastCookRepository(scope: scope);
  await tester.runAsync(() async {
    await lastCooks.save(
      RecipeLastCook(
        recipeId: 'linsensuppe',
        versionId: null,
        cookedAt: acceptanceNow,
        cookingId: 'c2',
        runPortions: 1,
        meals: [
          RecipeLastCookMeal(mealId: 'meal-new', portions: 1, inPieces: false),
        ],
        total: const NutritionFacts(kcal: 700),
        lines: const [],
      ),
    );
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  });
  await vorrat.pumpVorrat(
    tester,
    items: [vorrat.pack('p1', 500)],
    openItemId: 'p1',
    preparedMeals: [
      for (final id in ['meal-new', 'meal-old'])
        preparedMealTestData(id: id, name: 'Linsensuppe'),
    ],
    openMealId: meal,
    extraOverrides: [
      ...fakes.overrides,
      householdDataScopeProvider.overrideWithValue(scope),
      recipeLastCookRepositoryProvider.overrideWithValue(lastCooks),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FakePreparedMealTemplateRepository(templates: [recipe]),
      ),
      iconServerOverride(FakeItemIconServer()),
    ],
  );
  await vorrat.openMealEatPage(tester);
}

Set<String> _shownIcons() => {
  for (final element in anyIconIn(find.byKey(eatHeadImageKey)).evaluate())
    (element.widget.key! as ValueKey<String>).value.replaceFirst(
      'item-icon-',
      '',
    ),
};

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K133: the meal of the last cooking of a recipe shows the four '
      'heaviest ingredients of the recipe', (tester) async {
    await _open(tester, meal: 'meal-new');

    expect(find.byKey(eatHeadImageKey), findsOneWidget);
    expect(_shownIcons(), {'hack', 'kohl', 'reis', 'karotte'});
  });

  testWidgets('K133: a meal of an older cooking does not show them', (
    tester,
  ) async {
    await _open(tester, meal: 'meal-old');

    expect(_shownIcons(), isNot({'hack', 'kohl', 'reis', 'karotte'}));
  });
}
