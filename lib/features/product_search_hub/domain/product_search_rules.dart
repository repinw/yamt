import 'package:collection/collection.dart';
import 'package:yamt/core/utils/barcode_utils.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_unit_aliases.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_stock_foods.dart';

/// What is left of a food in the Vorrat: `amount` in `unit`. A null `unit`
/// counts packages.
typedef ProductSearchStock = ({InventoryAmountUnit? unit, double amount});

/// The stocked packs of one food in one unit, and their stock together.
typedef ProductSearchOwnPack = ({
  List<InventoryItem> packs,
  ProductSearchStock stock,
});

/// A package size as the search shows it: `value` in the unit `symbol`, such
/// as "500 g", "0,2 l" or "6 x 1,5 l" with `count` 6.
typedef ProductSearchPackageSize = ({
  int? count,
  double value,
  String symbol,
  InventoryAmountUnit unit,
});

final _packageSize = RegExp(
  r'^(?:(\d+)\s*[x×]\s*)?(\d+(?:[.,]\d+)?)\s*([a-zA-Z]+)\.?$',
);

/// Which food a name and brand stand for: packs of one food make one row and
/// share their stock, apart from case.
String productSearchFoodKey(String name, String? brand) =>
    '${name.trim().toLowerCase()}|${brand?.trim().toLowerCase() ?? ''}';

/// The key of the plain food [id] (#967) shown as [name]: one per id and
/// name, as in "Zuletzt".
String productSearchGenericFoodKey(String id, String name) =>
    'generic:$id|${name.trim().toLowerCase()}';

/// Which food [item] is: a plain food by its id and name, so a brand hit of
/// the same name stays another food; every other one by name and brand.
String productSearchItemKey(InventoryItem item) => switch (item.genericFood) {
  final food? => productSearchGenericFoodKey(food.id, item.name),
  null => productSearchFoodKey(item.name, item.brand),
};

/// Whether kcal, fat, carbs and protein are all known, which the plus needs
/// (S38) and a Vorrat pack needs to count for a hit (S42).
bool hasProductSearchPlusValues(GlobalFoodNutrition? nutrition) =>
    nutrition?.per100Kcal != null &&
    nutrition?.per100Fat != null &&
    nutrition?.per100Carbs != null &&
    nutrition?.per100Protein != null;

/// What a row shows of kcal, fat, carbs and protein: two products that share
/// it read alike (K17, K51).
(int?, int?, int?, int?) productSearchShownValues(
  GlobalFoodNutrition? nutrition,
) => (
  nutrition?.per100Kcal?.round(),
  _tenths(nutrition?.per100Fat),
  _tenths(nutrition?.per100Carbs),
  _tenths(nutrition?.per100Protein),
);

int? _tenths(double? value) => value == null ? null : (value * 10).round();

/// The barcode that [query] is, without separators, or null for words.
String? productSearchBarcode(String query) {
  final barcode = normalizeBarcode(query);
  return barcode.isNotEmpty && isSupportedBarcode(barcode) ? barcode : null;
}

/// Whether [name] is the word the cook typed, apart from case.
bool isProductSearchTypedWord(String name, String query) =>
    name.trim().toLowerCase() == query.trim().toLowerCase();

/// The name of an own pack's row (K15): the brand when the name is the typed
/// word, else the name.
String productSearchOwnPackName({
  required String name,
  required String? brand,
  required String query,
}) {
  final trimmed = brand?.trim() ?? '';
  return trimmed.isNotEmpty && isProductSearchTypedWord(name, query)
      ? trimmed
      : name;
}

/// The name of a brand hit's row (K17): only the brand when the name is the
/// typed word, else the name followed by the brand, unless the name holds the
/// brand already (S50). Null for a hit without brand whose name is the typed
/// word, which reads "Ohne Marke".
String? productSearchBrandHitName({
  required String name,
  required String? brand,
  required String query,
}) {
  final trimmed = brand?.trim() ?? '';
  if (isProductSearchTypedWord(name, query)) {
    return trimmed.isEmpty ? null : trimmed;
  }
  return trimmed.isEmpty || _holdsWords(name, trimmed)
      ? name
      : '$name $trimmed';
}

