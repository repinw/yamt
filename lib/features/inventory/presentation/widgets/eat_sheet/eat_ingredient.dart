import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';

/// A [total] of a meal's food as the list shows it: unknown when the food's
/// label lacks the value ([per100]) and nothing was counted.
double? eatListedValue(double? total, double? per100) =>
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

/// The picture of [food] in its ingredient row.
Widget eatIngredientPicture(EatFoodPicture food) => AppItemPicture(
  name: food.name,
  icon: food.icon,
  imageUrl: food.imageUrl,
  imageBytes: food.imageBytes,
  fillsFrame: true,
);
