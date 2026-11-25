import 'package:material_ui/material_ui.dart';

/// Defines shopping list page keys.
class ShoppingListPageKeys {
  const new _();

  /// The segment "Liste" of the tabs.
  static const listTab = Key('shopping_list_tab_list');

  /// The segment "Vorschläge" of the tabs.
  static const suggestionsTab = Key('shopping_list_tab_suggestions');

  /// The segment "Favoriten" of the tabs.
  static const favoritesTab = Key('shopping_list_tab_favorites');

  /// The line that counts the entries in the cart.
  static const progressLabel = Key('shopping_list_progress_label');

  /// The button that grows into the add line.
  static const addButton = Key('shopping_list_add_button');

  /// The open add line: its hits, the added entries, its input and cross.
  static const addLine = Key('shopping_list_add_line');

  /// Loads the private list again after it failed.
  static const privateRetryButton = Key('shopping_list_private_retry_button');

  /// The button that finishes the shopping trip.
  static const finishButton = Key('shopping_list_finish_button');

  /// The button that finishes the trip.
  static const finishConfirmButton = Key('shopping_list_finish_confirm_button');

  /// The button that closes the finish page.
  static const finishCancelButton = Key('shopping_list_finish_cancel_button');

  /// The quantity in the entry sheet.
  static const sheetQuantity = Key('shopping_list_sheet_quantity');

  /// The favorite button in the entry sheet.
  static const sheetFavorite = Key('shopping_list_sheet_favorite');

  /// The schedule row in the entry sheet.
  static const sheetSchedule = Key('shopping_list_sheet_schedule');

  /// The button in the entry sheet that takes the entry off the list.
  static const sheetRemoveButton = Key('shopping_list_sheet_remove_button');

  /// The text field of the add line.
  static const addSheetField = Key('shopping_list_add_sheet_field');

  /// The row of the add line that adds the typed text as a new entry.
  static const addSheetNewEntry = Key('shopping_list_add_sheet_new_entry');

  /// The row of the add line for the known product with [hitKey].
  static Key addSheetHit(String hitKey) =>
      ValueKey('shopping_list_add_sheet_hit_$hitKey');

  /// The label of the entry the line added as the [index]th, from zero,
  /// since it opened.
  static Key addSheetAdded(int index) =>
      ValueKey('shopping_list_add_sheet_added_$index');

  /// The heading of the shelf called [shelfName] over its tiles.
  static Key shelfHeading(String shelfName) =>
      ValueKey('shopping_list_shelf_heading_$shelfName');

  /// The button that switches between "by shelf" and "by name".
  static const orderButton = Key('shopping_list_order_button');

  /// The button that opens the list import.
  static const importButton = Key('shopping_list_import_button');

  /// The switch between household, private and both lists.
  static const scopeBar = Key('shopping_list_scope_bar');

  /// The label of the switch segment for the scope called [name].
  static Key scope(String name) => ValueKey('shopping_list_scope_$name');

  /// The shelf row of the entry sheet.
  static const sheetShelf = Key('shopping_list_sheet_shelf');

  /// The note and planned meal in the entry sheet.
  static const sheetNote = Key('shopping_list_sheet_note');

  /// The choice of the shelf called [shelfName] in the shelf picker.
  static Key shelfChoice(String shelfName) =>
      ValueKey('shopping_list_shelf_choice_$shelfName');

  /// The button of the shelf picker that remembers the choice.
  static const shelfRemember = Key('shopping_list_shelf_remember');

  /// The strip of suggestions that used to scroll sideways over the tiles;
  /// the page no longer has one, and a test looks that it stays away.
  static const suggestionStrip = Key('shopping_list_suggestion_strip');

  /// The tile of the entry called [name]. An entry that the app adds gets an
  /// id of its own, so the name is what tells its tile.
  static Key tile(String name) => ValueKey('shopping_list_tile_$name');

  /// The quantity badge on the tile of the entry with [id].
  static Key tileQuantity(String id) =>
      ValueKey('shopping_list_tile_quantity_$id');

  /// The cart chip of the entry with [id].
  static Key cartChip(String id) => ValueKey('shopping_list_cart_chip_$id');
}
