import 'package:uuid/uuid.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';

/// Pure normalization and merging for shopping-list additions.
class ShoppingListAddition {
  /// Creates an addition helper.
  const new();

  static const _uuid = Uuid();

  /// Validates names and normalizes quantities and prices.
  ShoppingListAddInput? parseAddItemInput({
    required String name,
    required int quantity,
    required double estimatedUnitPrice,
    String? brand,
    String? note,
    ShoppingPlannedMeal? plannedFor,
    ShoppingStockLink? stock,
    String? source,
    String? recipe,
    ItemIcon? icon,
    bool isPrivate = false,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return null;
    final trimmedBrand = brand?.trim();
    final trimmedNote = note?.trim();
    final trimmedRecipe = recipe?.trim();
    return ShoppingListAddInput(
      name: trimmedName,
      brand: trimmedBrand?.isEmpty ?? true ? null : trimmedBrand,
      note: trimmedNote?.isEmpty ?? true ? null : trimmedNote,
      plannedFor: plannedFor,
      stock: stock,
      source: source,
      recipe: trimmedRecipe?.isEmpty ?? true ? null : trimmedRecipe,
      icon: icon,
      quantity: quantity < 1 ? 1 : quantity,
      estimatedUnitPrice: estimatedUnitPrice.isFinite && estimatedUnitPrice > 0
          ? estimatedUnitPrice
          : 0,
      isPrivate: isPrivate,
    );
  }

  /// The inputs for several products, as an import adds them; entries without
  /// a name are left out.
  List<ShoppingListAddInput> parseImportedInputs(
    List<({String name, String? brand, String? note, int quantity})> entries, {
    required bool isPrivate,
  }) => [
    for (final entry in entries)
      ?parseAddItemInput(
        name: entry.name,
        brand: entry.brand,
        note: entry.note,
        quantity: entry.quantity,
        estimatedUnitPrice: 0,
        isPrivate: isPrivate,
      ),
  ];

  /// Merges by normalized name within the same list, household or private.
  /// An entry of the name that is still to buy is raised whatever its brand,
  /// the one of the added brand if there is one, else the first: it keeps
  /// its own name, brand and price and gets the quantity on top. The price
  /// of the addition counts only when the brands are equal. With none still
  /// to buy, a ticked-off or archived entry of the same name and brand comes
  /// back with the new quantity alone; an addition without a brand takes back
  /// one of any brand, which it keeps. Any other addition is a new entry.
  /// A planned meal of the addition replaces the old one. An entry without an
  /// image takes the Vorrat item of the addition and its image. A note of
  /// the addition joins the note of an entry still to buy with a comma,
  /// unless that note names it already; an entry that comes back takes the
  /// new note alone.
  ///
  /// A new entry and one that comes back are added at [now], so they stand
  /// last; they have the recipe of the addition alone. A raised entry keeps
  /// its place and its recipes and gains the new one.
  List<ShoppingListItem> mergeAddedItem({
    required List<ShoppingListItem> previousItems,
    required ShoppingListAddInput input,
    required String generatedId,
    DateTime? now,
  }) {
    final product = shoppingProductOf(
      input.normalizedName,
      input.normalizedBrand,
    );
    final sameName = [
      for (var i = 0; i < previousItems.length; i++)
        if (previousItems[i].isPrivate == input.isPrivate &&
            shoppingEntryMatches(
              shoppingProductOf(previousItems[i].normalizedName, null),
              product,
            ))
          i,
    ];
    bool sameBrand(int i) => previousItems[i].normalizedBrand == product.brand;
    final open = [
      for (final i in sameName)
        if (previousItems[i].isOpen) i,
    ];
    // Without a brand the name alone says which entry comes back.
    int anyBrand() =>
        product.brand.isEmpty && sameName.isNotEmpty ? sameName.first : -1;
    final index = open.isEmpty
        ? sameName.firstWhere(sameBrand, orElse: anyBrand)
        : open.firstWhere(sameBrand, orElse: () => open.first);
    if (index < 0) {
      return [...previousItems, input.toItem(generatedId, addedAt: now)];
    }
    final next = List<ShoppingListItem>.from(previousItems);
    next[index] = _merge(next[index], input, now);
    return next;
  }

  /// [mergeAddedItem] for each of [inputs] in turn; each new entry gets a
  /// new id. Each is added a moment after the one before it, from [now] on,
  /// so they stand in this order.
  List<ShoppingListItem> mergeAddedItems(
    List<ShoppingListItem> previousItems,
    List<ShoppingListAddInput> inputs, {
    required DateTime now,
  }) => inputs.indexed.fold(
    previousItems,
    (items, input) => mergeAddedItem(
      previousItems: items,
      input: input.$2,
      generatedId: _uuid.v4(),
      now: now.add(Duration(milliseconds: input.$1)),
    ),
  );

  ShoppingListItem _merge(
    ShoppingListItem current,
    ShoppingListAddInput input,
    DateTime? now,
  ) => current.copyWith(
    quantity: (current.isOpen ? current.quantity : 0) + input.quantity,
    isArchived: false,
    isDone: false,
    // An entry that comes back takes the new note and meal, or none.
    note: current.isOpen ? _joinNotes(current.note, input.note) : input.note,
    clearNote: !current.isOpen && input.note == null,
    plannedFor: input.plannedFor,
    clearPlannedFor: !current.isOpen && input.plannedFor == null,
    stock: current.stock?.imageUrl == null ? input.stock : null,
    icon: current.icon?.name == null ? input.icon : null,
    sources: [if (current.isOpen) ...current.sources, ?input.source],
    recipes: {if (current.isOpen) ...current.recipes, ?input.recipe}.toList(),
    addedAt: current.isOpen ? null : now,
    // A raised entry of another brand keeps its own price.
    estimatedUnitPrice:
        input.estimatedUnitPrice > 0 &&
            (!current.isOpen ||
                current.normalizedBrand == input.normalizedBrand)
        ? input.estimatedUnitPrice
        : current.estimatedUnitPrice,
  );
}

/// Whether the note [of] names the note [part], as one of its comma parts.
bool shoppingNoteHas(String? of, String part) =>
    of != null && of.split(', ').contains(part);

String? _joinNotes(String? current, String? added) {
  if (added == null || current == null) return added ?? current;
  // A note can carry several comma parts ("200 g, 1 Packung"): only the
  // parts the listed note lacks are added.
  final missing = added
      .split(', ')
      .where((part) => !shoppingNoteHas(current, part));
  return [current, ...missing].join(', ');
}

/// Validated addition payload.
class ShoppingListAddInput {
  /// Creates validated input.
  const new({
    required this.name,
    required this.brand,
    required this.quantity,
    required this.estimatedUnitPrice,
    this.note,
    this.plannedFor,
    this.stock,
    this.source,
    this.recipe,
    this.icon,
    this.isPrivate = false,
  });

