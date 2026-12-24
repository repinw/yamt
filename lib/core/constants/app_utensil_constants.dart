/// Sizes of the kitchen utensil tiles and sheet.
abstract final class AppUtensil {
  /// Each side of the square for the photo in the utensil sheet.
  static const double photoSquare = 134;

  /// The pot icon that stands in for a utensil photo.
  static const double potIcon = 48;

  /// The check mark on a chosen utensil tile.
  static const double choiceMark = 28;

  /// Largest text scale at which the photo and the two buttons of the utensil
  /// sheet stand side by side; above it they stack, so their words stay whole.
  static const double sheetSideBySideMaxTextScale = 1.3;
}
