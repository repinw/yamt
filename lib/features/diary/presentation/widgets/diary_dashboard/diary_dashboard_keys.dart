import 'package:material_ui/material_ui.dart';

/// Keys of the diary dashboard for tests.
abstract final class DiaryDashboardKeys {
  /// The dashboard.
  static const dashboard = Key('diary_dashboard');

  /// "Fertig" of the edit bar.
  static const done = Key('diary_dashboard_done');

  /// "Zurücksetzen" of the edit bar.
  static const reset = Key('diary_dashboard_reset');

  /// The edit bar, which the menu of a tile keeps clear of.
  static final GlobalKey editBar = GlobalKey(
    debugLabel: 'diary_dashboard_edit_bar',
  );

  /// The slot of tile [id]; the slot of a stack has the key of its bottom
  /// tile.
  static Key tile(String id) => Key('diary_dashboard_tile_$id');

  /// The resize handle of tile [id] in edit mode.
  static Key resize(String id) => Key('diary_dashboard_resize_$id');

  /// The choice of mode [mode] in the tile sheet.
  static Key mode(String mode) => Key('diary_dashboard_mode_$mode');

  /// The choice of size [size] in the tile sheet.
  static Key size(String size) => Key('diary_dashboard_size_$size');

  /// The entry of hidden tile [id] in the add sheet.
  static Key addTile(String id) => Key('diary_dashboard_add_$id');
}

/// Keys of the edit mode of the dashboard for tests (#1061).
abstract final class DiaryTileEditKeys {
  /// The menu card of the selected tile.
  static const menu = ValueKey<String>('diary-tile-menu');

  /// The small arrow of the menu that points at its tile.
  static const menuArrow = ValueKey<String>('diary-tile-menu-arrow');

  /// The "x" at the end of the menu's title row; it closes the menu.
  static const menuClose = ValueKey<String>('diary-tile-menu-close');

  /// The dim layer over a tile slot and over the "+" tile while a tile menu
  /// is open.
  static const dim = ValueKey<String>('diary-tile-dim');

  /// The switch "Hintergrund" in the settings sheet of a tile.
  static const backgroundSwitch = ValueKey<String>(
    'diary-tile-background-switch',
  );

  /// The card colour and border of a tile, absent while its background is
  /// off.
  static const background = ValueKey<String>('diary-tile-background');

  /// The thin outline every tile has in edit mode.
  static const outline = ValueKey<String>('diary-tile-outline');

  /// The frame of the selected tile.
  static const frame = ValueKey<String>('diary-tile-frame');

  /// The thick corner [index] of the frame (0 top left, 1 top right, 2
  /// bottom left, 3 bottom right).
  static ValueKey<String> frameCorner(int index) =>
      ValueKey<String>('diary-tile-frame-corner-$index');

  /// The "+" tile after the last tile in edit mode.
  static const plusTile = ValueKey<String>('diary-tile-plus');

  /// The big "Kachel hinzufügen" symbol of an empty dashboard.
  static const emptyAdd = ValueKey<String>('diary-dashboard-empty-add');

  /// The row of dots at the bottom of a stack.
  static const stackDots = ValueKey<String>('diary-stack-dots');

  /// The dot [index] of a stack.
  static ValueKey<String> stackDot(int index) =>
      ValueKey<String>('diary-stack-dot-$index');

  /// The mark of the dot of the front tile.
  static const stackDotMarked = ValueKey<String>('diary-stack-dot-marked');

  /// "Ansicht" in the menu of the selected tile.
  static const menuView = ValueKey<String>('diary-tile-menu-view');

  /// "Einstellungen" in the menu of the selected tile.
  static const menuSettings = ValueKey<String>('diary-tile-menu-settings');

  /// "Stapel" (create or add) in the menu of the selected tile.
  static const menuStack = ValueKey<String>('diary-tile-menu-stack');

  /// "Ausblenden" in the menu of the selected tile.
  static const menuHide = ValueKey<String>('diary-tile-menu-hide');

  /// The edit bar with "Zurücksetzen" and "Fertig".
  static const editBar = ValueKey<String>('diary-edit-bar');

  /// The sheet that lists the tiles to lay on a stack.
  static const stackSheet = ValueKey<String>('diary-stack-sheet');

  /// The sheet "Kachel hinzufügen".
  static const addSheet = ValueKey<String>('diary-add-sheet');

  /// The view and size choice that "Ansicht" opens.
  static const viewSheet = ValueKey<String>('diary-tile-view-sheet');

  /// The mark of the picked view in the view sheet.
  static const viewSelected = ValueKey<String>('diary-tile-view-selected');

  /// The small preview of the food list in the view [id] of the view sheet.
  static ValueKey<String> viewPreview(String id) =>
      ValueKey<String>('diary-tile-view-preview-$id');

  /// The tile that the view sheet shows above its choices, cut to the room
  /// it has.
  static const viewShownTile = ValueKey<String>('diary-tile-view-shown-tile');

  /// The opaque background under [viewShownTile] of a tile that stands on
  /// the page.
  static const viewShownBackground = ValueKey<String>(
    'diary-tile-view-shown-background',
  );
}
