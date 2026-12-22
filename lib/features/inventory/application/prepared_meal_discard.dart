import 'package:yamt/features/inventory/application/'
    'prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_writer.dart';

/// Throws portions of prepared meals away.
class PreparedMealDiscard {
  /// Creates the workflow.
  const new({required this._writer});

  final PreparedMealWriter _writer;

  /// Takes [discardedPortions] out of the meal; a meal with no portion left
  /// is deleted. Returns whether it was saved.
  Future<bool> throwAwayPreparedMeal({
    required String mealId,
    required num discardedPortions,
  }) async {
    if (discardedPortions <= 0) {
      _writer.logMessage(
        'throwAwayPreparedMeal(): invalid discardedPortions='
        '$discardedPortions',
      );
      return false;
    }

    _writer.logMessage(
      'throwAwayPreparedMeal(): starting '
      '(mealId=$mealId, discardedPortions=$discardedPortions)',
    );
    final currentMeals = await _writer.loadMeals();
    final mealIndex = currentMeals.indexWhere((meal) => meal.id == mealId);
    if (mealIndex < 0) {
      _writer.logMessage('throwAwayPreparedMeal(): meal not found ($mealId)');
      return false;
    }

    final meal = currentMeals[mealIndex];
    if (discardedPortions > meal.remainingPortions) {
      _writer.logMessage(
        'throwAwayPreparedMeal(): discardedPortions exceed remaining '
        '($discardedPortions > ${meal.remainingPortions})',
      );
      return false;
    }

    final nextMeals = applyPreparedMealPortionReduction(
      currentMeals: currentMeals,
      mealIndex: mealIndex,
      removedPortions: discardedPortions,
      updatedAt: _writer.buildNow(),
    );
    return await _writer.saveMeals(
      previousMeals: currentMeals,
      nextMeals: nextMeals,
    );
  }
}
