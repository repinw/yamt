/// Layout and motion tokens of the shopping list.
abstract final class AppShopping {
  /// Least height of an entry tile; the name may make it taller.
  static const double tileMinHeight = 88;

  /// Edge length of the disc with the picture of an entry.
  static const double itemDisc = 36;

  /// Edge length of the picture disc in the entry sheet.
  static const double sheetItemDisc = 56;

  /// Size of the picture or tick in a disc, as a fraction of its edge.
  static const double itemDiscIconRatio = 0.6;

  /// Least height of a shelf choice in the shelf picker.
  static const double shelfChoiceMinHeight = 56;

  /// Text scale from which the shelf picker shows one choice per row.
  static const double shelfPickerLargeTextScale = 1.5;

  /// Padding between the pill that holds the footer tabs and its tabs, and
  /// the gap between the tabs. A tab is as high as a tap target (48), minus
  /// this padding above and below, so the pill is as high as a tap target.
  static const double tabsInset = 3;

  /// Corner radius of the active tab inside the pill.
  static const double tabRadius = 11;

  /// Font size of a footer tab label.
  static const double tabLabelSize = 13;

  /// Opacity of the shadow under the active footer tab.
  static const double tabShadowOpacity = 0.18;

  /// From this text scale the buttons of the open add line stand in a row
  /// above it, so the hits keep the full width.
  static const double addSideLargeTextScale = 1.5;

  /// Size of the lock on a private tile among household tiles.
  static const double privateLockSize = 14;

  /// Letter spacing of a shelf heading, which is in capitals.
  static const double shelfHeadingLetterSpacing = 0.6;

  /// Stroke width of the dashed outline of an entry without a shelf.
  static const double unassignedOutlineWidth = 2;

  /// Length of one dash, and of one gap, of that outline.
  static const double unassignedDash = 6;

  /// Most of the room above the keyboard that the hits of the open add line
  /// take.
  static const double addHitsHeightFraction = 0.4;

  /// Size of the icon over the text of an empty tab.
  static const double emptyIcon = 40;

  /// Size of the circle that holds the cross of a suggestion tile.
  static const double tileDismissSize = 28;

  /// Size of that cross.
  static const double tileDismissIcon = 16;

  /// How long a tile takes to fly into a tab.
  static const Duration tileFlight = Duration(milliseconds: 420);

  /// Size of a flying tile at the end of its flight, as a fraction of its
  /// size.
  static const double tileFlightEndScale = 0.15;

  /// How much of its opacity a flying tile loses on the way.
  static const double tileFlightFade = 0.7;

  /// Least edge length of the quantity badge on a tile.
  static const double quantityBadge = 22;

  /// Height of the progress bar under the cart count.
  static const double progressBarHeight = 6;

  /// Tiles in a row at normal text size on a phone.
  static const int tileColumns = 3;

  /// Tiles in a row when the text is large or the screen is narrow.
  static const int tileColumnsLargeText = 2;

  /// Least tile width, at text scale one, that still fits a name.
  static const double tileMinWidth = 96;

  /// How long a ticked tile stays in place before it moves to the cart, so
  /// that a second tap does not hit the tile that moves up.
  static const Duration tickLinger = Duration(milliseconds: 700);
}
