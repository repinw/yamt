import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// Turns a Vorrat meal into a cookbook template.
extension PreparedMealTemplateCopy on PreparedMeal {
  /// Whether this meal can become a template: it has a name, at least one
  /// ingredient, and at least one portion.
  bool get canBeTemplate =>
      name.trim().isNotEmpty && components.isNotEmpty && totalPortions >= 1;

  /// A template with [id] that keeps this meal's ingredients and amounts,
  /// with every portion left, never eaten, without the last pot weighing and
  /// without the mark of the cooking mode.
  PreparedMeal asTemplate({required String id, required DateTime now}) =>
      copyWith(
        id: id,
        name: name.trim(),
        remainingPortions: totalPortions,
        potWeighing: null,
        fromCookingMode: false,
        lastEatenAt: null,
        createdAt: now,
        updatedAt: now,
      );
}
