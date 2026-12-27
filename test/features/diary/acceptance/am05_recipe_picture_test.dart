// AM5 and inventory K133 (changed 2026-12-26, merge of #1043 with #1062): the
// head of the diary entry page and the plan page shows the RECIPE picture, the
// same as everywhere else (cookbook_new BI1, BI3), for
// - a plan of a recipe from the cookbook (no foods): its own photo, else its
//   four heaviest ingredients (the AI picture and the letter are not tested
//   here: no way to drive them yet);
// - portions of the cooked meal of a recipe's last cooking, without a photo of
//   its own: the recipe picture, not the foods of the meal in the order of
//   the ingredient list.
// Every other cooked meal keeps its foods, 2 x 2 (the tests of am05_head_test).
//
// What the test assumes the app knows: the recipe is in the Kochbuch
// (`preparedMealTemplateRepositoryProvider`), the plan names it by
// `bundleSourceTemplateId`, and the last cookings of the household name the
// meals they made (`recipeLastCooksProvider`).
//
// Red for the right reason today: the head shows the plan's own icon or letter
// and the foods of the meal.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../cookbook_new/acceptance/list_harness.dart' show listRecipe;
import '../../inventory/acceptance/eat_head_handles.dart';
import '../../inventory/acceptance/eat_head_pages.dart' show phone;
import '../../inventory/acceptance/eat_list_fixtures.dart';
import 'am_harness.dart';

const _lines = [
  ('500 g Hackfleisch', 'hack'),
  ('1 Spitzkohl', 'kohl'),
  ('200 g Reis', 'reis'),
  ('2 Karotten', 'karotte'),
];

PreparedMeal _recipe({String? imageUrl}) =>
    listRecipe(
      'r1',
      'Hack-Spitzkohl-Pfanne mit Reis',
      kcal: 403,
      lines: [for (final line in _lines) line.$1],
      imageUrl: imageUrl,
    ).copyWith(
      recipeLineIcons: {
        for (final line in _lines)
          recipeLineIconKey(line.$1): ItemIcon(name: line.$2, generation: 1),
      },
    );

CalorieEntry _planOf(PreparedMeal recipe) => newRecipePlan(
  id: 'plan-1',
  recipe: recipe,
  versionId: null,
  values: (
    facts: const NutritionFacts(kcal: 403, protein: 20, carbs: 40, fat: 10),
    estimated: true,
    atLeast: const {},
  ),
  mealType: MealType.lunch,
  loggedAt: DateTime(2026, 12, 13, 12),
  now: DateTime(2026, 12, 12),
).copyWith(userId: 'user-1');

List<Override> _overrides(
  PreparedMeal recipe, {
  List<RecipeLastCook> cooks = const [],
}) => [
  preparedMealTemplateRepositoryProvider.overrideWithValue(
    FakePreparedMealTemplateRepository(templates: [recipe]),
  ),
  recipeLastCooksProvider.overrideWith((ref) => Stream.value(cooks)),
  iconServerOverride(FakeItemIconServer()),
];

Set<String> _shownIcons(Finder picture) => {
  for (final element in anyIconIn(picture).evaluate())
    (element.widget.key! as ValueKey<String>).value.replaceFirst(
      'item-icon-',
      '',
    ),
};

Finder _photo(Finder scope, String url) => find.descendant(
  of: scope,
  matching: find.byWidgetPredicate(
    (widget) => widget is AppCachedNetworkImage && widget.imageUrl == url,
  ),
);

