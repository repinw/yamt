import 'dart:math' as math;

import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';

/// What a cook can do with a Vorrat meal.
enum PreparedMealAction {
  /// Log portions of the meal into the diary.
  eat,

  /// Plan portions of the meal for a later day.
  plan,

  /// Change the meal's ingredients in the editor.
  editIngredients,

  /// Weigh the food again and give the meal a new weight.
  changeWeight,

  /// Divide the cooked meal into another number of portions.
  split,
}

/// Portions that differ by less than this are the same: eating by grams and
/// giving it back leaves rounding rests, such as 5.999999999999999 of 6.
const preparedMealPortionRest = 1e-9;

/// The one place that decides what a Vorrat meal allows now. Sheets, the
/// Kochbuch, the diary and the commit store ask here instead of combining
/// the meal's flags themselves.
extension PreparedMealRules on PreparedMeal {
  /// Whether [action] is allowed now.
  ///
  /// A meal with open rows has unknown nutrition, so it cannot be eaten;
  /// it can be planned only as a reminder without kcal
  /// (`CalorieEntry.nutritionPending`). A meal in the pot can be planned as
  /// a share of the pot, but eaten only after "Gekocht" gives it portions.
  /// Ingredients stay editable until the first portion is gone. A weight is
  /// set at "Gekocht" and can change afterwards while food is left; pieces
  /// split the nutrients by count, so they have no weight. A cooked meal is
  /// divided anew only while every portion of it is still there and no row is
  /// open.
  bool allows(PreparedMealAction action) => switch (action) {
    PreparedMealAction.eat =>
      !isInPot && !hasPendingRecipeIngredients && !isDepleted,
    PreparedMealAction.plan => !isDepleted,
    PreparedMealAction.editIngredients => hasEveryPortion,
    PreparedMealAction.changeWeight =>
      finalNetWeight != null &&
          !isInPot &&
          !isServedInPieces &&
          !isDepleted &&
          totalPortions >= 1,
    PreparedMealAction.split =>
      !isInPot &&
          !hasPendingRecipeIngredients &&
          !isServedInPieces &&
          totalPortions >= 1 &&
          hasEveryPortion,
  };

  /// Whether the meal was combined from Vorrat foods and waits for its
  /// "Gekocht" step. A meal cooked from a Vorlage keeps its recipe
  /// ingredients; a combined meal has none. Once cooked, on this or another
  /// device, it is a plain meal.
  bool get isCombined => isInPot && recipeIngredients.isEmpty;

  /// Grams of the meal's ingredients, or `null` when one is not counted in
  /// grams. Nothing evaporates from a combined meal, so they are its weight.
  int? get ingredientsGrams =>
      components.every(
        (component) => component.usedUnit == InventoryAmountUnit.gram,
      )
      ? perHundredAmountBasis
      : null;

  /// Whether the meal's weight is only the sum of its ingredients
  /// ([ingredientsGrams]), so that it follows them when they change. That is
  /// a meal without recipe ingredients that is out of the pot, in portions,
  /// not from the cooking mode, never weighed in a pot, and whose weight is
  /// that sum. No weight counts as the sum while an ingredient is not in
  /// grams.
  bool get hasIngredientsSumWeight =>
      recipeIngredients.isEmpty &&
      !isInPot &&
      !isServedInPieces &&
      fromCookingMode != true &&
      potWeighing == null &&
      potTareWeight == null &&
      finalNetWeight == ingredientsGrams;

  /// Portions that are gone from the meal.
  num get consumedPortions => math.max(0, totalPortions - remainingPortions);

  /// The meal made into [portions] portions, as the meal editor saves it:
  /// what was eaten stays eaten. While every portion is there, a weighing
  /// stays and counts the new portions, as with [withPortionsSplit]. With
  /// portions eaten, a new number of portions voids it.
  PreparedMeal withTotalPortions(int portions) => copyWith(
    totalPortions: portions,
    // Every portion there stays every portion, without a rounding rest.
    remainingPortions: hasEveryPortion ? portions : portions - consumedPortions,
    potWeighing: portions == totalPortions
        ? potWeighing
        : (hasEveryPortion ? _weighingDividedInto(portions) : null),
  );

  /// What the whole meal weighs, also with portions eaten, once the meal
  /// editor saved it with [portions] portions: from its pot weighing when the
  /// save keeps one, else its weight from "Gekocht". Null when it has no
  /// weight then, or when its weight follows its ingredients
  /// ([hasIngredientsSumWeight]).
  double? editedWholeWeight(int portions) {
    // Asked of this meal, not of the one with new portions, as the save
    // does: new portions can void the weighing, which must not turn the
    // weight into a sum.
    if (hasIngredientsSumWeight) {
      return null;
    }
    final saved = withTotalPortions(portions);
    // Not from remainingNetWeight, which is rounded to whole grams: scaled
    // up to all portions, the rounding would show.
    return switch (saved.potWeighing) {
      final weighing? when weighing.remainingPortions > 0 =>
        weighing.netWeight * saved.totalPortions / weighing.remainingPortions,
      _ => saved.finalNetWeight?.toDouble(),
    };
  }

  /// Whether every portion of the meal is there, up to a rounding rest
  /// ([preparedMealPortionRest]).
  bool get hasEveryPortion => _coversEveryPortion(remainingPortions);

  bool _coversEveryPortion(num portions) =>
      totalPortions - portions < preparedMealPortionRest;

  /// Whether [action] is allowed now for [portions] of the meal.
  bool allowsPortions(PreparedMealAction action, num portions) =>
      portions > 0 && allows(action) && portions <= remainingPortions;

