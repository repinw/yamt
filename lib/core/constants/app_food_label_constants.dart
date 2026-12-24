/// Sizes of the food label look: thick outlines, label rules, the ruler
/// slider and the tilted image tile.
abstract final class AppFoodLabel {
  /// Edge length of the tilted image tile.
  static const double imageTile = 76;

  /// Tilt of the image tile in radians (about -3 degrees).
  static const double imageTilt = -0.052;

  /// Icon inside the image tile when there is no image, as a share of the
  /// tile edge.
  static const double imageFallbackIconShare = 40 / imageTile;

  /// Step of the amount ruler of a food in a meal.
  static const double mealRulerStep = 5;

  /// Width of the picture piece in the head of an eat page.
  static const double headPicture = 112;

  /// Height of that picture above its kcal strip.
  static const double headPictureHeight = 88;

  /// Height of the kcal strip under the head picture.
  static const double headKcalBar = 28;

  /// Gap between the head picture and the name.
  static const double headGap = 14;

  /// Space between the top row and the head picture.
  static const double headPictureTop = 6;

  /// Font size of the name in the head.
  static const double headName = 26;

  /// Font size of a head name that takes more than [headNameLines] lines.
  static const double headNameLong = 22;

  /// Lines a head name may take in [headName] size.
  static const int headNameLines = 2;

  /// Line height of the head name, as a factor of the font size.
  static const double headNameLineHeight = 1.12;

  /// Font size of the small line under the head name and of the macro words.
  static const double headSmallText = 13;

  /// Line height of the macro values and words in the head.
  static const double headMacroLineHeight = 1.05;

  /// Space above the macros that stand side by side.
  static const double headMacrosTop = 14;

  /// Gap between two macros side by side, and between a row's picture piece
  /// and its name.
  static const double headMacroGap = 10;

  /// Width of the carbs column beside the other two, which its long word
  /// needs.
  static const double headCarbsColumn = 1.25;

  /// Largest share of the page height that the head takes while it stays in
  /// place as a whole.
  static const double headShare = 0.45;

  /// Height of the picture in an ingredient row.
  static const double rowPicture = 36;

  /// Height of the kcal strip under it.
  static const double rowKcalBar = 18;

  /// Corner radius of the picture piece of an ingredient row.
  static const double rowPictureRadius = 10;

  /// Line height of the amount in an ingredient row.
  static const double rowAmountLineHeight = 1.05;

  /// Width of the thick outlines.
  static const double outline = 2;

  /// Width of the thin frame of a small chip.
  static const double chipOutline = 1.5;

  /// Line under the nutrition label header.
  static const double labelHeaderRule = 6;

  /// Line under the energy row.
  static const double labelEnergyRule = 3;

  /// Width of the per-100 column of the nutrition label.
  static const double per100Column = 68;

  /// Width of the eaten column of the nutrition label.
  static const double eatenColumn = 76;

  /// Gap between the per-100 and the eaten column of the nutrition label.
  static const double labelColumnGap = 8;

  /// Height of the tick band of the ruler.
  static const double rulerTicks = 26;

  /// Number of tick gaps on the ruler.
  static const int rulerTickCount = 18;

  /// Every n-th tick is a long one.
  static const int rulerLongTickEvery = 3;

  /// Width of the notch that shows a mark on the ruler.
  static const double rulerMarkTick = 3;

  /// Height of a round choice chip, such as a ruler mark.
  static const double chip = 34;

  /// Width of the amount field.
  static const double amountField = 128;

  /// Width of a small number field inside a line of text.
  static const double inlineAmountField = 72;

  /// Space above and below a chip so its tap target reaches 48.
  static const double chipTapPadding = 7;

  /// Width of a value field in an editable nutrition label.
  static const double labelValueField = 112;

  /// Height of a package photo tile in the product editor.
  static const double photoTile = 104;

  /// Letter spacing of the brand line.
  static const double brandTracking = 1.6;

  /// Opacity of the slider's touch halo.
  static const double sliderOverlayAlpha = 0.24;

  /// Height of the slider track.
  static const double sliderTrack = 4;

  /// Length of one dash of a dashed line.
  static const double dash = 6;

  /// Height of the camera tile that opens the AI food estimate.
  static const double cameraTile = 180;

  /// Round camera badge in the camera tile.
  static const double cameraBadge = 64;

  /// Round camera badge in the tile that adds one more photo.
  static const double cameraBadgeSmall = 40;

  /// Highest HSL lightness of macro colored text on light paper: it darkens
  /// bright macro colors. One that still does not read on the card, such as
  /// the fat yellow, loses [lightLabelLightnessStep] at a time until it
  /// reaches [lightLabelMinContrast].
  static const double lightLabelMaxLightness = 0.38;

  /// Lowest HSL lightness of macro colored text on dark paper, such as text
  /// over a photo in the light theme, so the dark macro colors stay
  /// readable.
  static const double darkLabelMinLightness = 0.66;

  /// Least contrast of macro colored text on the light card: the 4.5:1 that
  /// WCAG asks of normal text, with a little room.
  static const double lightLabelMinContrast = 4.6;

  /// Lightness that one step takes off a macro text color that does not
  /// reach [lightLabelMinContrast] yet.
  static const double lightLabelLightnessStep = 0.01;

  /// Width of the portion count wheel on the eat page.
  static const double countWheel = 72;

  /// Height of the portion count wheel: the picked count with one above
  /// and one below.
  static const double countWheelHeight = 150;

  /// Height of one count on the wheel.
  static const double countWheelItem = 50;

  /// Most steps the wheel offers, half portions or whole pieces; a larger
  /// count is typed.
  static const int countWheelMaxSteps = 40;
}
