import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

part 'diary_dashboard_layout.g.dart';

/// Number of columns of the diary dashboard grid.
const diaryDashboardColumns = 4;

/// One shown tile: which tile, at which size, in which mode.
@immutable
@JsonSerializable(checked: true)
class DiaryTilePlacement {
  /// Creates a placement.
  const new({
    required this.id,
    required this.size,
    required this.mode,
    this.column,
    this.stack = const [],
    this.stackModes = const {},
  });

  /// The default placement of [spec].
  factory of(DiaryTileSpec spec) => DiaryTilePlacement(
    id: spec.id,
    size: spec.defaultSize,
    mode: spec.defaultMode,
  );

  /// Reads a saved placement.
  factory fromJson(Map<String, dynamic> json) =>
      _$DiaryTilePlacementFromJson(json);

  /// Writes the placement.
  Map<String, dynamic> toJson() => _$DiaryTilePlacementToJson(this);

  /// Tile id.
  final String id;

  /// Size of the tile.
  final DiaryTileSize size;

  /// Display mode id.
  final String mode;

  /// The grid column the user dropped the tile at, counted from 0. Null
  /// while the tile takes the first free cell. A tile at a column goes
  /// under the tiles before it that take that column, so two small tiles
  /// can stand one under the other.
  final int? column;

  /// Ids of the tiles that lie on this one as a stack, in order. The user
  /// swipes between this tile and them; they take this tile's size.
  /// Temporary compatibility, added in 3.12.0: removed from 3.15.0 on.
  final List<String> stack;

  /// The display mode of each tile of [stack], by its id.
  /// Temporary compatibility, added in 3.12.0: removed from 3.15.0 on.
  final Map<String, String> stackModes;

  /// Copies the placement with a new size or mode.
  DiaryTilePlacement copyWith({DiaryTileSize? size, String? mode}) =>
      DiaryTilePlacement(
        id: id,
        size: size ?? this.size,
        mode: mode ?? this.mode,
        column: column,
        stack: stack,
        stackModes: stackModes,
      );

  /// Copies the placement to [column]; null frees it again.
  DiaryTilePlacement atColumn(int? column) => DiaryTilePlacement(
    id: id,
    size: size,
    mode: mode,
    column: column,
    stack: stack,
    stackModes: stackModes,
  );

  /// Copies the placement with the tiles of [modes] on it as its stack, in
  /// the order of [modes]; each id comes with its display mode.
  DiaryTilePlacement withStack(Map<String, String> modes) => DiaryTilePlacement(
    id: id,
    size: size,
    mode: mode,
    column: column,
    stack: List.unmodifiable(modes.keys),
    stackModes: Map.unmodifiable(modes),
  );

  /// The stack as ids with their display modes, in order.
  Map<String, String> get stacked => {
    for (final id in stack) id: ?stackModes[id],
  };

  @override
  bool operator ==(Object other) =>
      other is DiaryTilePlacement &&
      other.id == id &&
      other.size == size &&
      other.mode == mode &&
      other.column == column &&
      const ListEquality<String>().equals(other.stack, stack) &&
      const MapEquality<String, String>().equals(other.stackModes, stackModes);

  @override
  int get hashCode => Object.hash(
    id,
    size,
    mode,
    column,
    const ListEquality<String>().hash(stack),
    const MapEquality<String, String>().hash(stackModes),
  );
}

/// The user's arrangement of the diary dashboard: the shown tiles in order,
/// the tiles the user hid, and the tiles the user took the background off.
///
/// A tile in neither list is new to the user; [resolve] sorts it in.
@immutable
@JsonSerializable(checked: true, explicitToJson: true)
class DiaryDashboardLayout {
  /// Creates a layout.
  const new({
    required this.tiles,
    required this.hidden,
    this.noBackground = const [],
  });

  /// The layout of [catalog] before the user changed anything.
  factory initial(List<DiaryTileSpec> catalog) =>
      const DiaryDashboardLayout(tiles: [], hidden: []).resolve(catalog);

  /// Reads a saved layout.
  factory fromJson(Map<String, dynamic> json) =>
      _$DiaryDashboardLayoutFromJson(json);

  /// Writes the layout.
  Map<String, dynamic> toJson() => _$DiaryDashboardLayoutToJson(this);

  /// Shown tiles, in reading order.
  final List<DiaryTilePlacement> tiles;

  /// Ids of the tiles the user hid.
  final List<String> hidden;

  /// Ids of the tiles that stand without card colour and border, shown,
  /// hidden or stacked. Every other tile has its background.
  /// Temporary compatibility, added in 3.12.0: removed from 3.15.0 on.
  final List<String> noBackground;

  /// Copies the layout with other [tiles] or [hidden] tiles; the tiles
  /// without background stay.
  DiaryDashboardLayout copyWith({
    List<DiaryTilePlacement>? tiles,
    List<String>? hidden,
  }) => DiaryDashboardLayout(
    tiles: tiles ?? this.tiles,
    hidden: hidden ?? this.hidden,
    noBackground: noBackground,
  );