  /// Whether the meal still waits for the cook: in the pot or with open
  /// rows, and not eaten up.
  bool get isOpen =>
      (isInPot || hasPendingRecipeIngredients) && remainingPortions > 0;

  /// The meal after [portions] left it at [at], never below zero. Negative
  /// [portions] come back.
  PreparedMeal withPortionsTaken(num portions, DateTime at) => copyWith(
    remainingPortions: math.max(0, remainingPortions - portions),
    updatedAt: at,
  );

  /// The meal after [portions] were eaten for [eatenAt], written at [at].
  /// lastEatenAt moves forward to [eatenAt], never back, like a food's
  /// lastConsumedAt.
  PreparedMeal withPortionsEaten(
    num portions, {
    required DateTime at,
    required DateTime eatenAt,
  }) {
    final last = lastEatenAt;
    return withPortionsTaken(portions, at).copyWith(
      lastEatenAt: last != null && last.isAfter(eatenAt) ? last : eatenAt,
    );
  }

  /// The meal after [portions] came back at [at]. A meal with every portion
  /// left again forgets when it was eaten, and a rounding rest goes with it.
  PreparedMeal withPortionsReturned(num portions, DateTime at) {
    final restored = withPortionsTaken(-portions, at);
    if (!restored.hasEveryPortion) return restored;
    final over = restored.remainingPortions - totalPortions;
    return restored.copyWith(
      remainingPortions: over < preparedMealPortionRest
          ? totalPortions
          : restored.remainingPortions,
      lastEatenAt: null,
    );
  }

  /// The meal divided at [at] into [portions] portions, all of them left.
  /// The food, its nutrients and its weight stay. A weighing counts grams
  /// per portion left, so its portions turn into new ones.
  PreparedMeal withPortionsSplit(int portions, DateTime at) => copyWith(
    totalPortions: portions,
    remainingPortions: portions,
    potWeighing: _weighingDividedInto(portions),
    updatedAt: at,
  );

  /// The weighing of a meal with every portion there, once it makes
  /// [portions] portions: the same grams of food for the new portions.
  PreparedMealPotWeighing? _weighingDividedInto(int portions) =>
      switch (potWeighing) {
        final weighing? => PreparedMealPotWeighing(
          netWeight: weighing.netWeight,
          weighedAt: weighing.weighedAt,
          // Every portion weighed stays every portion, without a rounding
          // rest.
          remainingPortions: _coversEveryPortion(weighing.remainingPortions)
              ? portions
              : weighing.remainingPortions * portions / totalPortions,
        ),
        null => null,
      };

  /// The meal with [grams] of food left at [at], as the pot weighs it on
  /// the eat page: grams per portion and per 100 g count from the weighing,
  /// and the meal's weight from "Gekocht" stays.
  PreparedMeal withFoodWeighed(int grams, DateTime at) => copyWith(
    potWeighing: PreparedMealPotWeighing(
      netWeight: grams,
      weighedAt: at,
      remainingPortions: remainingPortions,
    ),
    updatedAt: at,
  );

  /// The meal with [grams] of food left at [at] for [portions] portions,
  /// weighed again, for example cold the next morning.
  ///
  /// [portions] are the portions left when the cook weighed, which can be
  /// more than are left now when someone ate in the meantime. The weighing
  /// ties the grams to them, so grams per portion and per 100 g count from
  /// it. The meal's weight becomes what the whole meal weighs: [grams]
  /// scaled from [portions] to all portions. The nutrients of the meal and
  /// of each portion stay, and so do diary entries made from it.
  PreparedMeal withWeightLeft(int grams, num portions, DateTime at) => copyWith(
    potWeighing: PreparedMealPotWeighing(
      netWeight: grams,
      weighedAt: at,
      remainingPortions: portions,
    ),
    finalNetWeight: (grams * totalPortions / portions).round(),
    updatedAt: at,
  );
}

/// The portions of [meal] that [plan] eats: the same share of the meal as
/// when it was planned. A meal planned in the pot was one portion then and
/// has its real portions now.
num preparedMealPlanShare(CalorieEntry plan, PreparedMeal meal) {
  final planned = plan.bundleConsumedPortions ?? 0;
  final plannedTotal = plan.bundleTotalPortions;
  if (plannedTotal == null || plannedTotal <= 0) {
    return planned;
  }
  return planned * meal.totalPortions / plannedTotal;
}

/// The share of [meal] that [plan] takes, in whole portions of the meal as
/// it is now, or null when that share is no whole number of portions.
///
/// The meal may have been portioned anew since the plan was made, so the
/// planned portions scale by the meal's portions now over those then.
int? preparedMealPlanPortions(CalorieEntry plan, PreparedMeal meal) {
  final planned = plan.bundleConsumedPortions;
  final plannedTotal = plan.bundleTotalPortions ?? 0;
  if (planned == null || plannedTotal <= 0 || meal.totalPortions < 2) {
    return null;
  }
  final portions = planned * meal.totalPortions / plannedTotal;
  final whole = portions.round();
  return whole >= 1 && (portions - whole).abs() < preparedMealPortionRest
      ? whole
      : null;
}

/// The most portions of [meal] a plan that takes [planned] portions can be
/// changed to. Plans reserve no portions, so a plan can take what is left,
/// and never less than it has.
int preparedMealPlanMaxPortions(PreparedMeal meal, int planned) =>
    math.max(planned, meal.remainingPortions.floor());
