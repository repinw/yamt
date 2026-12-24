import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// What the text of [line] says for this cooking (`cookLineNeed` turns it into
/// what the cooking needs): a recipe line for the run's portions of its base
/// portions, a line the cook typed or said as written, whatever the portions.
/// See [readCookLineText]. Every place that reads a line of a run reads it
/// through here.
TemplateIngredientRequirement? parseKochmodusLine(
  TemplateIngredientParser parser,
  CookRun run,
  CookRunLine line,
) {
  final recipe = line.origin == CookLineOrigin.recipe;
  return readCookLineText(
    parser,
    line.text,
    selectedPortions: recipe ? run.portions : 1,
    basePortions: recipe ? run.basePortions : 1,
  );
}

/// What [text] says for [selectedPortions] of [basePortions] portions, read
/// by [parseIngredientExactly] from its normal form (`normalizeCookLineText`):
/// the amount rounded for labels and whole units, at least 1, with the exact
/// quantity of a line in pieces or spoons, and no count of packs. A scoop out
/// of a pack (`cookTextScoop`) reads like a spoon: it shows and scales, and
/// only a piece weight says what it takes. `null` when it names no amount that
/// can be read, and for a pinch (`cookTextIsPinch`).
TemplateIngredientRequirement? readCookLineText(
  TemplateIngredientParser parser,
  String text, {
  int selectedPortions = 1,
  int basePortions = 1,
}) {
  if (cookTextIsPinch(text)) return null;
  final read = parseIngredientExactly(
    parser,
    text,
    selectedPortions: selectedPortions,
    basePortions: basePortions,
  );
  // The parser takes a measure it does not know for a part of the food.
  final scoop = read == null || read.countMeasureLabel != null
      ? null
      : cookTextScoop(read.name);
  if (read == null || scoop == null) return read;
  return TemplateIngredientRequirement(
    amount: read.amount,
    unit: read.unit,
    name: scoop.food,
    countMeasureLabel: scoop.measure,
    allowsDirectPieceInventoryMatch: false,
    exactQuantity: read.exactQuantity,
  );
}

/// [line] as the page and the shopping list show it for [need]: "500 g Hack",
/// "2 Zwiebeln", "1/2 Zitrone", "1,5 EL Öl". Its own text without [need].
String cookLineLabel(CookRunLine line, TemplateIngredientRequirement? need) =>
    switch (need) {
      null => line.text.trim(),
      TemplateIngredientRequirement(unit: TemplateIngredientUnit.piece) => [
        ingredientQuantityText(need),
        if (need.countMeasureLabel?.trim() case final measure?
            when measure.isNotEmpty)
          measure,
        need.name,
      ].join(' '),
      _ => '${need.amount} ${need.unit.code} ${need.name}',
    };

/// [need] with the food [food] in place of the one it names; a measure in its
/// name stays ("Dose Mais").
TemplateIngredientRequirement cookNeedWithFood(
  TemplateIngredientRequirement need,
  String food,
) => TemplateIngredientRequirement(
  amount: need.amount,
  unit: need.unit,
  name: cookLineWithFood(need.name, food),
  countMeasureLabel: need.countMeasureLabel,
  packageCountLabel: need.packageCountLabel,
  allowsDirectPieceInventoryMatch: need.allowsDirectPieceInventoryMatch,
  exactQuantity: need.exactQuantity,
);

/// [cookLineLabel] of [line] in the cooking [run], with the line's swap in
/// place of its own food.
String cookRunLineLabel(
  CookRun run,
  CookRunLine line,
  TemplateIngredientRequirement? need,
) => switch ((run.swapOf(line.id), need)) {
  (null, _) => cookLineLabel(line, need),
  (_, null) => cookRunLineText(run, line).trim(),
  (final food?, final need?) => cookLineLabel(
    line,
    cookNeedWithFood(need, food),
  ),
};
