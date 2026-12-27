import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_meal.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_portion_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

/// What the end screen shows of [finished]: each meal served in pieces or in
/// portions, with the grams of one as [meals] of "Fertig gekocht" say them
/// and the nutrition of one serving.
KochmodusDone kochmodusDone(
  CookFinishSummary finished,
  CookRun run,
  List<KochmodusMealView> meals,
) {
  final grams = {
    for (final meal in meals) cookMealId(run, meal.potId): meal.gramsEach,
  };
  return (
    meals: [
      for (final meal in finished.meals)
        (
          id: meal.id,
          name: meal.name,
          count: meal.totalPortions,
          serving: meal.isServedInPieces
              ? KochmodusServing.piece
              : KochmodusServing.portion,
          grams: grams[meal.id],
          perServing: _perServing(meal),
        ),
    ],
    inCookbook: finished.inCookbook,
    recipeId: finished.recipeId,
  );
}

// The nutrition of one serving of [meal]; `null` when it has no energy.
KochmodusPortionNutrition? _perServing(PreparedMeal meal) {
  final count = meal.totalPortions;
  if (count <= 0) return null;
  final kcal = (meal.totalKcal / count).round();
  if (kcal <= 0) return null;
  return (
    kcal: kcal,
    protein: (meal.totalProtein / count).round(),
    carbs: (meal.totalCarbs / count).round(),
    fat: (meal.totalFat / count).round(),
  );
}
