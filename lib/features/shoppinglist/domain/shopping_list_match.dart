/// How the brands of a list entry and of a product are compared. The
/// product decision "is this product already on the list" is this one value
/// at each place that asks.
enum ShoppingBrandMatch {
  /// The brands are the same; no brand equals no brand.
  exact,

  /// The brands are the same, or either side has none.
  eitherBlank,

  /// The brands are the same, or the entry has none: an entry without a
  /// brand covers every brand of its name.
  blankEntryCoversAll,

  /// The brands do not matter.
  anyBrand,
}

/// A product by name and brand, trimmed and lowercased; no brand is ''.
typedef ShoppingProduct = ({String name, String brand});

/// The [name] and [brand] as [ShoppingProduct], whatever their spelling.
ShoppingProduct shoppingProductOf(String name, String? brand) => (
  name: name.trim().toLowerCase(),
  brand: (brand ?? '').trim().toLowerCase(),
);

/// Whether the list [entry] stands for [product]: the same name, and the
/// brands as [brandMatch] says. Which entries count (still to buy, on which
/// list) is for the caller to say.
bool shoppingEntryMatches(
  ShoppingProduct entry,
  ShoppingProduct product,
  ShoppingBrandMatch brandMatch,
) =>
    entry.name == product.name &&
    switch (brandMatch) {
      ShoppingBrandMatch.exact => entry.brand == product.brand,
      ShoppingBrandMatch.eitherBlank =>
        entry.brand.isEmpty ||
            product.brand.isEmpty ||
            entry.brand == product.brand,
      ShoppingBrandMatch.blankEntryCoversAll =>
        entry.brand.isEmpty || entry.brand == product.brand,
      ShoppingBrandMatch.anyBrand => true,
    };
