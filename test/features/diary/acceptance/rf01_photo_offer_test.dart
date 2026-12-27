// RF1: logging a cooked meal offers a photo for the recipe, on the eat page of
// the meal of the recipe's last cooking, while the recipe has no own photo.
// One test per row of the table that has a page.
//
// Not testable here: "ticking off a linked plan" and "Jetzt essen" on "Guten
// Appetit" (pages of other packages), and where the card sits and light/dark
// (phone only).
//
// The eat page shows the first sentence of the card (cookbook_new FF1) only.
// The test finds the card by its texts, not by its class.
//
// Red for the right reason today: the eat page shows no card, so the first
// sentence is missing.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../cookbook_new/acceptance/acceptance_harness.dart'
    show acceptanceNow, savedRecipe;
import '../../cookbook_new/acceptance/picture_fakes.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat;
import '../../kochmodus/application/cook_services_harness.dart';

const _yes = Key('recipe-photo-yes');
const _later = Key('recipe-photo-later');
const _confirm = Key('eat_dock_main_button');

class _Eat {
  new(this.fakes, this.templates, this.app);
  final PictureFakes fakes;
  final FakePreparedMealTemplateRepository templates;
  final vorrat.VorratAcceptance app;
}

/// Opens the eat page of the meal [open]. "Linsensuppe" was last cooked into
/// the meal "meal-new"; "meal-old" belongs to an older cooking.
Future<_Eat> _openEatPage(
  WidgetTester tester, {
  required String open,
  String? imageUrl,
  bool lastCookKnown = true,
}) async {
  final fakes = PictureFakes();
  final kitchen = await CookHarness.open();
  final recipe = savedRecipe(
    id: 'linsensuppe',
    name: 'Linsensuppe',
  ).copyWith(imageUrl: imageUrl);
  final templates = FakePreparedMealTemplateRepository(templates: [recipe]);
  final scope = (
    householdId: 'h1',
    firestore: kitchen.firestore,
    cipher: kitchen.cipher,
  );
  final lastCooks = RecipeLastCookRepository(scope: scope);
  if (lastCookKnown) {
    await tester.runAsync(() async {
      await lastCooks.save(
        RecipeLastCook(
          recipeId: 'linsensuppe',
          versionId: null,
          cookedAt: acceptanceNow,
          cookingId: 'c2',
          runPortions: 1,
          meals: [
            RecipeLastCookMeal(
              mealId: 'meal-new',
              portions: 1,
              inPieces: false,
            ),
          ],
          total: const NutritionFacts(kcal: 700),
          lines: const [],
        ),
      );
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
  }
  final meals = [
    for (final id in ['meal-new', 'meal-old'])
      preparedMealTestData(id: id, name: 'Linsensuppe'),
  ];
  final app = await vorrat.pumpVorrat(
    tester,
    items: [vorrat.pack('p1', 500)],
    openItemId: 'p1',
    preparedMeals: meals,
    openMealId: open,
    extraOverrides: [
      ...fakes.overrides,
      householdDataScopeProvider.overrideWithValue(scope),
      recipeLastCookRepositoryProvider.overrideWithValue(lastCooks),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
    ],
  );
  await vorrat.openMealEatPage(tester);
  return _Eat(fakes, templates, app);
}

const cardFirstSentence = 'Möchtest du für das Rezept ein Foto hinzufügen?';
const cardSecondSentence = 'später erledigen';

Finder get _question => find.textContaining(cardFirstSentence);

void main() {
  testWidgets('RF1: the meal of the last cooking, no own photo: the card '
      'with its first sentence only, "Ja" and "Später"', (tester) async {
    await _openEatPage(tester, open: 'meal-new');

    expect(_question, findsOneWidget);
    expect(find.textContaining(cardSecondSentence), findsNothing);
    expect(find.byKey(_yes), findsOneWidget);
    expect(find.byKey(_later), findsOneWidget);
  });

  testWidgets('RF1: the recipe has an own photo: no card', (tester) async {
    await _openEatPage(
      tester,
      open: 'meal-new',
      imageUrl: 'https://example.test/own.jpg',
    );

    expect(_question, findsNothing);
  });

  testWidgets('RF1: the recipe has only an AI picture (its address is the '
      'cover.jpg of the recipe): the card shows', (tester) async {
    await _openEatPage(
      tester,
      open: 'meal-new',
      imageUrl:
          'https://example.test/households/h1/recipes/linsensuppe/images/'
          'cover.jpg',
    );

    expect(_question, findsOneWidget);
  });

  testWidgets('RF1: a meal of an older cooking: no card', (tester) async {
    await _openEatPage(tester, open: 'meal-old');

    expect(_question, findsNothing);
  });

  testWidgets('RF1: a meal that no last cooking knows (Frei kochen without '
      '"Ins Kochbuch", a combined meal): no card', (tester) async {
    await _openEatPage(tester, open: 'meal-new', lastCookKnown: false);

    expect(_question, findsNothing);
  });

  testWidgets('RF1: "Später" hides the card; logging the meal works with or '
      'without the answer', (tester) async {
    final eat = await _openEatPage(tester, open: 'meal-new');

    await tester.tap(find.byKey(_later));
    await vorrat.settle(tester);
    expect(_question, findsNothing);

    await tester.tap(find.byKey(_confirm));
    await vorrat.settle(tester);
    expect(eat.app.diary.entries, hasLength(1), reason: 'the meal is logged');
  });

  testWidgets('RF1: logging without answering the card works', (tester) async {
    final eat = await _openEatPage(tester, open: 'meal-new');

    await tester.tap(find.byKey(_confirm));
    await vorrat.settle(tester);

    expect(eat.app.diary.entries, hasLength(1));
    expect(eat.templates.templates.single.imageUrl, isNull);
  });

  testWidgets('RF1: "Ja" works as in cookbook_new FF3: the photo becomes the '
      'recipe picture and the card goes away', (tester) async {
    final eat = await _openEatPage(tester, open: 'meal-new');

    await tester.tap(find.byKey(_yes));
    await vorrat.settle(tester);
    final files = find.text('Bild hinzufügen');
    if (files.evaluate().isNotEmpty) {
      await tester.tap(files);
      await vorrat.settle(tester);
    }

    expect(_question, findsNothing);
    final recipe = eat.templates.templates.single;
    expect(recipe.imageUrl ?? recipe.imageAssetId, isNotNull);
    expect(eat.fakes.storage.uploads, isNotEmpty);
  });
}
