/// Sizes, shares and timings of the view "Balken" of the food list, the meal
/// page, and the previews of the food list views.
abstract final class AppMealView {
  /// Height of the kcal bar of a meal.
  static const double barHeight = 26;

  /// Padding between the edge of the bar and its number.
  static const double barTextPad = 10;

  /// Width of the divider that sets two parts of the bar apart.
  static const double barDivider = 2;

  /// Share of the bar that the eaten part must fill for the number to stand
  /// inside it.
  static const double numberInsideShare = 0.45;

  /// Smallest share of the bar that the planned part needs to carry its
  /// "+N".
  static const double plannedLabelShare = 0.14;

  /// Size of the arrow after the name of a meal.
  static const double headingArrow = 18;

  /// Size of the arrow at the end of the image row.
  static const double rowArrow = 20;

  /// Edge of an image in the image row.
  static const double thumbSize = 32;

  /// How far the next image of the row lies right of the one before it.
  static const double thumbStep = 22;

  /// Opacity of the images and "+N" while the meal time is open.
  static const double openImagesOpacity = 0.35;

  /// How long a meal time takes to open, and its scroll into view.
  static const Duration unfold = Duration(milliseconds: 480);

  /// Height of the preview of a food list view in the view choice.
  static const double previewHeight = 76;

  /// Width of the line that frames a preview.
  static const double previewBorder = 2;

  /// Opacity of a view that cannot be chosen yet.
  static const double disabledViewOpacity = 0.3;

  /// Corner radius of a preview.
  static const double previewRadius = 14;

  /// Height of a bar in a preview.
  static const double previewBar = 10;

  /// Edge of an image in a preview.
  static const double previewThumb = 14;

  /// Edge of a macro dot in a preview.
  static const double previewDot = 6;
}
