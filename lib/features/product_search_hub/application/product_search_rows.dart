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
/// Under a searched code, [brandRows], the hits of that search, may name the
/// package size of a pack without one (K51); typed words take none.
List<ProductSearchRow> productSearchOwnRows(
  List<InventoryItem> vorrat,
  String query, {
  List<ProductSearchRow> brandRows = const [],
}) {
  final milliliterFoods = productSearchMilliliterFoods(vorrat);
  final isBarcode = productSearchBarcode(query) != null;
  return [
    for (final (:packs, :stock) in productSearchOwnPacks(vorrat, query))
      _ownRow(
        packs,
        stock,
        query,
        milliliterFoods,
        hitWeight: isBarcode ? _hitWeight(brandRows, packs) : null,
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

/// The drawn icon of the plain food of [foods] called [name], which a brand
/// hit of this name shows where the household knows no icon for it (K17).
ItemIcon? productSearchPlainIcon(List<GenericFood> foods, String name) {
  final plain = foods.firstWhereOrNull(
    (food) => isProductSearchTypedWord(food.name, name),
  );
  return plain == null ? null : ItemIcon.given(plain.icon);
}

/// The rows of the brand hits for [query], in the order of the search. Hits
/// that would read alike show once (K17); in the diary ([isDiary]) no size
/// shows, so it tells none apart. A hit that stands beside an earlier one of
/// the same name and brand has a key of its own, or one tick would take the
/// other out; under a searched code [productSearchWithoutOwnPacks] tells their
/// values apart. A hit may take the icon of the plain food of [genericFoods]
/// with its name.
List<ProductSearchRow> productSearchBrandRows(
  List<OffProductSearchResult> hits, {
  required String query,
  required Set<String> milliliterFoods,
  List<GenericFood> genericFoods = const [],
  bool isDiary = false,
}) {
  final isBarcode = productSearchBarcode(query) != null;
  final shown = <Object>{};
  // The food key and values of the rows: what only a size can still tell apart.
  final alike = <Object>{};
  // The values of the first row under each food key.
  final keyValues = <String, Object>{};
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
    final values = productSearchShownValues(nutrition);
    if (!shown.add((food, values, isDiary ? null : size))) {
      continue;
    }
    final repeat = codes.update(hit.code, (n) => n + 1, ifAbsent: () => 1);
    final row = ProductSearchRow(
      id: repeat == 1 ? 'hit_${hit.code}' : 'hit_${hit.code}_$repeat',
      foodKey: foodKey,
      source: ProductSearchHitSource(
        hit,
        plainIcon: productSearchPlainIcon(genericFoods, hit.name),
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
    );
    final isOtherSize = !alike.add((foodKey, values));
    final isOtherFood =
        !isBarcode && keyValues.putIfAbsent(foodKey, () => values) != values;
    rows.add(isOtherSize || isOtherFood ? row.withOwnKey() : row);
  }
  return rows;
}

/// [brandRows] without the hits that stand on top already: those with the
/// barcode of an own pack of [ownRows] (S33) whose values are all known (S46).
///
/// Under a searched code ([isBarcode], K51) such a hit still shows when its
/// values differ from the pack's, then as a product of its own, and a hit that
/// lacks a value gives way to any row of its code that has all four. Without
/// such a pack, a hit whose values differ from an earlier one of the same name
/// and brand is a product of its own too.
List<ProductSearchRow> productSearchWithoutOwnPacks(
  List<ProductSearchRow> brandRows,
  List<ProductSearchRow> ownRows, {
  bool isBarcode = false,
}) {
  final completeOwnRows = [
    for (final row in ownRows)
      if (row.hasPlusValues) row,
  ];
  final completeCodes = {
    for (final row in brandRows)
      if (row.source case ProductSearchHitSource(:final hit)
          when row.hasPlusValues)
        hit.code,
  };
  // The values of the first hit shown under each food key.
  final keyValues = <String, Object>{};

  // The row as the page shows it, or null when it does not.
  ProductSearchRow? shown(ProductSearchRow row, String code) {
    final samePacks = completeOwnRows.where(
      (own) => inventoryPacksWithBarcode(code, own.packs).isNotEmpty,
    );
    if (!isBarcode) return samePacks.isEmpty ? row : null;
    if (!row.hasPlusValues) {
      return samePacks.isEmpty && !completeCodes.contains(code) ? row : null;
    }
    final values = productSearchShownValues(row.nutrition);
    if (samePacks.isEmpty) {
      final first = keyValues.putIfAbsent(row.foodKey, () => values);
      return first == values ? row : row.asOwnProduct();
    }
    final differs = samePacks.every(
      (own) => productSearchShownValues(own.nutrition) != values,
    );
    return differs ? row.asOwnProduct() : null;
  }

  return [
    for (final row in brandRows)
      if (row.source case ProductSearchHitSource(:final hit))
        ?shown(row, hit.code),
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
  final names = recent.groupListsBy((item) => item.name.trim().toLowerCase());
  return [
    for (final item in recent)
      _recentRow(
        item,
        stocked[productSearchFoodKey(item.name, item.brand)] ?? const [],
        milliliterFoods,
        isNameShared: names[item.name.trim().toLowerCase()]!.length > 1,
      ),
  ];
}

ProductSearchRow _recentRow(
  InventoryItem item,
  List<InventoryItem> packs,
  Set<String> milliliterFoods, {
  required bool isNameShared,
}) {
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
    // A plain food never shows a brand (K17).
    name: productSearchRecentName(
      name: item.name,
      brand: generic == null ? item.brand : null,
      isShared: isNameShared,
    ),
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
