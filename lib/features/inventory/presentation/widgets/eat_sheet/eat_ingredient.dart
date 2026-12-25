import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';

/// One row of the ingredient list: a food with its amount and what that
/// amount holds. The actions are set only where the page has them.
class EatIngredient {
  /// Creates the row of [food].
  const new({
    required this.id,
    required this.food,
    required this.amount,
    required this.kcal,
    required this.fat,
    required this.carbs,
    required this.protein,
    this.note,
    this.noteKey,
    this.onTap,
    this.onAmountTap,
    this.onRemove,
    this.removeKey,
    this.removeTooltip,
    this.isOpen = false,
    this.editor,
    this.errorText,
  });

  /// Names the row in its keys.
  final String id;

  /// Name and picture.
  final EatFoodPicture food;

  /// The amount with its unit, such as "240 g".
  final String amount;

  /// Calories of the amount, or null when unknown.
  final double? kcal;

  /// Fat of the amount in g, or null when unknown.
  final double? fat;

  /// Carbs of the amount in g, or null when unknown.
  final double? carbs;

  /// Protein of the amount in g, or null when unknown.
  final double? protein;

  /// Note under the row, such as missing values.
  final String? note;

  /// Key of [note].
  final Key? noteKey;

  /// Opens or closes [editor].
  final VoidCallback? onTap;

  /// Called when the amount is tapped, to type it.
  final VoidCallback? onAmountTap;

  /// Takes the food out.
  final VoidCallback? onRemove;

  /// Key of the button of [onRemove]; without one it is named after [id].
  final Key? removeKey;

  /// Tooltip of the button of [onRemove].
  final String? removeTooltip;

  /// Whether [editor] shows.
  final bool isOpen;

  /// Controls of the amount under the open row.
  final Widget? editor;

  /// Why the amount is not valid, shown under the row.
  final String? errorText;
}

/// A [total] of a meal's food as the list shows it: unknown when the food's
/// label lacks the value ([per100]) and nothing was counted.
double? eatListedValue(double total, double? per100) =>
    per100 == null && total == 0 ? null : total;

/// [ids] for the rows of one list: a second row with the same id gets its
/// position, so keys stay unique.
List<String> eatRowIds(List<String> ids) => [
  for (final (index, id) in ids.indexed)
    if (ids.where((other) => other == id).length > 1) '$id#$index' else id,
];

/// The picture of the food called [name], with what is known about it.
EatFoodPicture eatFoodPicture(String name, {String? imageUrl, String? icon}) =>
    (name: name, imageUrl: imageUrl, imageBytes: null, icon: icon);