  /// Trimmed product name.
  final String name;

  /// Trimmed optional brand.
  final String? brand;

  /// Positive quantity.
  final int quantity;

  /// Trimmed optional note.
  final String? note;

  /// The planned meal the entry is for.
  final ShoppingPlannedMeal? plannedFor;

  /// The Vorrat item the product is put on the list from, if it is.
  final ShoppingStockLink? stock;

  /// The cook run or meal whose recipe line this is, if it is one.
  final String? source;

  /// The name of the recipe the product is for, if it is for one.
  final String? recipe;

  /// The drawn icon the entry takes along, if it brings one.
  final ItemIcon? icon;

  /// Nonnegative price.
  final double estimatedUnitPrice;

  /// Whether the entry goes on the private list.
  final bool isPrivate;

  /// Case-insensitive product name.
  String get normalizedName => name.toLowerCase();

  /// Case-insensitive brand.
  String get normalizedBrand => brand?.toLowerCase() ?? '';

  /// Creates a new ordinary shopping entry, added at [addedAt].
  ShoppingListItem toItem(String id, {DateTime? addedAt}) => ShoppingListItem(
    id: id,
    name: name,
    brand: brand,
    note: note,
    plannedFor: plannedFor,
    stock: stock,
    icon: icon,
    sources: [?source],
    recipes: [?recipe],
    addedAt: addedAt,
    normalizedName: normalizedName,
    normalizedBrand: normalizedBrand,
    quantity: quantity,
    estimatedUnitPrice: estimatedUnitPrice,
    isPrivate: isPrivate,
  );
}
