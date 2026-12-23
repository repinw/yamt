import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_favorites.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recently_used.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_typed_offers.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_tray_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_offer_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_flights.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Turns what the tray offers into its tiles, with what a tap and a long
/// press on each do. Build one for one build of the tray.
class ShoppingTrayTiles {
  /// Creates the maker of tiles for the tray at [context].
  const new({
    required this.context,
    required this.ref,
    required this.stockImages,
    required this.overPage,
    required this.addsPrivate,
    required this.now,
  });

  /// The tray.
  final BuildContext context;

  /// The providers of the tray.
  final WidgetRef ref;

  /// The current image of each Vorrat item by its id.
  final ValueNotifier<Map<String, String>> stockImages;

  /// Opens the sheets.
  final ShoppingOverPage overPage;

  /// Whether a new entry goes on the private list.
  final bool addsPrivate;

  /// The time of the app clock, for the day of a planned meal.
  final DateTime now;

  /// The tiles of "Zuletzt verwendet".
  List<ShoppingTileData> recent(List<ShoppingRecentTile> tiles) => [
    for (final tile in tiles)
      switch (tile) {
        ShoppingTickedTile(:final item) => _tile(
          item,
          onTap: () => ShoppingTrayFlow.putBack(context, ref, item),
          onLongPress: () => _openOffer(item, isStored: true, canDelete: true),
        ),
        ShoppingStockTile(:final suggestion) => _suggested(suggestion),
      },
  ];

  /// The tiles of "Favoriten".
  List<ShoppingTileData> favorites(List<ShoppingFavorite> favorites) => [
    for (final (:item, :listed) in favorites)
      _tile(
        item,
        isOnList: listed != null,
        onTap: () {
          if (listed != null) {
            unawaited(
              ShoppingTrayFlow.removeFavorite(context, ref, listed, overPage),
            );
            return;
          }
          // The tile stays, so it does not depart by itself.
          ShoppingFlightScope.of(context)
              .depart(ShoppingPictureZone.tray, item.normalizedName);
          ShoppingTrayFlow.putBack(context, ref, item);
        },
        onLongPress: () => listed == null
            ? _openOffer(item, isStored: true)
            : _openEntry(listed.id),
      ),
  ];

  /// The tiles of "Geht aus".
  List<ShoppingTileData> runningOut(List<ShoppingSuggestion> suggestions) => [
    for (final suggestion in suggestions) _suggested(suggestion),
  ];

  /// The tiles for the typed text, the one OK takes first and framed.
  /// [onPicked] empties the input.
  List<ShoppingTileData> typed(
    ShoppingTypedOffers offers, {
    required VoidCallback onPicked,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return [
      for (final (index, offer) in offers.tiles.indexed)
        _tile(
          ShoppingSuggestion(
            name: offer.name,
            brand: offer.brand,
            plannedFor: offer.plannedFor,
            stock: offer.stock,
          ).asOffer(isPrivate: addsPrivate),
          id: '${offer.name}|${offer.brand ?? ''}|${offer.isNew}',
          testKey: offer.isNew
              ? ShoppingListPageKeys.trayNewTile
              : ShoppingListPageKeys.trayTile(offer.name),
          line: offer.isNew ? l10n.shoppingTrayNew : offer.brand ?? '',
          lineKind: offer.isNew
              ? ShoppingTileLine.accent
              : ShoppingTileLine.words,
          isMarked: index == 0,
          onTap: () {
            onPicked();
            ShoppingTrayFlow.add(
              context,
              ref,
              name: offer.name,
              brand: offer.brand,
              note: offers.note,
              plannedFor: offer.plannedFor,
              stock: offer.stock,
              quantity: offers.quantity,
            );
          },
        ),
    ];
  }

  /// A tile of a product of the plans or the stock that is not on the list.
  ShoppingTileData _suggested(ShoppingSuggestion suggestion) {
    final l10n = AppLocalizations.of(context)!;
    final item = suggestion.asOffer(isPrivate: addsPrivate);
    final plan = suggestion.plannedFor;
    return _tile(
      item,
      line: plan != null
          ? l10n.shoppingTrayNeededOn(
              shoppingPlanDayText(context, plan.day, now: now),
            )
          : suggestion.isOutOfStock
          ? l10n.shoppingTrayUsedUp
          : l10n.shoppingListLowStock,
      lineKind: plan == null && suggestion.isOutOfStock
          ? ShoppingTileLine.warning
          : ShoppingTileLine.accent,
      onTap: () => ShoppingTrayFlow.add(
        context,
        ref,
        name: suggestion.name,
        brand: suggestion.brand,
        plannedFor: plan,
        recipe: suggestion.recipe,
        stock: suggestion.stock,
      ),
      onLongPress: () => _openOffer(item),
    );
  }

  ShoppingTileData _tile(
    ShoppingListItem item, {
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    String? id,
    Key? testKey,
    String line = '',
    ShoppingTileLine lineKind = ShoppingTileLine.words,
    bool isOnList = false,
    bool isMarked = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return ShoppingTileData(
      id: id ?? item.id,
      testKey: testKey ?? ShoppingListPageKeys.trayTile(item.name),
      item: item,
      hint: isOnList
          ? l10n.shoppingTileRemoveHint
          : l10n.shoppingSheetAddToListAction,
      onTap: onTap,
      onLongPress: onLongPress,
      imageUrl: shoppingItemImage(item, stockImages.value),
      line: line,
      lineKind: lineKind,
      isOffer: true,
      isOnList: isOnList,
      isMarked: isMarked,
    );
  }

  void _openOffer(
    ShoppingListItem item, {
    bool isStored = false,
    bool canDelete = false,
  }) => unawaited(
    overPage(
      () => showShoppingOfferSheet(
        context,
        item: item,
        imageUrl: shoppingItemImage(item, stockImages.value),
        isStored: isStored,
        canDelete: canDelete,
      ),
    ),
  );

  void _openEntry(String id) => unawaited(
    overPage(
      () => showShoppingListEntrySheet(context, id, stockImages: stockImages),
    ),
  );
}
