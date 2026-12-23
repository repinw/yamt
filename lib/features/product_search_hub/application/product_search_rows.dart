import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_stock_foods.dart';

/// Where the food of a search row comes from, which decides what a tap opens.
sealed class ProductSearchRowSource {
  const new();
}

/// A food in the Vorrat with something left.
final class ProductSearchOwnPackSource extends ProductSearchRowSource {
  /// Creates the source of [packs], the one to eat from first.
  const new(this.packs);

  /// The stocked packs of the food.
  final List<InventoryItem> packs;
}

/// A hit of the product search.
final class ProductSearchHitSource extends ProductSearchRowSource {
  /// Creates the source of [hit].
  const new(this.hit);

  /// The search hit.
  final OffProductSearchResult hit;
}

/// A plain food without a brand (#967).
final class ProductSearchGenericSource extends ProductSearchRowSource {
  /// Creates the source of [food].
  const new(this.food, {this.namesBasis = false});

  /// The plain food.
  final GenericFood food;

  /// Whether the row says "je 100 g": the first plain food does (K17).
  final bool namesBasis;
}

/// A recently picked food ("Zuletzt").
final class ProductSearchRecentSource extends ProductSearchRowSource {
  /// Creates the source of [item], with what the Vorrat holds of the food.
  const new(this.item, {this.packs = const []});

  /// The recently picked item.
  final InventoryItem item;

  /// The stocked packs of the food, the one to eat from first.
  final List<InventoryItem> packs;
}

/// One food row of the search: an own pack, a brand hit, or a recent food.
@immutable
class ProductSearchRow {
  /// Creates a row.
  const new({
    required this.id,
    required this.foodKey,
    required this.source,
    required this.name,
    required this.per100Ml,
    this.nutrition,
    this.imageUrl,
    this.size,
    this.stock,
  });

  /// Tells this row apart from every other row on the page.
  final String id;

  /// The food of the row; rows of one food share it.
  final String foodKey;

  /// Where the food comes from.
  final ProductSearchRowSource source;

  /// The shown name; null reads "Ohne Marke".
  final String? name;

  /// The values per 100 g, or per 100 ml when [per100Ml].
  final GlobalFoodNutrition? nutrition;

  /// The product picture.
  final String? imageUrl;

  /// The package size.
  final ProductSearchPackageSize? size;

  /// What the Vorrat holds of the food.
  final ProductSearchStock? stock;

  /// Whether the food counts per 100 ml.
  final bool per100Ml;

  /// The kcal per 100 g or ml.
  double? get kcal => nutrition?.per100Kcal;

  /// Whether kcal, fat, carbs and protein are all known, which the plus needs
  /// (K19, K28).
  bool get hasPlusValues => hasProductSearchPlusValues(nutrition);

  /// The plain food of the row (#967): the generic hit, or a food eaten
  /// before (K12) or lying in the Vorrat (S47) that is one.
  GenericFood? get genericFood => switch (source) {
    ProductSearchGenericSource(:final food) => food,
    ProductSearchRecentSource(:final item) => item.asGenericFood,
    ProductSearchOwnPackSource(:final packs) => packs.first.asGenericFood,
    ProductSearchHitSource() => null,
  };

  /// The packs of the food in the Vorrat, the one to eat from first.
  List<InventoryItem> get packs => switch (source) {
    ProductSearchOwnPackSource(:final packs) ||
    ProductSearchRecentSource(:final packs) => packs,
    ProductSearchHitSource() || ProductSearchGenericSource() => const [],
  };
}

/// The foods the Vorrat holds in ml, which therefore count per 100 ml (K12).
Set<String> productSearchMilliliterFoods(List<InventoryItem> vorrat) => {
  for (final item in vorrat)
    if (item.amountUnit == InventoryAmountUnit.milliliter)
      productSearchFoodKey(item.name, item.brand),
};

/// The rows of the own packs for [query], on top of the hits (K14 to K16).
List<ProductSearchRow> productSearchOwnRows(
  List<InventoryItem> vorrat,
  String query,
) {
  final milliliterFoods = productSearchMilliliterFoods(vorrat);
  return [
    for (final (:packs, :stock) in productSearchOwnPacks(vorrat, query))
      _ownRow(packs, stock, query, milliliterFoods),
  ];
}

