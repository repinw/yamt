import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What a tile builder gets: the day and how the user placed the tile.
@immutable
class DiaryTileArgs {
  /// Creates the arguments.
  const new({
    required this.day,
    required this.size,
    required this.mode,
    this.background = true,
  });

  /// Normalized diary day of the page.
  final DateTime day;

  /// Size the tile has in the grid.
  final DiaryTileSize size;

  /// Id of the display mode the user picked.
  final String mode;

  /// Whether a tile that draws its own card (the budget, week and steps
  /// cards) gives it its colour; the user can switch it off.
  final bool background;
}

/// One display mode a tile offers, as the tile menu lists it.
@immutable
class DiaryTileMode {
  /// Creates the mode [id].
  const new({required this.id, required this.icon, required this.label});

  /// Stable id, saved in the layout.
  final String id;

  /// Icon in the tile menu.
  final IconData icon;

  /// Name in the tile menu.
  final String Function(AppLocalizations l10n) label;
}

/// A tile of the diary dashboard.
///
/// The grid gives a tile of fixed size a card frame with padding and the
/// exact size of its cells; [builder] fills the inside and must look right
/// at every size and every mode of [spec]: a small size shows less, never
/// squeezed text. A wide tile brings its own frame and sets its own height.
/// Taps inside work as usual; a long press belongs to the grid, and the
/// tile's settings open from the tile menu ([settings]).
@immutable
class DiaryDashboardTile {
  /// Creates the tile of [spec].
  const new({
    required this.spec,
    required this.icon,
    required this.label,
    required this.modes,
    required this.builder,
    this.settings,
    this.available,
    this.buttonOnEdge,
    this.isMain = false,
    this.ownFrame = false,
    this.sideInset = 0,
  });

  /// What the layout knows of the tile: its id, sizes and modes.
  final DiaryTileSpec spec;

  /// Icon in the add sheet and the tile menu.
  final IconData icon;

  /// Name in the add sheet and the tile menu.
  final String Function(AppLocalizations l10n) label;

  /// How the tile menu shows the modes of [spec], in the same order.
  final List<DiaryTileMode> modes;

  /// Builds the inside of the tile.
  final Widget Function(DiaryTileArgs args) builder;

  /// The tile's own settings, shown in the tile menu; null when it has
  /// none.
  final Widget Function(DiaryTileArgs args)? settings;

  /// Whether the tile has something to show on a day; null when it always
  /// has. A tile without anything to show leaves no gap, and in edit mode it
  /// shows its name, so its menu stays in reach.
  final bool Function(WidgetRef ref, DateTime day)? available;

  /// Whether a round button of the tile reaches past its lower edge on a day:
  /// the arrow of the budget card, once its numbers are there. Null when the
  /// tile never has one.
  final bool Function(WidgetRef ref, DateTime day)? buttonOnEdge;

  /// Whether this is a main tile (the budget, the food list); the others
  /// are extra tiles. The add sheet lists the two kinds apart.
  final bool isMain;

  /// Whether [builder] returns a card with its own frame and padding. At a
  /// fixed size the grid then only gives it the cell: the card stands in
  /// the middle of it, scaled down when it is too high.
  final bool ownFrame;

  /// Space that an [ownFrame] tile with a background keeps free at its left
  /// and right, on screen also when the content is scaled down. The content
  /// brings no side padding of its own then.
  final double sideInset;

  /// Stable id, saved in the layout.
  String get id => spec.id;

  /// Whether the tile stands on a card the user can switch off. The food list
  /// stands on the page.
  bool get hasBackground => id != DiaryTileIds.entries;

  /// Whether the tile at the display mode [mode] draws a card of its own, so
  /// that its content stays inside the card: the food list in "Balken".
  bool drawsCard(String mode) =>
      id == DiaryTileIds.entries && mode == DiaryTileModes.bars;

  /// The air outside the box of the tile at the display mode [mode]: the food
  /// list as a card has more of it above and one entry row of room below, so
  /// that its selection frame follows the card.
  EdgeInsets airAround(String mode) => drawsCard(mode)
      ? const EdgeInsets.only(
          top: AppSpacing.xxxl,
          bottom: AppFoodLabel.rowPiece + AppSpacing.xxs * 2,
        )
      : EdgeInsets.zero;

  /// Sizes the tile offers, smallest first.
  List<DiaryTileSize> get sizes => spec.sizes;
}
