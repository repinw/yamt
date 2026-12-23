import 'package:collection/collection.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_typed_entry.dart';

/// A tile offered for the typed text. `isNew` marks the text as typed when no
/// product has that name.
typedef ShoppingTypedOffer = ({
  String name,
  String? brand,
  ShoppingPlannedMeal? plannedFor,
  ShoppingStockLink? stock,
  bool isNew,
});

/// What the typed text offers: the `quantity` and `note` read from it, and the
/// `tiles`. The first tile is the one OK takes.
typedef ShoppingTypedOffers = ({
  int quantity,
  String? note,
  List<ShoppingTypedOffer> tiles,
});

/// What to offer for the typed [input], from the [items] of the list added
/// to, the [suggestions] and the [catalog].
///
/// OK takes the product of the typed name when one has it, or the one of the
/// catalog that the name is another form of ("Banane" for "Bananen"), else the
/// first hit of [shoppingAddHits], else the text as typed. The other hits
/// follow, and the text as typed stands last unless a product has its name.
ShoppingTypedOffers shoppingTypedOffers(
  String input, {
  required List<ShoppingListItem> items,
  required List<ShoppingSuggestion> suggestions,
  required List<String> catalog,
}) {
  final typed = readShoppingTypedEntry(input);
  if (typed.name.isEmpty) return (quantity: 1, note: null, tiles: const []);
  final hits = [
    for (final hit in shoppingAddHits(
      typed.name,
      items: items,
      suggestions: suggestions,
      catalog: catalog,
    ))
      (
        name: hit.name,
        brand: hit.brand,
        plannedFor: hit.plannedFor,
        stock: hit.stock,
        isNew: false,
      ),
  ];
  final typedKey = shoppingCatalogKey(typed.name);
  final known = [
    for (final item in items) item.name,
    for (final suggestion in suggestions) suggestion.name,
    ...catalog,
  ].firstWhereOrNull((name) => shoppingCatalogKey(name) == typedKey);
  final productName = known ?? shoppingCatalogNameOf(typed.name);
  final isNew = known == null && productName == typed.name;
  ShoppingTypedOffer bare(String name, {required bool isNew}) =>
      (name: name, brand: null, plannedFor: null, stock: null, isNew: isNew);
  final asTyped = bare(typed.name, isNew: true);
  final ShoppingTypedOffer first;
  if (isNew) {
    first = hits.firstOrNull ?? asTyped;
  } else {
    final key = shoppingCatalogKey(productName);
    // A typed name takes no brand; another form takes the one of its hit.
    first =
        hits.firstWhereOrNull(
          (hit) =>
              shoppingCatalogKey(hit.name) == key &&
              (known == null || hit.brand == null),
        ) ??
        bare(productName, isNew: false);
  }
  return (
    quantity: typed.quantity,
    note: typed.note,
    tiles: [
      first,
      for (final hit in hits)
        if (hit != first) hit,
      if (isNew && first != asTyped) asTyped,
    ],
  );
}