ProductSearchRow _ownRow(
  List<InventoryItem> packs,
  ProductSearchStock stock,
  String query,
  Set<String> milliliterFoods,
) {
  final item = packs.first;
  final foodKey = productSearchFoodKey(item.name, item.brand);
  final rowKey = productSearchItemKey(item);
  return ProductSearchRow(
    id: 'own_${rowKey}_${stock.unit?.code ?? 'pack'}',
    foodKey: rowKey,
    source: ProductSearchOwnPackSource(packs),
    name: productSearchOwnPackName(
      name: item.name,
      brand: item.brand,
      query: query,
    ),
    nutrition: item.nutrition,
    imageUrl: item.imageUrl,
    stock: stock,
    per100Ml:
        milliliterFoods.contains(foodKey) ||
        parseProductSearchPackageSize(item.weight)?.unit ==
            InventoryAmountUnit.milliliter,
  );
}

/// The rows of the brand hits for [query], in the order of the search.
/// Identical hits show once (K17).
List<ProductSearchRow> productSearchBrandRows(
  List<OffProductSearchResult> hits, {
  required String query,
  required Set<String> milliliterFoods,
}) {
  final shown = <Object>{};
  final codes = <String, int>{};
  final rows = <ProductSearchRow>[];
  for (final hit in hits) {
    final foodKey = productSearchFoodKey(hit.name, hit.brand);
    final size = parseProductSearchPackageSize(hit.packageWeight);
    final nutrition = hit.nutrition;
    // What two rows would show alike.
    if (!shown.add((
      foodKey,
      nutrition?.per100Kcal?.round(),
      _tenths(nutrition?.per100Fat),
      _tenths(nutrition?.per100Carbs),
      _tenths(nutrition?.per100Protein),
      size,
    ))) {
      continue;
    }
    final repeat = codes.update(hit.code, (n) => n + 1, ifAbsent: () => 1);
    rows.add(
      ProductSearchRow(
        id: repeat == 1 ? 'hit_${hit.code}' : 'hit_${hit.code}_$repeat',
        foodKey: foodKey,
        source: ProductSearchHitSource(hit),
        name: productSearchBrandHitName(
          name: hit.name,
          brand: hit.brand,
          query: query,
        ),
        nutrition: nutrition,
        imageUrl: hit.imageUrl,
        size: size,
        per100Ml: productSearchHitPer100Ml(hit, milliliterFoods),
      ),
    );
  }
  return rows;
}

/// [brandRows] without the hits that stand on top already: those with the
/// barcode of an own pack of [ownRows] (S33) whose values are all known (S46).
List<ProductSearchRow> productSearchWithoutOwnPacks(
  List<ProductSearchRow> brandRows,
  List<ProductSearchRow> ownRows,
) {
  final packs = [
    for (final row in ownRows)
      if (row.hasPlusValues) ...row.packs,
  ];
  return [
    for (final row in brandRows)
      if (row.source case ProductSearchHitSource(:final hit)
          when inventoryPacksWithBarcode(hit.code, packs).isEmpty)
        row,
  ];
}

int? _tenths(double? value) => value == null ? null : (value * 10).round();

/// The rows of "Zuletzt" for [recent], with what [vorrat] holds of each.
List<ProductSearchRow> productSearchRecentRows(
  List<InventoryItem> recent,
  List<InventoryItem> vorrat,
) {
  final milliliterFoods = productSearchMilliliterFoods([...vorrat, ...recent]);
  final stocked = productSearchStockedItems(vorrat)
      .toList()
      .groupListsBy((item) => productSearchFoodKey(item.name, item.brand));
  return [
    for (final item in recent)
      _recentRow(
        item,
        stocked[productSearchFoodKey(item.name, item.brand)] ?? const [],
        milliliterFoods,
      ),
  ];
}

ProductSearchRow _recentRow(
  InventoryItem item,
  List<InventoryItem> packs,
  Set<String> milliliterFoods,
) {
  final foodKey = productSearchFoodKey(item.name, item.brand);
  final generic = item.genericFood;
  // A plain food never shows a size; what was eaten is none (K17).
  final size = generic == null
      ? parseProductSearchPackageSize(item.weight)
      : null;
  // Packs in another unit than the recent item do not add up with it.
  final byUnit = packs.groupListsBy(productSearchStockUnit);
  final sameUnit =
      byUnit[productSearchStockUnit(item)] ?? byUnit.values.firstOrNull;
  return ProductSearchRow(
    id: 'recent_${item.id}',
    // Collected from the Vorrat it counts as the pack it comes from.
    foodKey: productSearchItemKey(sameUnit?.first ?? item),
    source: ProductSearchRecentSource(
      item,
      packs: recipeStockFoods(sameUnit ?? const [], ''),
    ),
    name: item.name,
    nutrition: item.nutrition,
    imageUrl: item.imageUrl,
    size: size,
    stock: sameUnit == null ? null : productSearchStockOf(sameUnit),
    per100Ml:
        generic?.unit == InventoryAmountUnit.milliliter ||
        size?.unit == InventoryAmountUnit.milliliter ||
        milliliterFoods.contains(foodKey),
  );
}