/// The name of a "Zuletzt" row (K12): [name], followed by the [brand] when
/// another row is called the same ([isShared]), unless the name holds the
/// brand already (S50).
String productSearchRecentName({
  required String name,
  required String? brand,
  required bool isShared,
}) {
  final trimmed = brand?.trim() ?? '';
  return isShared && trimmed.isNotEmpty && !_holdsWords(name, trimmed)
      ? '$name, $trimmed'
      : name;
}

/// Whether [name] holds [words] as whole words, apart from case: "Ja" is not
/// in "Jasminreis".
bool _holdsWords(String name, String words) => RegExp(
  '(?<![$_wordCharacters])${RegExp.escape(words)}(?![$_wordCharacters])',
  caseSensitive: false,
).hasMatch(name);

const _wordCharacters = '0-9a-zA-ZÀ-ÖØ-öø-ÿ';

/// The size in [raw] (K18), or null when it names no weight or volume, such
/// as "1pcs".
ProductSearchPackageSize? parseProductSearchPackageSize(String? raw) {
  final match = _packageSize.firstMatch(raw?.trim() ?? '');
  if (match == null) return null;
  final conversion = resolveInventoryAmountUnitAlias(match[3]);
  var value = double.parse(match[2]!.replaceAll(',', '.'));
  if (conversion == null || value <= 0) return null;
  // Centilitres read as millilitres (K18).
  if (conversion.base == InventoryAmountUnit.milliliter &&
      conversion.multiplier == 10) {
    value *= conversion.multiplier;
  }
  final symbol = switch ((conversion.base, conversion.multiplier)) {
    (InventoryAmountUnit.gram, 1) => 'g',
    (InventoryAmountUnit.gram, 1000) => 'kg',
    (InventoryAmountUnit.gram, _) => 'mg',
    (InventoryAmountUnit.milliliter, 1) => 'ml',
    (InventoryAmountUnit.milliliter, 10) => 'ml',
    (InventoryAmountUnit.milliliter, 100) => 'dl',
    (InventoryAmountUnit.milliliter, _) => 'l',
    (InventoryAmountUnit.piece, _) => null,
  };
  if (symbol == null) return null;
  return (
    count: match[1] == null ? null : int.parse(match[1]!),
    value: value,
    symbol: symbol,
    unit: conversion.base,
  );
}

/// The packs of [items] that lie in the Vorrat with something left. A food
/// that was made only to be eaten (`neverStocked`) never was stock.
Iterable<InventoryItem> productSearchStockedItems(List<InventoryItem> items) =>
    items.where(
      (item) =>
          !item.isReviewOnly &&
          !item.neverStocked &&
          consumableInventoryAmount(item) != null,
    );

/// The unit a pack's stock counts in; null counts packages.
InventoryAmountUnit? productSearchStockUnit(InventoryItem item) =>
    item.usesAmountProgress ? item.amountUnit : null;

/// What is left of [packs], which count in one unit, all together (K16).
ProductSearchStock productSearchStockOf(List<InventoryItem> packs) {
  final unit = productSearchStockUnit(packs.first);
  return (
    unit: unit,
    amount: packs
        .map(
          (pack) => unit == null
              ? pack.availableAmount.toDouble()
              : inventoryAmountToDisplayValue(
                  amount: pack.availableAmount,
                  unit: unit,
                  scale: pack.amountScale,
                ),
        )
        .sum,
  );
}

/// The own packs for [query] (K14 to K16): every food in stock whose name or
/// brand holds each typed word, or whose barcode is the typed one (K51), one
/// per food and stock unit. The one whose
/// name is the typed word stands first. A pack to eat from comes first in
/// each: opened ones, then the oldest.
List<ProductSearchOwnPack> productSearchOwnPacks(
  List<InventoryItem> items,
  String query,
) {
  final stocked = productSearchStockedItems(items).toList();
  final barcode = productSearchBarcode(query);
  final matching = barcode == null
      ? recipeStockFoods(stocked, query)
      : inventoryPacksWithBarcode(barcode, stocked);
  final foods = matching
      .groupListsBy(
        (item) => (
          productSearchFoodKey(item.name, item.brand),
          productSearchStockUnit(item),
        ),
      )
      .values;
  bool isTypedWord(List<InventoryItem> packs) =>
      isProductSearchTypedWord(packs.first.name, query);
  return [
    for (final packs in [
      ...foods.where(isTypedWord),
      ...foods.whereNot(isTypedWord),
    ])
      (packs: packs, stock: productSearchStockOf(packs)),
  ];
}
