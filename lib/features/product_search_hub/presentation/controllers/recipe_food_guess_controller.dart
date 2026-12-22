import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_guess_item.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

part 'recipe_food_guess_controller.g.dart';

/// Finds a food for a recipe line whose cook does not want to pick one
/// ("Egal, irgendeins"): the plain food of the search server's list, and
/// the AI only for what the list does not know. The state is loading while it
/// works and holds the error of a failed estimate.
@riverpod
class RecipeFoodGuessController extends _$RecipeFoodGuessController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// The food for the recipe line [ingredient] that needs [need] in [unit]
  /// of the food named [food]. The list is asked for every reading of the
  /// line ([cookLineFoodReadings]), only for [food] when the line names no
  /// amount. The AI is asked for [description] when the list has no such
  /// food, and for one measure of the line ([recipePieceDescription]) when
  /// neither the recipe ([pieceWeight]) nor the list know what one piece
  /// weighs. With [pieceWeightEstimated], [pieceWeight] is only the AI's
  /// estimate of the line ([recipePlainFoodAmount]).
  ///
  /// Returns null when the estimate failed or another guess runs.
  Future<RecipeFoodGuess?> guess({
    required String food,
    required String description,
    required String ingredient,
    required InventoryAmountUnit unit,
    required int need,
    int? pieceWeight,
    bool pieceWeightEstimated = false,
  }) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    final line = _read(ingredient);
    final plain = await _lookUp(
      line == null ? [food] : cookLineFoodReadings(ingredient, noun: food),
    );
    if (!ref.mounted) return null;
    final amount = plain == null
        ? null
        : lineAmount(
            food: plain,
            ingredient: ingredient,
            unit: unit,
            need: need,
            pieceWeight: pieceWeight,
            pieceWeightEstimated: pieceWeightEstimated,
          );
    if (plain != null && amount != null) {
      state = const AsyncData(null);
      return RecipePlainFoodGuess(plain, amount);
    }
    final estimate = await AsyncValue.guard(
      () => ref
          .read(foodEstimateRepositoryProvider)
          .loadEstimate(
            description: plain == null || line == null
                ? description
                : recipePieceDescription(line),
            photos: const [],
          ),
    );
    if (!ref.mounted) return null;
    state = estimate;
    final value = estimate.value;
    if (value == null) return null;
    // Of a plain food the estimate only says what one piece weighs.
    return plain == null
        ? RecipeEstimatedFoodGuess(value)
        : RecipePlainFoodGuess(
            plain,
            GenericFoodPieces(need, value.portionGrams.roundToDouble()),
          );
  }

  /// What the recipe line [ingredient] takes of the plain [food]
  /// ([recipePlainFoodAmount]); null when nobody here knows the weight of one
  /// piece. [pieceWeightEstimated] is that of [guess].
  GenericFoodAmount? lineAmount({
    required GenericFood food,
    required String ingredient,
    required InventoryAmountUnit unit,
    required int need,
    int? pieceWeight,
    bool pieceWeightEstimated = false,
  }) => recipePlainFoodAmount(
    food: food,
    unit: unit,
    need: need,
    pieceWeight: pieceWeight,
    pieceWeightEstimated: pieceWeightEstimated,
    countsPieces: recipeLineCountsPieces(ingredient, _read(ingredient)),
  );

  TemplateIngredientRequirement? _read(String ingredient) =>
      parseIngredientExactly(
        ref.read(templateIngredientParserProvider),
        ingredient,
      );

  // The plain food of the first of [names] the list has; null when it has
  // none or the server does not answer, so that the AI is asked.
  Future<GenericFood?> _lookUp(List<String> names) async {
    try {
      return await ref.read(genericFoodRepositoryProvider).loadFood(names);
    } on Object catch (error) {
      // Only the type: the error can quote a name (GF14).
      log(
        'Plain food lookup failed: ${error.runtimeType}',
        name: 'RecipeFoodGuessController',
      );
      return null;
    }
  }
}
