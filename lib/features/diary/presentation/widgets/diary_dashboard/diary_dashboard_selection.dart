import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_placement.dart';

/// The tile of the dashboard that edit mode has selected, whether its menu is
/// open, the tile in front on each stack, and where the menu stands. The
/// dashboard owns it and builds again after each change.
class DiaryDashboardSelection {
  /// Creates the selection; [rectOf] finds the rectangle of a tile's slot on
  /// the screen, and [onChanged] tells that the menu's place changed.
  new({
    required Rect? Function(String id) rectOf,
    required VoidCallback onChanged,
  }) : _onChanged = onChanged,
       measure = DiaryMenuMeasure(rectOf: rectOf, onChanged: onChanged);

  final VoidCallback _onChanged;

  /// How many views, sheets or dialogs that an action of the menu opened are
  /// still open.
  int _covers = 0;

  bool _disposed = false;

  /// Where the menu of the selected tile stands.
  final DiaryMenuMeasure measure;

  /// The tile that carries the frame, or the bottom tile of the stack that
  /// does.
  String? id;

  /// Whether the selected tile shows its menu; a tap beside it closes the
  /// menu and keeps the tile selected.
  bool menuOpen = false;

  /// The tile in front of each stack, by the id of its bottom tile.
  final _front = <String, String>{};

  /// The id of the tile in front of the stack of [placement]: its bottom
  /// tile unless the user swiped to another.
  String frontOf(DiaryTilePlacement placement) {
    final front = _front[placement.id];
    return front != null && placement.stack.contains(front)
        ? front
        : placement.id;
  }

  /// The stack with the bottom tile [bottom] shows the tile [front].
  void setFront(String bottom, String front) => _front[bottom] = front;

  /// The stack with the bottom tile [bottom] shows its bottom tile again.
  void forgetFront(String? bottom) => _front.remove(bottom);

  /// The id of the tile whose menu shows: the selected one while edit mode
  /// is on, its menu is open, [layout] shows it, and no tile is lifted.
  String? menuTile({
    required bool editing,
    required DiaryDashboardLayout layout,
    required String? liftedId,
  }) =>
      editing &&
          menuOpen &&
          liftedId == null &&
          layout.tiles.any((t) => t.id == id)
      ? id
      : null;

  /// A tap on tile [tapped]. A tap on another tile moves the menu there; one
  /// on the selected tile closes or opens its menu. Tells whether the tile
  /// was not selected before.
  bool tap(String tapped) {
    final fresh = id != tapped;
    menuOpen = fresh || !menuOpen;
    if (fresh) measure.reset();
    id = tapped;
    return fresh;
  }

  /// The finger lifted [lifted]: it is selected, with its menu open.
  void lift(String lifted) {
    id = lifted;
    menuOpen = true;
    measure.reset();
  }

  /// Whether a view, sheet or dialog opened from the menu lies over the
  /// dashboard.
  bool get covered => _covers > 0;

  /// Counts [opened], a view, sheet or dialog opened from the menu, as lying
  /// over the dashboard until it ends.
  void cover(Future<void> opened) {
    _covers += 1;
    _onChanged();
    unawaited(
      opened.whenComplete(() {
        _covers -= 1;
        if (!_disposed) _onChanged();
      }),
    );
  }

  /// The tile in front was hidden; [next], the tile that takes the place of a
  /// hidden bottom tile, stays selected.
  void hidden(String? next) {
    forgetFront(id);
    if (next != null) id = next;
  }

  /// Closes the menu and keeps the tile selected.
  void closeMenu() => menuOpen = false;

  /// Selects nothing, as when edit mode ends or the selected tile is gone.
  void clear() {
    id = null;
    menuOpen = false;
    measure.reset();
  }

  /// Stops measuring.
  void dispose() {
    _disposed = true;
    measure.dispose();
  }
}
