import 'package:material_ui/material_ui.dart';

/// A button at the right end of an ingredient row, such as the x that takes
/// the ingredient out.
typedef AppIngredientButton = ({
  Key? key,
  IconData icon,
  String tooltip,
  VoidCallback? onPressed,
});

/// One ingredient of a recipe, a cooking or a meal, as its row shows it: the
/// food with its amount and what that amount holds. The page sets only what
/// its rows have.
class AppIngredient {
  /// Creates the ingredient called [name].
  const new({
    required this.id,
    required this.name,
    required this.picture,
    this.key,
    this.amount,
    this.kcal,
    this.fat,
    this.carbs,
    this.protein,
    this.isEstimated = false,
    this.isLeftOut = false,
    this.state,
    this.stateWarns = false,
    this.badge,
    this.notes = const [],
    this.noteKey,
    this.warning,
    this.opens = false,
    this.arrowKey,
    this.onTap,
    this.onAmountTap,
    this.buttons = const [],
    this.below,
  });

  /// Names the row in its keys; no two rows of a list share it.
  final String id;

  /// Key of the row; without one it is named after [id].
  final Key? key;

  /// Name of the food.
  final String name;

  /// Picture of the food; it fills the frame it gets.
  final Widget picture;

  /// The amount with its unit, such as "240 g" or "≈ 20 g"; null when the
  /// line names none.
  final String? amount;

  /// Calories of the amount, or null when unknown.
  final double? kcal;

  /// Fat of the amount in g, or null when unknown.
  final double? fat;

  /// Carbs of the amount in g, or null when unknown.
  final double? carbs;

  /// Protein of the amount in g, or null when unknown.
  final double? protein;

  /// Whether the values are estimated: "≈" stands before the kcal.
  final bool isEstimated;

  /// Whether the ingredient is left out: struck through, pale, no values.
  final bool isLeftOut;

  /// Where the line stands in a cooking, such as "bereit".
  final String? state;

  /// Whether [state] warns, such as when too little is there.
  final bool stateWarns;

  /// Mark on the top right corner of the picture.
  final Widget? badge;

  /// Lines under the values, such as "statt rote Paprika".
  final List<String> notes;

  /// Key of the first of [notes].
  final Key? noteKey;

  /// What is missing of the ingredient, a line under the [notes] in the
  /// color of a warning.
  final String? warning;

  /// Whether a tap on the row opens something; the row then has an arrow.
  final bool opens;

  /// Key of the arrow.
  final Key? arrowKey;

  /// Called when the row is tapped.
  final VoidCallback? onTap;

  /// Called when the amount is tapped, to change it; it is underlined then.
  final VoidCallback? onAmountTap;

  /// Buttons at the right end.
  final List<AppIngredientButton> buttons;

  /// What stands under the row, such as the field of its amount.
  final Widget? below;

  /// Whether the row shows a value.
  bool get hasValues =>
      !isLeftOut && [kcal, fat, carbs, protein].nonNulls.isNotEmpty;
}
