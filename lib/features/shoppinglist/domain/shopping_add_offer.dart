import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

/// A product the add line offers, with the place it stands in the shop.
typedef ShoppingPlacedHit = ({
  ShoppingAddHit hit,
  ShoppingShelfPlacement placement,
});

/// What the add line offers for the typed text:
///
/// - `typed`: the place of the typed text as a new entry.
/// - `isTypedKnown`: whether the typed text is the name of a product the app
///   knows: in the catalog, on the list, or suggested.
/// - `hits`: the known products that match, each with its place; with
///   nothing typed, the favorites and the suggestions.
typedef ShoppingAddOffer = ({
  ShoppingShelfPlacement typed,
  bool isTypedKnown,
  List<ShoppingPlacedHit> hits,
});

/// What the add line offers for [text], from the [items] on the list, the
/// [suggestions] and the [catalog] in the user's language, placed with the
/// household's [choices]. The hits are [shoppingAddHits].
ShoppingAddOffer shoppingAddOffer(
  String text, {
  required List<ShoppingListItem> items,
  required List<ShoppingSuggestion> suggestions,
  required List<ShoppingCatalogEntry> catalog,
  required ShoppingShelfChoices choices,
}) {
  final typedKey = shoppingCatalogKey(text);
  return (
    typed: placeShoppingItem(text, choices),
    isTypedKnown:
        typedKey.isNotEmpty &&
        [
          for (final entry in catalog) entry.name,
          for (final item in items) item.name,
          for (final suggestion in suggestions) suggestion.name,
        ].any((name) => shoppingCatalogKey(name) == typedKey),
    hits: [
      for (final hit in shoppingAddHits(
        text,
        items: items,
        suggestions: suggestions,
        catalog: catalog,
      ))
        (
          hit: hit,
          placement: placeShoppingItem(hit.name, choices, brand: hit.brand),
        ),
    ],
  );
}

/// The product Enter or a comma puts on the list, or a tap on a row.
typedef ShoppingAddPick = ({
  String name,
  String? brand,
  ShoppingPlannedMeal? plannedFor,
  ShoppingStockLink? stock,
});

/// What Enter or a comma adds for the typed [text] with its [offer]: the text
/// itself when it names a product the app knows, else the product of the
/// catalog that the text is another form of ("Banane" for "Bananen", also
/// when that product is on the list already and so not among the hits, which
/// puts one more on it), else the first hit, else the text as typed. Null
/// for an empty text.
ShoppingAddPick? shoppingAddPick(String text, ShoppingAddOffer offer) {
  final name = text.trim();
  if (name.isEmpty) return null;
  if (offer.isTypedKnown) {
    return (name: name, brand: null, plannedFor: null, stock: null);
  }
  final catalogName = shoppingCatalogNameOf(name);
  if (catalogName != name) {
    final key = shoppingCatalogKey(catalogName);
    final hit = offer.hits
        .map((placed) => placed.hit)
        .where((hit) => shoppingCatalogKey(hit.name) == key)
        .firstOrNull;
    return (
      name: catalogName,
      brand: hit?.brand,
      plannedFor: hit?.plannedFor,
      stock: hit?.stock,
    );
  }
  final first = offer.hits.firstOrNull?.hit;
  if (first == null) {
    return (name: name, brand: null, plannedFor: null, stock: null);
  }
  return (
    name: first.name,
    brand: first.brand,
    plannedFor: first.plannedFor,
    stock: first.stock,
  );
}
