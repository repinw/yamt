import 'package:material_ui/material_ui.dart';

/// Defines shopping list page keys.
class ShoppingListPageKeys {
  const new _();

  /// Loads the private list again after it failed.
  static const privateRetryButton = Key('shopping_list_private_retry_button');

  /// The quantity in the entry sheet.
  static const sheetQuantity = Key('shopping_list_sheet_quantity');

  /// The favorite button in the entry sheet.
  static const sheetFavorite = Key('shopping_list_sheet_favorite');

  /// The schedule row in the entry sheet.
  static const sheetSchedule = Key('shopping_list_sheet_schedule');

  /// The button in the entry sheet that takes the entry off the list.
  static const sheetRemoveButton = Key('shopping_list_sheet_remove_button');

  /// The button that opens the list import.
  static const importButton = Key('shopping_list_import_button');

  /// The switch between household, private and both lists.
  static const scopeBar = Key('shopping_list_scope_bar');

  /// The label of the switch segment for the scope called [name].
  static Key scope(String name) => ValueKey('shopping_list_scope_$name');

  /// The note and planned meal in the entry sheet.
  static const sheetNote = Key('shopping_list_sheet_note');

  /// The text "N offen" under the title.
  static const titleCount = Key('shopping_list_title_count');

  /// The side "Zuhause" of the switch.
  static const stateHome = Key('shopping_list_state_home');

  /// The side "Im Laden" of the switch.
  static const stateShop = Key('shopping_list_state_shop');

  /// The chip "Alles".
  static const recipeChipAll = Key('shopping_list_recipe_chip_all');

  /// The chip of the recipe called [name].
  static Key recipeChip(String name) =>
      ValueKey('shopping_list_recipe_chip_$name');

  /// The scroll area with the open entries on "Zuhause".
  static const homeList = Key('shopping_list_home_list');

  /// The scroll area with the rows "Im Laden".
  static const shopList = Key('shopping_list_shop_list');

  /// The row "Im Laden" of the entry called [name].
  static Key row(String name) => ValueKey('shopping_list_row_$name');

  /// The circle of the row of the entry called [name].
  static Key rowCheck(String name) => ValueKey('shopping_list_row_check_$name');

  /// The foot "Im Laden".
  static const shopFoot = Key('shopping_list_shop_foot');

  /// "Zurückholen" in the foot.
  static const shopTakeBack = Key('shopping_list_shop_take_back');

  /// "Ergänzen" in the foot.
  static const shopAdd = Key('shopping_list_shop_add');

  /// The tray at the foot of "Zuhause".
  static const tray = Key('shopping_list_tray');

  /// The handle of the tray.
  static const trayHandle = Key('shopping_list_tray_handle');

  /// The input of the tray.
  static const trayInput = Key('shopping_list_tray_input');

  /// The send button beside the input.
  static const traySend = Key('shopping_list_tray_send');

  /// The line that says what OK puts on the list.
  static const trayHint = Key('shopping_list_tray_hint');

  /// The word "Zuletzt verwendet".
  static const trayRecent = Key('shopping_list_tray_recent');

  /// The word "Favoriten".
  static const trayFavorites = Key('shopping_list_tray_favorites');

  /// The word "Geht aus".
  static const trayStock = Key('shopping_list_tray_stock');

  /// "Alle N" or "Weniger".
  static const trayMore = Key('shopping_list_tray_more');

  /// The scroll area with the tiles of the tray.
  static const trayTiles = Key('shopping_list_tray_tiles');

  /// The tile called [name] in the tray.
  static Key trayTile(String name) => ValueKey('shopping_list_tray_tile_$name');

  /// The tile that adds the typed text as a new product.
  static const trayNewTile = Key('shopping_list_tray_tile_new');

  /// The frame around the tile that OK takes.
  static const trayMarked = Key('shopping_list_tray_marked');

  /// The check over the favorite called [name].
  static Key trayCheck(String name) =>
      ValueKey('shopping_list_tray_check_$name');

  /// Loads what runs out again after it failed.
  static const trayRetry = Key('shopping_list_tray_retry');

  /// The note field of the entry sheet.
  static const sheetNoteField = Key('shopping_list_sheet_note_field');

  /// The pick [note] under the note field.
  static Key sheetNotePick(String note) =>
      ValueKey('shopping_list_sheet_note_pick_$note');

  /// "Fertig" in the entry sheet.
  static const sheetDone = Key('shopping_list_sheet_done');

  /// "Auf die Liste" in the sheet of a tray tile.
  static const traySheetAdd = Key('shopping_list_tray_sheet_add');

  /// "Löschen" in the sheet of a tray tile.
  static const traySheetDelete = Key('shopping_list_tray_sheet_delete');

  /// The tile of the entry called [name]. An entry that the app adds gets an
  /// id of its own, so the name is what tells its tile.
  static Key tile(String name) => ValueKey('shopping_list_tile_$name');
}