void main() {
  setUpAll(loadAppFonts);
  final picture = find.byKey(eatHeadImageKey);
  const ownPhoto = 'https://example.test/own.jpg';

  group('AM5/K133 a plan of a recipe, no foods', () {
    testWidgets('the plan page shows the own photo of the recipe', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      final recipe = _recipe(imageUrl: ownPhoto);
      await openPlan(tester, _planOf(recipe), more: _overrides(recipe));

      expect(picture, findsOneWidget);
      expect(_photo(picture, ownPhoto), findsOneWidget);
      expect(anyIconIn(picture), findsNothing);
    });

    testWidgets('the plan page of a recipe without a photo shows its four '
        'heaviest ingredients', (tester) async {
      phone(tester);
      mockImageCache(tester);
      final recipe = _recipe();
      await openPlan(tester, _planOf(recipe), more: _overrides(recipe));

      expect(_shownIcons(picture), {'hack', 'kohl', 'reis', 'karotte'});
    });

    testWidgets('the diary entry of such a plan eaten shows the same', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      final recipe = _recipe();
      await openEntry(
        tester,
        _planOf(recipe)
            .copyWith(id: 'entry-1', loggedAt: DateTime(2026, 12, 12, 12)),
        more: _overrides(recipe),
      );

      expect(_shownIcons(picture), {'hack', 'kohl', 'reis', 'karotte'});
    });

    testWidgets('an eaten entry keeps the photo it was saved with, a plan '
        'shows the photo the recipe has now', (tester) async {
      phone(tester);
      mockImageCache(tester);
      const photoA = 'https://example.test/a.jpg';
      const photoB = 'https://example.test/b.jpg';
      final saved = _recipe(imageUrl: photoA);
      final now = _recipe(imageUrl: photoB);
      final plan = _planOf(saved);

      await openEntry(
        tester,
        plan.copyWith(id: 'entry-1', loggedAt: DateTime(2026, 12, 12, 12)),
        more: _overrides(now),
      );
      expect(_photo(picture, photoA), findsOneWidget);
      expect(_photo(picture, photoB), findsNothing);

      await openPlan(tester, plan, more: _overrides(now));
      expect(_photo(picture, photoB), findsOneWidget);
      expect(_photo(picture, photoA), findsNothing);
    });
  });

  group("AM5/K133 portions of the cooked meal of a recipe's last cooking", () {
    // The meal "chili" was made by the last cooking of the recipe.
    RecipeLastCook cook() => RecipeLastCook(
      recipeId: 'r1',
      versionId: null,
      cookedAt: DateTime(2026, 12, 10, 18),
      cookingId: 'c1',
      runPortions: 3,
      meals: [
        RecipeLastCookMeal(mealId: 'chili', portions: 3, inPieces: false),
      ],
      total: const NutritionFacts(kcal: 1200, fat: 40, carbs: 120, protein: 60),
      lines: const [],
    );

    testWidgets('the diary entry shows the recipe picture, not the four '
        'foods of the meal', (tester) async {
      phone(tester);
      mockImageCache(tester);
      final recipe = _recipe();
      await openEntry(
        tester,
        chiliEntry(at: DateTime(2026, 12, 12, 12)),
        meals: [chiliOf()],
        more: _overrides(recipe, cooks: [cook()]),
      );

      expect(find.text('Chili sin Carne'), findsWidgets);
      expect(_shownIcons(picture), {'hack', 'kohl', 'reis', 'karotte'});
    });

    testWidgets('the plan page of portions of that meal shows it too', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      final recipe = _recipe();
      await openPlan(
        tester,
        chiliEntry(at: DateTime(2026, 12, 13, 12)),
        meals: [chiliOf()],
        more: _overrides(recipe, cooks: [cook()]),
      );

      expect(_shownIcons(picture), {'hack', 'kohl', 'reis', 'karotte'});
    });

    testWidgets('a meal that no last cooking of a recipe made keeps its '
        'foods, 2 x 2', (tester) async {
      phone(tester);
      mockImageCache(tester);
      final recipe = _recipe();
      await openEntry(
        tester,
        chiliEntry(at: DateTime(2026, 12, 12, 12)),
        meals: [chiliOf()],
        more: _overrides(recipe),
      );

      for (var i = 0; i < 4; i++) {
        expect(find.byKey(eatHeadTileKey(i)), findsOneWidget);
      }
      expect(_shownIcons(picture), isNot({'hack', 'kohl', 'reis', 'karotte'}));
    });
  });
}
