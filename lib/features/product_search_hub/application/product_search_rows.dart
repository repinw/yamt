import 'package:collection/collection.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_stock_foods.dart';

/// The foods the Vorrat holds in ml, which therefore count per 100 ml (K12).
Set<String> productSearchMilliliterFoods(List<InventoryItem> vorrat) => {
  for (final item in vorrat)
    if (item.amountUnit == InventoryAmountUnit.milliliter)
      productSearchFoodKey(item.name, item.brand),
};

/// The rows of the own packs for [query], on top of the hits (K14 to K16).
/// [brandRows] are the hits of the same search, which may name the package
/// size of a pack.
List<ProductSearchRow> productSearchOwnRows(
  List<InventoryItem> vorrat,
  String query, {
  List<ProductSearchRow> brandRows = const [],
}) {
  final milliliterFoods = productSearchMilliliterFoods(vorrat);
  return [
    for (final (:packs, :stock) in productSearchOwnPacks(vorrat, query))
      _ownRow(
        packs,
        stock,
        query,
        milliliterFoods,
        hitWeight: _hitWeight(brandRows, packs),
      ),
  ];
}

/// The package size that a hit of [brandRows] with the barcode of [packs]
/// names.
String? _hitWeight(
  List<ProductSearchRow> brandRows,
  List<InventoryItem> packs,
) {
  for (final row in brandRows) {
    if (row.source case ProductSearchHitSource(:final hit)
        when row.size != null &&
            inventoryPacksWithBarcode(hit.code, packs).isNotEmpty) {
      return hit.packageWeight;
    }
  }
  return null;
}

ProductSearchRow _ownRow(
  List<InventoryItem> packs,
  ProductSearchStock stock,
  String query,
  Set<String> milliliterFoods, {
  String? hitWeight,
}) {
  final item = packs.first;
  final foodKey = productSearchFoodKey(item.name, item.brand);
  final rowKey = productSearchItemKey(item);
  return ProductSearchRow(
    id: 'own_${rowKey}_${stock.unit?.code ?? 'pack'}',
    foodKey: rowKey,
    source: ProductSearchOwnPackSource(packs, hitWeight: hitWeight),
    // Under a scanned code the pack is named like the hit it stands for.
    name: productSearchBarcode(query) == null
        ? productSearchOwnPackName(
            name: item.name,
            brand: item.brand,
            query: query,
          )
        : productSearchBrandHitName(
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

/// The rows of the brand hits for [query], in the order of the search. Hits
/// that would read alike show once (K17); in the diary ([isDiary]) no size
/// shows, so it tells none apart. A hit takes the icon of the plain food of
/// [genericFoods] with its name.
List<ProductSearchRow> productSearchBrandRows(
  List<OffProductSearchResult> hits, {
  required String query,
  required Set<String> milliliterFoods,
  List<GenericFood> genericFoods = const [],
  bool isDiary = false,
}) {
  final isBarcode = productSearchBarcode(query) != null;
  final shown = <Object>{};
  final codes = <String, int>{};
  final rows = <ProductSearchRow>[];
  for (final hit in hits) {
    final foodKey = productSearchFoodKey(hit.name, hit.brand);
    final size = parseProductSearchPackageSize(hit.packageWeight);
    final nutrition = hit.nutrition;
    // Under one code the values alone tell two products apart (K51).
    final food = isBarcode && hasProductSearchPlusValues(nutrition)
        ? null
        : foodKey;
    if (!shown.add((
      food,
      productSearchShownValues(nutrition),
      isDiary ? null : size,
    ))) {
      continue;
    }
    final repeat = codes.update(hit.code, (n) => n + 1, ifAbsent: () => 1);
    final plain = genericFoods.firstWhereOrNull(
      (food) => isProductSearchTypedWord(food.name, hit.name),
    );
    rows.add(
      ProductSearchRow(
        id: repeat == 1 ? 'hit_${hit.code}' : 'hit_${hit.code}_$repeat',
        foodKey: foodKey,
        source: ProductSearchHitSource(
          hit,
          icon: plain == null ? null : ItemIcon.given(plain.icon),
        ),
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
  // The weight of a plain food, or of one made only to be eaten, is what was
  // eaten, not a package (K17, K54). Its unit still says the basis.
  final weight = parseProductSearchPackageSize(item.weight);
  final size = generic == null && !item.neverStocked ? weight : null;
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
        (generic == null && weight?.unit == InventoryAmountUnit.milliliter) ||
        milliliterFoods.contains(foodKey),
  );
}