  /// The layout against the tiles of [catalog]: drops tiles that no longer
  /// exist, fixes sizes and modes a tile no longer offers, and sorts in the
  /// tiles of [catalog] the layout does not know yet. A new tile shown by
  /// default goes right after the closest tile before it in [catalog].
  DiaryDashboardLayout resolve(List<DiaryTileSpec> catalog) {
    final specs = {for (final spec in catalog) spec.id: spec};
    final shown = <DiaryTilePlacement>[];
    for (final tile in tiles) {
      final spec = specs[tile.id];
      if (spec == null || shown.any((t) => t.id == tile.id)) continue;
      final size = spec.sizes.contains(tile.size)
          ? tile.size
          : spec.defaultSize;
      shown.add(
        tile
            .copyWith(
              size: size,
              mode: spec.modes.contains(tile.mode) ? null : spec.defaultMode,
            )
            .withStack({
              for (final id in tile.stack)
                if (specs[id] case final stacked?
                    when stacked.sizes.contains(size))
                  id: stacked.modes.contains(tile.stackModes[id])
                      ? tile.stackModes[id]!
                      : stacked.defaultMode,
            }),
      );
    }
    final stacked = {for (final tile in shown) ...tile.stack};
    shown.removeWhere((t) => stacked.contains(t.id));
    final hiddenIds = [
      for (final id in hidden.toSet())
        if (specs.containsKey(id) &&
            !stacked.contains(id) &&
            !shown.any((t) => t.id == id))
          id,
    ];
    for (final (index, spec) in catalog.indexed) {
      final known =
          shown.any((t) => t.id == spec.id) ||
          stacked.contains(spec.id) ||
          hiddenIds.contains(spec.id);
      if (known) continue;
      if (!spec.visibleByDefault) {
        hiddenIds.add(spec.id);
        continue;
      }
      final before = catalog
          .take(index)
          .map((s) => shown.indexWhere((t) => t.id == s.id))
          .where((i) => i >= 0)
          .maxOrNull;
      shown.insert(
        before == null ? 0 : before + 1,
        DiaryTilePlacement.of(spec),
      );
    }
    return DiaryDashboardLayout(
      tiles: List.unmodifiable(shown),
      hidden: List.unmodifiable(hiddenIds),
      noBackground: List.unmodifiable(
        noBackground.toSet().where(specs.containsKey),
      ),
    );
  }

  /// Moves tile [id] to [index] of the shown tiles.
  DiaryDashboardLayout move(String id, int index) {
    final from = tiles.indexWhere((t) => t.id == id);
    if (from < 0) return this;
    final next = [...tiles];
    final tile = next.removeAt(from);
    next.insert(index.clamp(0, next.length), tile);
    return copyWith(tiles: List.unmodifiable(next));
  }

  /// Replaces the placement of the shown tile with the id of [placement].
  DiaryDashboardLayout update(DiaryTilePlacement placement) => copyWith(
    tiles: List.unmodifiable([
      for (final t in tiles)
        if (t.id == placement.id) placement else t,
    ]),
  );

  /// Hides tile [id], with the tiles stacked on it.
  DiaryDashboardLayout hide(String id) => copyWith(
    tiles: List.unmodifiable(tiles.where((t) => t.id != id)),
    hidden: List.unmodifiable({
      ...hidden,
      id,
      ...?tiles.where((t) => t.id == id).firstOrNull?.stack,
    }),
  );

  /// Switches tile [id], shown or stacked, to display [mode].
  DiaryDashboardLayout withMode(String id, String mode) => copyWith(
    tiles: List.unmodifiable([
      for (final t in tiles)
        if (t.id == id)
          t.copyWith(mode: mode)
        else if (t.stack.contains(id))
          t.withStack({...t.stacked, id: mode})
        else
          t,
    ]),
  );

  /// Shows the hidden tile of [spec] at the end, at its default size.
  DiaryDashboardLayout show(DiaryTileSpec spec) => copyWith(
    tiles: List.unmodifiable([
      ...tiles.where((t) => t.id != spec.id),
      DiaryTilePlacement.of(spec),
    ]),
    hidden: List.unmodifiable(hidden.where((id) => id != spec.id)),
  );

  @override
  bool operator ==(Object other) =>
      other is DiaryDashboardLayout &&
      const ListEquality<DiaryTilePlacement>().equals(other.tiles, tiles) &&
      const ListEquality<String>().equals(other.hidden, hidden) &&
      const ListEquality<String>().equals(other.noBackground, noBackground);

  @override
  int get hashCode => Object.hash(
    const ListEquality<DiaryTilePlacement>().hash(tiles),
    const ListEquality<String>().hash(hidden),
    const ListEquality<String>().hash(noBackground),
  );
}
