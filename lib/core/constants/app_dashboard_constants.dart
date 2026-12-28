import 'package:yamt/core/constants/app_sizes.dart';

/// Sizes and timings of the diary dashboard grid.
abstract final class AppDashboard {
  /// Gap between two cells.
  static const double gap = 8;

  /// Room above the first tile in edit mode, on top of the [gap] under the
  /// page header: the hint line stands in both, and the frame and the resize
  /// corners of the first tile reach into them.
  static const double editTopRoom = 20;

  /// Inner padding of a framed tile.
  static const double tilePadding = 12;

  /// Corner radius of a framed tile.
  static const double tileRadius = 20;

  /// Largest text scale the row height follows; bigger text makes tiles
  /// show less instead of growing further.
  static const double maxRowTextScale = 1.5;

  /// Icon size in a tile caption.
  static const double captionIcon = 14;

  /// Gap between the icon and the text of a tile caption.
  static const double captionGap = 4;

  /// Size of the main icon of a small status tile, such as the overdue
  /// plans tile.
  static const double statusIcon = 24;

  /// Share of a meal row in the meals tile that the meal name takes.
  static const int mealNameFlex = 2;

  /// Share of a meal row in the meals tile that the kcal bar takes.
  static const int mealBarFlex = 3;

  /// Share of a meal row in the meals tile that the kcal number takes.
  static const int mealNumberFlex = 2;

  /// Largest share of a macro's row in the macros tile that its name or its
  /// ring takes; a longer name ends with an ellipsis, and the grams shrink
  /// into the rest.
  static const double macroNameShare = 0.7;

  /// Smallest share of its natural size a macro's grams shrink to beside a
  /// name or a ring; narrower, they drop out instead of turning unreadable.
  static const double macroValueMinScale = 0.6;

  /// Height of the row of name and grams above a macro bar at text scale 1;
  /// it grows with the text.
  static const double macroBarTextHeight = 24;

  /// Height of a macro bar's line in a row too low for its full height: the
  /// bar with a little air around it.
  static const double macroBarLowLine = 10.8;

  /// Stroke of a large progress ring in a tile.
  static const double ringStroke = 7;

  /// Stroke of a small progress ring in a tile.
  static const double ringStrokeSmall = 4;

  /// Least height the number of a tile keeps before a caption shows below
  /// it.
  static const double numberMinHeight = 24;

  /// Least height the number of a tile in a low full-width row keeps before
  /// its caption drops out.
  static const double lowNumberMinHeight = 10;

  /// Height one caption line takes at text scale 1; it grows with the text.
  static const double captionLineHeight = 18;

  /// Gap between the number and the line of a tile that shows both.
  static const double tileInnerGap = 8;

  /// Width of the line of a tile's sparkline.
  static const double sparklineStroke = 2;

  /// Radius of the dot on the newest value of a tile's sparkline.
  static const double sparklineDotRadius = 3;

  /// Weekly weight change in kg below which the trend arrow lies flat; the
  /// tile shows the change with one decimal.
  static const double weightFlatKgPerWeek = 0.05;

  /// Width of the menu of the selected tile, at most.
  static const double menuWidth = 340;

  /// Least height of the menu's title row, the height of the tap area of its
  /// "x"; it grows with the text.
  static const double menuTitleMinHeight = AppSizes.minTapTarget;

  /// Least height of the menu's row of actions; it grows with the text.
  static const double menuActionMinHeight = 58;

  /// Icon size of a menu action.
  static const double menuIcon = 22;

  /// Corner radius of the menu.
  static const double menuRadius = 24;

  /// Height of the menu's arrow that points at the tile; it is twice as wide.
  static const double menuArrow = 10;

  /// Opacity of the menu's card: the tiles under it show through, blurred.
  static const double menuOpacity = 0.78;

  /// Blur of what shows through the menu's card.
  static const double menuBlur = 14;

  /// Opacity of the scrim over every tile but the selected one while the
  /// menu is open, so the selected tile and its menu come to the front. A
  /// scrim darkens a light and a dark page alike and also a tile that has
  /// no card.
  static const double dimOpacity = 0.6;

  /// Least width of a one-row tile that shows its caption beside the number
  /// when the tile is too low for a caption line below it.
  static const double captionBesideMinWidth = 240;

  /// Share of a tile's width its number takes at most when the caption
  /// stands beside it.
  static const double numberBesideShare = 0.6;

  /// Extra room under the content of a stacked tile with the usual
  /// padding, so the stack's dots stand clear of its last line.
  static const double stackDotPadding = 8;

  /// How far a lifted tile moves before its menu closes.
  static const double menuDragSlop = 12;

