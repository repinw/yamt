import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

/// The sizes of a tile that carries a stack.
extension DiaryTilePlacementStack on DiaryTilePlacement {
  /// The tile and the tiles on its stack, the bottom tile first.
  List<String> get tileIds => [id, ...stack];

  /// The sizes the tile can take: those that it and every tile on its stack
  /// offer, in the order the tile offers them.
  List<DiaryTileSize> get stackSizes {
    final specs = [
      for (final spec in diaryDashboardTileSpecs)
        if (tileIds.contains(spec.id)) spec,
    ];
    final own = specs.where((spec) => spec.id == id).firstOrNull;
    return [
      for (final size in own?.sizes ?? const <DiaryTileSize>[])
        if (specs.every((spec) => spec.sizes.contains(size))) size,
    ];
  }
}

/// The stacks of a diary dashboard layout.
extension DiaryDashboardStacks on DiaryDashboardLayout {
  /// The placement tile [id] is drawn with: its own when the dashboard
  /// shows it, or the size of the tile it is stacked on with its own mode.
  DiaryTilePlacement? placementOf(String id) {
    for (final t in tiles) {
      if (t.id == id) return t;
      if (t.stackModes[id] case final mode? when t.stack.contains(id)) {
        return DiaryTilePlacement(id: id, size: t.size, mode: mode);
      }
    }
    return null;
  }

  /// The ids of the tiles that can go on the stack of the shown tile
  /// [host]: hidden tiles, and shown ones that carry no stack themselves.
  List<String> stackable(String host) => [
    for (final t in tiles)
      if (t.id != host && t.stack.isEmpty) t.id,
    ...hidden,
  ];

  /// Lays tile [id], hidden or shown, in display [mode] on the shown tile
  /// [host] as the last of its stack.
  DiaryDashboardLayout stackOn(String host, String id, String mode) => copyWith(
    tiles: List.unmodifiable([
      for (final t in tiles)
        if (t.id == host)
          t.withStack({...t.stacked, id: mode})
        else if (t.id != id)
          t,
    ]),
    hidden: List.unmodifiable(hidden.where((h) => h != id)),
  );

  /// Takes tile [id] off the stack of the shown tile [host] and hides it.
  DiaryDashboardLayout unstack(String host, String id) => copyWith(
    tiles: List.unmodifiable([
      for (final t in tiles)
        if (t.id == host) t.withStack({...t.stacked}..remove(id)) else t,
    ]),
    hidden: List.unmodifiable({...hidden, id}),
  );

  /// Hides the shown tile [id] that carries a stack: the first tile of the
  /// stack takes its place and carries the rest.
  DiaryDashboardLayout hideBottom(String id) {
    final host = tiles.where((t) => t.id == id).firstOrNull;
    final next = host?.stack.firstOrNull;
    final mode = host?.stackModes[next];
    if (host == null || next == null || mode == null) return hide(id);
    return copyWith(
      tiles: List.unmodifiable([
        for (final t in tiles)
          if (t.id == id)
            DiaryTilePlacement(
              id: next,
              size: t.size,
              mode: mode,
              column: t.column,
            ).withStack({...t.stacked}..remove(next))
          else
            t,
      ]),
      hidden: List.unmodifiable({...hidden, id}),
    );
  }
}
