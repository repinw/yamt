/// A product by name and brand, trimmed and lowercased; no brand is ''.
typedef ShoppingProduct = ({String name, String brand});

/// The [name] and [brand] as [ShoppingProduct], whatever their spelling.
ShoppingProduct shoppingProductOf(String name, String? brand) => (
  name: name.trim().toLowerCase(),
  brand: (brand ?? '').trim().toLowerCase(),
);

/// Whether the list [entry] stands for [product]: the same name. The brand
/// never decides ("Milch ist Milch"). Which entries count (still to buy, on
/// which list) is for the caller to say.
bool shoppingEntryMatches(ShoppingProduct entry, ShoppingProduct product) =>
    entry.name == product.name;
