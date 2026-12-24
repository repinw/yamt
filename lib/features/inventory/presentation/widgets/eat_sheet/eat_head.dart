import 'dart:typed_data';

import 'package:yamt/core/widgets/nutrition_facts_rows.dart';

/// A food as a picture shows it: its photo, else its drawn icon, else the
/// first letter of its name.
typedef EatFoodPicture = ({
  String name,
  String? imageUrl,
  Uint8List? imageBytes,
  String? icon,
});

/// What the head of an eat page shows.
class EatHead {
  /// Creates the head of the food or meal called [name].
  const new({
    required this.name,
    required this.facts,
    this.brand,
    this.caption,
    this.overline,
    this.imageUrl,
    this.imageBytes,
    this.icon,
    this.foods = const <EatFoodPicture>[],
    this.heroTag,
    this.canChangeIcon = false,
  });

  /// Name of the food or meal.
  final String name;

  /// The rows of the page's nutrition table, whose kcal and macros the head
  /// shows; empty on a page without a table.
  final List<NutritionFactsRow> facts;

  /// Brand, first part of the small line under the name.
  final String? brand;

  /// The rest of the small line, such as the stock.
  final String? caption;

  /// Small line above the name that is no brand, such as "AI estimate".
  final String? overline;

  /// Address of the own photo.
  final String? imageUrl;

  /// Local own photo.
  final Uint8List? imageBytes;

  /// Name of the own drawn icon.
  final String? icon;

  /// The foods of a meal, whose pictures show together without an own photo.
  final List<EatFoodPicture> foods;

  /// Hero tag of the picture, so an image from the page below flies into it.
  final Object? heroTag;

  /// Whether a tap on a picture without a photo opens "Icon ändern".
  final bool canChangeIcon;
}