  /// Gap between the selected tile's frame and its menu.
  static const double menuGap = 4;

  /// How far the menu's title row and its arrow stand out from a card, as
  /// the share of ink mixed into the card colour; the arrow is drawn in it
  /// without opacity so that it stands out from the dimmed tiles beside it.
  static const double menuLift = 0.25;

  /// How far the menu's row of actions stands out from a card, as the share
  /// of ink mixed into the card colour.
  static const double menuActionsLift = 0.1;

  /// Opacity of the shadow the menu casts on what lies under it.
  static const double menuShadowOpacity = 0.35;

  /// Blur of the menu's shadow.
  static const double menuShadowBlur = 16;

  /// How far the menu's shadow falls down.
  static const double menuShadowDrop = 6;

  /// How far the menu's shadow reaches past the menu at most; the shadow is
  /// cut off beyond it.
  static const double menuShadowReach = 40;

  /// Gap between the selected tile and the frame around it.
  static const double frameGap = 6;

  /// Opacity of the frame's thin line between its corners.
  static const double frameLineOpacity = 0.6;

  /// Size of the symbol in the middle of a dashboard without tiles.
  static const double emptyIcon = 72;

  /// Room above and below the symbol of a dashboard without tiles.
  static const double emptyPadding = 96;

  /// Height of the empty "+" tile at the end of the dashboard in edit mode.
  static const double addTileHeight = 88;

  /// Size of a dot under a stack of tiles, and the gap between two dots.
  static const double stackDot = 5;

  /// Distance of a stack's dots from the bottom of the tile.
  static const double stackDotInset = 5;

  /// Room at the bottom of a stacked card for the stack's dots.
  static const double stackDotRoom = 4;

  /// Height of a grid row that a full-width tile of one row fills alone, as a
  /// share of the width of a cell: that tile is a flat strip. Every other row
  /// is as high as a cell is wide.
  static const double rowAspect = 0.8;

  /// Where in the viewport the "+" tile lands after a tile was added: in
  /// the middle, clear of the bar at the bottom.
  static const double addTileScrollAlignment = 0.5;

  /// Room under the last tile in edit mode.
  static const double actionBarRoom = 18;

  /// Length of each arm of the four highlighted corners that resize the
  /// selected tile.
  static const double gripArm = 12;

  /// Stroke of the highlighted resize corners.
  static const double gripStroke = 5;

  /// How far a resize corner's grab area reaches outside the tile.
  static const double gripOutside = 16;

  /// How far a resize corner's grab area reaches into the tile, at most.
  static const double gripInside = 40;

  /// Share of the tile's shorter side a grab area may take, so the middle
  /// of a small tile still drags it.
  static const double gripInsideShare = 0.3;

  /// Darkness of the page behind the tile whose view is being swapped.
  static const double styleScrim = 0.72;

  /// Width of the outline of a tile in edit mode.
  static const double editOutline = 1.5;

  /// How far the outline of a tile whose content runs to its edge lies
  /// above and below the tile, so that it never covers the content.
  static const double editOutlineReach = 2 * editOutline;

  /// Clear gap between the content of a tile that runs to its edge and the
  /// inner edge of its outline, left and right (D38).
  static const double editEdgeContentGap = 8;

  /// How far a letter of such a tile may reach past the tile's box: the
  /// edge of a glyph is a little wider than its layout box.
  static const double editEdgeContentOverhang = 0.5;

  /// How far the outline of a tile whose content runs to its edge lies
  /// left and right of the tile: the clear gap, the outline's stroke and the
  /// overhang of the content.
  static const double editOutlineSideReach =
      editEdgeContentGap + editOutline + editEdgeContentOverhang;

  /// How far the selection frame of such a tile lies left and right of the
  /// tile: as far outside the outline as above and below the tile.
  static const double editFrameSideReach =
      editOutlineSideReach + frameGap - editOutlineReach;

  /// Scale of the tile that follows the finger.
  static const double dragLiftScale = 1.04;

  /// Opacity of the tile that follows the finger.
  static const double dragLiftOpacity = 0.92;

  /// Hold before a drag starts in edit mode; a quicker swipe scrolls.
  static const Duration editDragDelay = Duration(milliseconds: 150);

  /// Tiles sliding to their new cells.
  static const Duration reflow = Duration(milliseconds: 200);

  /// Speed of the page scroll per pixel a dragged tile reaches past the
  /// edge, like a reorderable list.
  static const double autoScrollVelocity = 50;

  /// Icon size of a day type button in the day type tile.
  static const double dayTypeIcon = 18;
}
