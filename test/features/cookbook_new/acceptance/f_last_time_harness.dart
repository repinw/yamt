// Shared setup of the tests of "Wie letztes Mal" and of the values of the last
// cooking (#1028, #1043): the household with its stored last cookings, the
// page and the edit page over them, and finders that read the page.
//
// The stored last cooking comes from branch feat/1043-cookbook-revisit
// (recipes/domain/recipe_last_cook.dart, recipes/data/
// recipe_last_cook_repository.dart); it is missing here until it is picked.
// The names the builder must give the page (all by key, texts in German):
// - `recipe-version-last-cook`: the entry "Wie letztes Mal · <date>" in the
//   menu "Fassung" (pattern `recipe-version-<id>`, the id is `last-cook`);
//   it never has `recipe-version-delete-last-cook`;
// - `recipe-keep-version`: "Als Fassung merken" below the version button;
// - `recipe-portions-less`: the "−" of the stepper (`recipe-portions-more`
//   exists);
// - the question of F15 and its two buttons are found by their texts.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'recipe_page_harness.dart';

/// The id under which a cooking with "Wie letztes Mal" is stored.
const lastCookId = 'last-cook';

/// The day of the last cooking of the examples (noon, so no zone changes it).
final DateTime lastDay = DateTime.utc(2026, 12, 22, 12);

/// 560 kcal, 14 g F, 5 g gesättigt, 62 g KH, 9 g Zucker, 7 g Ballaststoffe,
/// 46 g E, 2,1 g Salz per portion.
const fullValues = NutritionFacts(
  kcal: 560,
  fat: 14,
  saturatedFat: 5,
  carbs: 62,
  sugar: 9,
  fiber: 7,
  protein: 46,
  salt: 2.1,
);

/// Only the four values of the line on top.
const fourValues = NutritionFacts(kcal: 560, fat: 14, carbs: 62, protein: 46);

/// A line of the last cooking: [index] counts from 1 in the recipe cooked.
RecipeLastCookLine cookedLine(
  String text,
  int index, {
  int? grams,
  RecipeLastCookLineState state = RecipeLastCookLineState.taken,
  String? swappedTo,
}) => RecipeLastCookLine(
  text: text,
  index: index,
  amount: grams,
  unit: grams == null ? null : TemplateIngredientUnit.gram,
  state: state,
  swappedTo: swappedTo,
);

/// The five lines of the Original as cooked: Rinderhack [hack] g (`null`:
/// as the Original makes it), Möhren [moehren] g, the Spitzkohl swapped to
/// [swapKohl], and the Kümmel in [kuemmel] ("Nicht wiegen" is no change).
List<RecipeLastCookLine> cookedLines({
  int? hack,
  int? moehren,
  String? swapKohl,
  RecipeLastCookLineState kuemmel = RecipeLastCookLineState.omitted,
}) => [
  cookedLine(lineHack, 1, grams: hack),
  cookedLine(lineKohl, 2, swappedTo: swapKohl),
  cookedLine(lineMoehren, 3, grams: moehren),
  cookedLine(lineZwiebel, 4),
  cookedLine(lineKuemmel, 5, state: kuemmel),
];

/// A last cooking of [versionId] (`null`: the Original) on [at], for [meals]
/// portions, with [perPortion] values per portion.
RecipeLastCook lastCook({
  String? versionId,
  DateTime? at,
  int meals = 4,
  NutritionFacts perPortion = fullValues,
  List<RecipeLastCookLine>? lines,
  String id = 'cook-1',
}) => RecipeLastCook(
  recipeId: recipeId,
  versionId: versionId,
  cookedAt: at ?? lastDay,
  cookingId: id,
  runPortions: meals,
  meals: [
    RecipeLastCookMeal(mealId: '$id-pan', portions: meals, inPieces: false),
  ],
  total: perPortion.scaled(meals.toDouble()),
  // Every line weighed, so the values carry no "≈" (ZS4).
  lines: lines ?? cookedLines(kuemmel: RecipeLastCookLineState.taken),
  steps: originalSteps,
  basePortions: 4,
);

/// The cooking of the examples: for 6, 850 g Rinderhack, 310 g Möhren, without
/// Kümmel, 560 kcal per portion; stored as "Wie letztes Mal".
RecipeLastCook sixCook({int hack = 850, String? swap, String? at}) => lastCook(
  versionId: lastCookId,
  meals: 6,
  lines: cookedLines(hack: hack, moehren: 310, swapKohl: swap),
);

/// The household of a test with [lastCooks] stored for `recipeId`; `raw`
/// documents that cannot be read are put next to them.
Future<ShownApp> openLastTimeHousehold(
  WidgetTester tester, {
  List<RecipeLastCook> lastCooks = const [],
  List<RecipeVersion> versions = const [],
  List<CookRun> runs = const [],
  bool keepDraft = true,
  bool unreadable = false,
  List<PreparedMeal>? recipes,
  List<Override> extra = const [],
  FakeCookRunRepository? cookRunRepository,
}) async {
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  final app = await tester.runAsync(() async {
    final store = await VersionStore.open();
    final repository = RecipeLastCookRepository(scope: store.scope);
    for (final last in lastCooks) {
      await repository.save(last);
    }
    if (unreadable) {
      await store.firestore
          .collection('households/h1/recipe_last_cooks')
          .doc('junk')
          .set({'payload': 'not readable'});
    }
    return await ShownApp.open(
      recipes: recipes ?? [pageOriginal()],
      versions: versions,
      runs: runs,
      store: store,
      keepDraft: keepDraft,
      cookRunRepository: cookRunRepository,
      extraOverrides: [
        shoppingListRepositoryProvider.overrideWithValue(shopping),
        recipeLastCookRepositoryProvider.overrideWithValue(repository),
        ...extra,
      ],
    );
  });
  return app!;
}

/// Opens the recipe page over [lastCooks]; [choose] is the Fassung chosen
/// before ("last-cook" for "Wie letztes Mal").
Future<PageApp> openLastTimePage(
  WidgetTester tester, {
  List<RecipeLastCook> lastCooks = const [],
  List<RecipeVersion> versions = const [],
  List<CookRun> runs = const [],
  String? choose,
  bool keepDraft = true,
  bool unreadable = false,
  List<PreparedMeal>? recipes,
}) async => await showPage(
  tester,
  await openLastTimeHousehold(
    tester,
    lastCooks: lastCooks,
    versions: versions,
    runs: runs,
    keepDraft: keepDraft,
    unreadable: unreadable,
    recipes: recipes,
  ),
  choose: choose,
);

final Finder button = find.byKey(key('recipe-version'));
final Finder values = find.byKey(key('recipe-values'));
final Finder note = find.byKey(key('recipe-values-note'));
final Finder table = nutritionTable;
final Finder difference = find.byKey(key('recipe-difference'));
final Finder lastEntry = find.byKey(key('recipe-version-last-cook'));
final Finder originalEntry = find.byKey(key('recipe-version-original'));

Finder row(int index) => find.byKey(key('recipe-ingredient-$index'));

Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(button);
  await settlePage(tester);
}

/// The raw documents of the last cookings, by id.
Future<Map<String, Map<String, dynamic>>> rawLastCooks(
  WidgetTester tester,
  ShownApp app,
) async => (await tester.runAsync(() async {
  final snapshot = await app.store.firestore
      .collection('households/h1/recipe_last_cooks')
      .get();
  return {for (final doc in snapshot.docs) doc.id: doc.data()};
}))!;
