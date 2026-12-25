// Fixtures of the tests of what the recipe page shows (#1028, step 3): the
// Fassungen the criteria name, a Vorrat item with values, and the cooking
// that starts from a recipe or a Fassung. Only code that exists.
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import 'version_harness.dart';

/// The id of the example recipe.
const recipeId = 'recipe-1';

/// "Mit Hähnchenhack": a Fassung with FEWER lines than the Original (the
/// Kümmel is gone, the Hack is another), for 4 portions. Its estimate has a
/// value per line, different from the Original's at every index: 920 kcal,
/// so 230 per portion (the Original: 332).
const hackLines = [
  '500 g Hähnchenhack',
  '800 g Spitzkohl',
  '200 g Möhren',
  '1 Zwiebel',
];
const hackSteps = ['Das Hack anbraten.', 'Kohl und Möhren dazugeben.'];
const hackValues = [600.0, 200.0, 80.0, 40.0];

/// "Mit Reis": a Fassung with MORE lines than the Original, the new line in
/// front, for 6 portions. 1698 kcal, so 283 per portion.
const reisLines = [
  '100 g Reis',
  '500 g Rinderhack',
  '800 g Spitzkohl',
  '200 g Möhren',
  '1 Zwiebel',
  '1 TL Kümmel',
];
const reisValues = [370.0, 1000.0, 200.0, 80.0, 40.0, 8.0];

/// A Fassung of the example recipe with [lines]. It has an estimate for them
/// unless [estimated] is false: with the kcal of [values] per line, or only
/// [kcalPerPortion] for the whole portion, as one typed by hand has.
RecipeVersion fassung(
  String id, {
  required List<String> lines,
  int portions = 4,
  List<String>? steps,
  List<double>? values,
  double? kcalPerPortion,
  bool estimated = true,
  DateTime? createdAt,
  String of = recipeId,
}) {
  final base = originalRecipe().copyWith(
    id: of,
    recipeIngredients: lines,
    recipeInstructions: steps ?? originalSteps,
    totalPortions: portions,
    remainingPortions: portions,
    ignoredRecipeIngredients: lines.contains(lineKuemmel)
        ? const [lineKuemmel]
        : const <String>[],
    recipeEstimate: estimated
        ? estimateOf(
            lines,
            portions,
            values: values,
            kcalPerPortion: kcalPerPortion,
          )
        : null,
    recipeAiAssignment: null,
  );
  return versionOf(
    base,
    id: id,
    name: id,
    createdAt: createdAt,
    originals: [
      for (final line in lines)
        if (originalLines.contains(line)) line else null,
    ],
  );
}

RecipeVersion hackVersion({String id = 'v-hack', bool estimated = true}) =>
    fassung(
      id,
      lines: hackLines,
      steps: hackSteps,
      values: hackValues,
      estimated: estimated,
    );

RecipeVersion reisVersion({String id = 'v-reis', DateTime? createdAt}) =>
    fassung(
      id,
      lines: reisLines,
      portions: 6,
      values: reisValues,
      createdAt: createdAt,
    );

/// The Vorrat item [id] of 1 kg with the given values per 100 g; a value
/// that is `null` is unknown on the item.
InventoryItem vorratItem(
  String id, {
  required double? kcal,
  required double? protein,
  required double? carbs,
  required double? fat,
  double? sugar,
}) => InventoryItem.create(
  id: id,
  name: 'Food $id',
  entryDate: DateTime.utc(2026, 12),
  storeName: 'Store',
  quantity: 1,
  initialAmount: 1000,
  currentAmount: 1000,
  amountUnit: InventoryAmountUnit.gram,
  nutrition: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: kcal,
    per100Protein: protein,
    per100Carbs: carbs,
    per100Fat: fat,
    per100Sugar: sugar,
  ),
);

/// Takes [grams] of the Vorrat item [itemId].
LineAssigned takes(String itemId, int grams) =>
    LineAssigned([ItemTake(itemId: itemId, amount: grams)]);

/// The cooking of the example recipe as the start service makes it: one line
/// `line-<index>` for each of [lines] (the recipe's own, in this order), open
/// unless [settle] has its index, and the steps and base portions it started
/// with. [versionId] is the Fassung it started with, `null` for the
/// Original; [swaps] names the swapped food by line index; [extra] are lines
/// the cooking added itself.
CookRun runOf(
  List<String> lines, {
  String? versionId,
  List<String> steps = originalSteps,
  int basePortions = 4,
  int? portions,
  Map<int, LineSettlement> settle = const {},
  Map<int, String> swaps = const {},
  List<CookRunLine> extra = const [],
  List<String> ignored = const [],
}) => CookRun(
  id: 'recipe-$recipeId',
  kind: CookRunKind.recipe,
  step: CookRunStep.assign,
  recipeId: recipeId,
  name: 'Hack-Spitzkohl-Pfanne mit Reis',
  imageAssetId: null,
  imageUrl: null,
  basePortions: basePortions,
  portions: portions ?? basePortions,
  steps: steps,
  startedBy: 'uid-1',
  startedByName: 'Ada',
  startedAt: DateTime.utc(2026, 12, 23, 11),
  lines: [
    for (final (i, text) in lines.indexed)
      CookRunLine(
        id: 'line-$i',
        text: text,
        origin: CookLineOrigin.recipe,
        conversion: null,
        amount: null,
        amountPortions: null,
        amountUnit: null,
        // As the real start sets it (`recipeDraft`): what the recipe ignores
        // ([ignored]) starts left out.
        settlement:
            settle[i] ??
            (ignored.contains(text) ? const LineIgnored() : const LineOpen()),
        weighed: null,
        potId: null,
        addedItemIds: const [],
      ),
    ...extra,
  ],
  pots: null,
  withGuide: false,
  guideStep: 0,
  timers: const [],
  meals: const [],
  toCookbook: false,
  droppedItemIds: const [],
  versionId: versionId,
  swaps: {for (final e in swaps.entries) 'line-${e.key}': e.value},
  originals: {
    if (versionId != null)
      for (final (i, text) in lines.indexed)
        'line-$i': originalLines.contains(text) ? text : null,
  },
);

/// A line that the cooking added itself ("+ Zutat").
CookRunLine addedLine(String id, String text) => CookRunLine(
  id: id,
  text: text,
  origin: CookLineOrigin.added,
  conversion: null,
  amount: null,
  amountPortions: null,
  amountUnit: null,
  settlement: const LineOpen(),
  weighed: null,
  potId: null,
  addedItemIds: const [],
);
