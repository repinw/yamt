import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// What "Egal, irgendeins" found for a recipe line.
sealed class RecipeFoodGuess {
  const new();
}

/// The plain food of the search server's list and how much of it the line
/// takes.
final class RecipePlainFoodGuess extends RecipeFoodGuess {
  /// Creates the guess.
  const new(this.food, this.amount);

  /// The plain food.
  final GenericFood food;

  /// What the line takes of it.
  final GenericFoodAmount amount;
}

/// The AI estimate of a food that the list does not have.
final class RecipeEstimatedFoodGuess extends RecipeFoodGuess {
  /// Creates the guess.
  const new(this.estimate);

  /// The estimate.
  final FoodEstimate estimate;
}

/// What a recipe line that needs [need] in [unit] takes of the plain [food]:
/// grams or ml in the unit of the food, 1 ml as 1 g, or pieces. One piece
/// weighs [pieceWeight] of the recipe, else, when the line counts pieces
/// ([countsPieces]), what the food's counted portion holds.
///
/// Null when nobody here knows the weight of one piece.
GenericFoodAmount? recipePlainFoodAmount({
  required GenericFood food,
  required InventoryAmountUnit unit,
  required int need,
  required bool countsPieces,
  int? pieceWeight,
}) {
  if (unit != InventoryAmountUnit.piece) {
    return GenericFoodMeasure(need.toDouble());
  }
  final weight =
      pieceWeight?.toDouble() ??
      (countsPieces ? genericFoodCountedPiece(food.portions)?.amount : null);
  return weight == null ? null : GenericFoodPieces(need, weight);
}

/// Whether the recipe line [ingredient], read as [line] by the ingredient
/// parser, counts pieces of its food ("2 große Eier") and not a measure of it
/// ("2 Scheiben Baguette", "1 Stange Lauch"): a measure is one the line's
/// reading knows, or a capitalized word ahead of the food's name.
bool recipeLineCountsPieces(
  String ingredient,
  TemplateIngredientRequirement? line,
) {
  if (line == null) return true;
  if (!line.allowsDirectPieceInventoryMatch ||
      cookTextMeasure(line.name) != null) {
    return false;
  }
  final foodStart = line.name.indexOf(cookLineFoodName(ingredient));
  return foodStart <= 0 ||
      !line.name.substring(0, foodStart).split(' ').any(_capitalized.hasMatch);
}

/// What the AI is asked for when only the weight of one piece of the recipe
/// line [line] is missing: one of its measure ("1 Scheiben Baguette"), so
/// that it weighs one slice and not a whole portion.
String recipePieceDescription(TemplateIngredientRequirement line) =>
    ['1', ?line.countMeasureLabel, line.name].join(' ');

/// The estimated food for a recipe line whose cook does not want to pick
/// one ("Egal, irgendeins"): exactly what the line needs, [need] in [unit],
/// with the typical values of [estimate]. Pieces weigh [pieceWeight], else
/// the estimated portion.
///
/// Returns the item and its stock in stored units.
({InventoryItem item, int amount}) recipeGuessItem({
  required InventoryItem baseItem,
  required FoodEstimate estimate,
  required String description,
  required InventoryAmountUnit unit,
  required int need,
  int? pieceWeight,
}) {
  final piece = pieceWeight ?? estimate.portionGrams.round();
  final grams = unit == InventoryAmountUnit.piece ? need * piece : need;
  final item = buildFoodEstimateItem(
    baseItem: baseItem,
    estimate: estimate,
    level: FoodEstimateLevel.normal,
    grams: grams,
    description: description,
  );
  switch (unit) {
    case InventoryAmountUnit.gram:
      return (item: item, amount: need);
    case InventoryAmountUnit.milliliter:
      // The estimate counts per 100 g; for a liquid that is near per 100 ml.
      return (
        item: item.withResolvedAmount(
          weight: '$need ${unit.code}',
          parsedAmount: InventoryAmountParseResult(amount: need, unit: unit),
          quantity: item.quantity,
        ),
        amount: need,
      );
    case InventoryAmountUnit.piece:
      final amount = need * inventoryPieceAmountScale;
      return (
        item: item
            .withResolvedAmount(
              weight: '$need ${unit.code}',
              parsedAmount: InventoryAmountParseResult(
                amount: amount,
                unit: unit,
                scale: inventoryPieceAmountScale,
              ),
              quantity: item.quantity,
            )
            .copyWith(
              servingQuantity: piece.toDouble(),
              servingQuantityUnit: InventoryAmountUnit.gram.code,
            ),
        amount: amount,
      );
  }
}

/// What "Egal, irgendeins" asks the estimate for: [food], the name the pick
/// asks for, with the addition in brackets of the recipe line [ingredient]
/// ("Frischkäse (Doppelrahmstufe)"). Without it when [food] has brackets of
/// its own or the addition is empty or names an amount ("(à 400 g)").
String recipeGuessDescription(String food, String? ingredient) {
  final addition = _addition.firstMatch(ingredient ?? '')?[1]?.trim() ?? '';
  return addition.isEmpty || food.contains('(') || addition.contains(_digit)
      ? food
      : '$food ($addition)';
}

final _capitalized = RegExp('^[A-ZÄÖÜ]');
final _addition = RegExp(r'\(([^)]*)\)');
final _digit = RegExp(r'\d');
