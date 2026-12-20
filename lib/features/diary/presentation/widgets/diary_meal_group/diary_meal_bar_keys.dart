import 'package:flutter/widgets.dart';
import 'package:yamt/core/domain/meal_type.dart';

/// Stable keys of the view "Balken" of the food list, by meal time.
abstract final class DiaryMealBarKeys {
  /// One whole meal block: heading, bar, image row and its open entries.
  static ValueKey<String> block(MealType meal) =>
      ValueKey<String>('diary-meal-block-${meal.name}');

  /// The heading line: name, arrow and macro line; one tap area.
  static ValueKey<String> heading(MealType meal) =>
      ValueKey<String>('diary-meal-heading-${meal.name}');

  /// The text of the meal's name in the heading.
  static ValueKey<String> headingName(MealType meal) =>
      ValueKey<String>('diary-meal-heading-name-${meal.name}');

  /// The small arrow after the name.
  static ValueKey<String> headingArrow(MealType meal) =>
      ValueKey<String>('diary-meal-heading-arrow-${meal.name}');

  /// The macro line of the heading.
  static ValueKey<String> macroLine(MealType meal) =>
      ValueKey<String>('diary-meal-macro-line-${meal.name}');

  /// The track of the bar, as wide as the bar; one tap area.
  static ValueKey<String> bar(MealType meal) =>
      ValueKey<String>('diary-meal-bar-${meal.name}');

  /// The eaten part of the bar, up to the target.
  static ValueKey<String> barEaten(MealType meal) =>
      ValueKey<String>('diary-meal-bar-eaten-${meal.name}');

  /// The planned part of the bar, in the plan colour.
  static ValueKey<String> barPlanned(MealType meal) =>
      ValueKey<String>('diary-meal-bar-planned-${meal.name}');

  /// The part of the bar above the target.
  static ValueKey<String> barOver(MealType meal) =>
      ValueKey<String>('diary-meal-bar-over-${meal.name}');

  /// The text "eaten / target" in the bar.
  static ValueKey<String> barNumber(MealType meal) =>
      ValueKey<String>('diary-meal-bar-number-${meal.name}');

  /// The label "+N" inside the planned part.
  static ValueKey<String> barPlannedLabel(MealType meal) =>
      ValueKey<String>('diary-meal-bar-planned-label-${meal.name}');

  /// The image row with the arrow at its end.
  static ValueKey<String> imageRow(MealType meal) =>
      ValueKey<String>('diary-meal-image-row-${meal.name}');

  /// The image box of the row of the entry or plan [entryId].
  static ValueKey<String> image(String entryId) =>
      ValueKey<String>('diary-meal-image-$entryId');

  /// The picture of the plan [entryId] inside its dashed frame; absent for a
  /// plan without a picture.
  static ValueKey<String> imagePicture(String entryId) =>
      ValueKey<String>('diary-meal-image-picture-$entryId');

  /// The first letter of the plan [entryId] without a picture, inside its
  /// dashed frame.
  static ValueKey<String> imageLetter(String entryId) =>
      ValueKey<String>('diary-meal-image-letter-$entryId');

  /// The dashed frame around the image of the plan [entryId].
  static ValueKey<String> imageFrame(String entryId) =>
      ValueKey<String>('diary-meal-image-frame-$entryId');

  /// The text "+N" after the images.
  static ValueKey<String> imageMore(MealType meal) =>
      ValueKey<String>('diary-meal-image-more-${meal.name}');

  /// The arrow at the end of the image row; turned while the meal is open.
  static ValueKey<String> rowArrow(MealType meal) =>
      ValueKey<String>('diary-meal-row-arrow-${meal.name}');

  /// The pale layer over the images and "+N" of an open image row.
  static ValueKey<String> paleImages(MealType meal) =>
      ValueKey<String>('diary-meal-pale-images-${meal.name}');
}
