/// Layout and motion tokens of the shopping list.
abstract final class AppShopping {
  /// Edge length of the picture disc in the entry sheet.
  static const double sheetItemDisc = 56;

  /// Largest text size at which a sheet's picture and second line fit into
  /// its fixed header; above it they scroll with the content.
  static const double sheetHeaderMaxTextScale = 1.34;

  /// Size of the lock on a private tile among household tiles.
  static const double privateLockSize = 14;

  /// Size of the icon over the text of an empty area.
  static const double emptyIcon = 40;

  /// How long a picture takes to fly to its new place.
  static const Duration tileFlight = Duration(milliseconds: 420);

  /// How long after it left a picture can still fly to its new place.
  static const Duration flightMemory = Duration(seconds: 1);

  /// How long a ticked entry stays in place before it leaves the list, so
  /// that a second tap does not hit the one that moves up.
  static const Duration tickLinger = Duration(milliseconds: 700);

  /// Height of the app bar with the title and the count under it.
  static const double pageBarHeight = 64;

  /// Largest text size of the title; the app bar caps it there.
  static const double barTitleMaxTextScale = 1.34;

  /// Height of one side of the switch between "Zuhause" and "Im Laden".
  static const double stateSwitchHeight = 48;

  /// Padding between that switch's pill and its sides.
  static const double stateSwitchInset = 3;

  /// Height of the normal tray, at most.
  static const double trayHeight = 370;

  /// Most of the room above the keyboard that the normal tray takes.
  static const double trayHeightFraction = 0.66;

  /// What stays of the list above the large tray: its last row.
  static const double trayListStrip = 124;

  /// Pull speed from which the direction alone decides the size of the tray,
  /// in pixels a second.
  static const double trayFlingSpeed = 400;

  /// Height of the handle of the tray.
  static const double trayHandleHeight = 28;

  /// Width of the bar of that handle.
  static const double trayHandleBarWidth = 40;

  /// Height of the bar of that handle.
  static const double trayHandleBarHeight = 5;

  /// Opacity of that bar.
  static const double trayHandleOpacity = 0.55;

  /// Least height of a one-line input field of the list, label included.
  static const double fieldHeight = 60;

  /// Room at the left and right inside such a field.
  static const double fieldSidePadding = 14;

  /// Width of its frame while typing, or with an error.
  static const double fieldStrongBorder = 2;

  /// Height of the input of the tray at text scale one.
  static const double trayFieldHeight = 52;

  /// Line height of the text in that input at text scale one.
  static const double trayFieldLineHeight = 24;

  /// Room over the compact height from which on all of the tray shows.
  static const double trayRevealHeight = 72;

  /// Least height of a word of the tray.
  static const double trayWordHeight = 48;

  /// Width of the line under the picked word, and of the ring of a row.
  static const double strongLine = 2;

  /// Height of the picture on a small tile; the tile gives the width.
  static const double tilePictureHeight = 58;

  /// Edge of the badge with the check over a favorite on the list.
  static const double tileBadge = 20;

  /// Size of that check.
  static const double tileBadgeIcon = 14;

  /// Most small tiles in a row.
  static const int smallTileColumns = 4;

  /// Fewest small tiles in a row.
  static const int smallTileColumnsLeast = 2;

  /// Least width of a small tile at text scale one.
  static const double smallTileMinWidth = 72;

  /// Line height of the name on a small tile and in a row.
  static const double nameLineHeight = 1.2;

  /// Line height of the line under the name on a small tile.
  static const double tileLineHeight = 1.3;

  /// Size of the line under the name of a tile in the tray.
  static const double offerLineSize = 13;

  /// Edge of the picture of a row in the shop.
  static const double rowPicture = 62;

  /// Size of the name in a row in the shop.
  static const double rowNameSize = 20;

  /// Size of the amount at a row in the shop.
  static const double rowAmountSize = 19;

  /// Edge of the circle that a row is ticked off with.
  static const double rowRing = 34;

  /// Size of the check in that circle.
  static const double rowCheckIcon = 20;

  /// Edge of the picture of the entry ticked last, in the foot.
  static const double footPicture = 48;
}
