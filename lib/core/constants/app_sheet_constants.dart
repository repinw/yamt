/// Layout and motion tokens for bottom sheets, such as those that open with a
/// hero image.
abstract final class AppSheetTokens {
  /// Share of the screen height that the standard sheet takes at most; the
  /// scrim above it stays visible and tappable.
  static const double maxHeightFactor = 0.85;

  /// Height that the frame of the standard sheet needs alone (handle, title
  /// row, one button and the bottom gap). Below it, in a very short window with
  /// the keyboard open, the whole sheet scrolls.
  static const double frameHeight = 160;

  /// Share of the screen height that a tall sheet takes, such as a recipe
  /// idea.
  static const double tallSheetHeightFactor = 0.94;

  /// Share of the screen height that a sheet with a list to pick from takes.
  static const double pickListSheetHeightFactor = 0.8;

  /// Share of the screen height below the status bar that the sheet with the
  /// product search takes, also while it is nearly empty.
  static const double searchSheetHeightFactor = 0.9;

  /// Duration of the sheet entrance and the hero flight into it.
  static const Duration heroSheetTransition = Duration(milliseconds: 380);

  /// Duration of the sheet exit and the hero flight back.
  static const Duration heroSheetReverseTransition = Duration(
    milliseconds: 300,
  );

  /// Duration of the sheet sliding back after a drag that did not close it.
  static const Duration dragSettle = Duration(milliseconds: 220);

  /// Fraction of the sheet height it travels while it slides in.
  static const double heroSheetEntranceOffset = 0.08;

  /// Drag distance, as a fraction of the sheet height, that closes the sheet.
  static const double dismissDragFraction = 0.25;

  /// Downward fling velocity in logical pixels per second that closes the
  /// sheet.
  static const double dismissFlingVelocity = 700;

  /// Below this height, at text scale 1, the sheet "Welches nimmst du?" drops
  /// its two actions, so that the foods stay visible over the keyboard.
  static const double pickActionsMinHeight = 420;

  /// Below this height, at text scale 1, that sheet also drops the line that
  /// says what the food is for.
  static const double pickHeadMinHeight = 300;
}
