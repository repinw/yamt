import 'dart:math';

import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/application/'
    'template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/application/'
    'typed_food_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// The words to search, and the amount typed with them (K62).
typedef ProductSearchTypedQuery = ({String words, CollectedMeasure? amount});

/// Reads the [text] of the search field. Only where the plus takes an amount
/// ([takesAmount]); the other ways in search the whole text.
ProductSearchTypedQuery productSearchTypedQuery(
  String text, {
  required bool takesAmount,
}) {
  final typed = takesAmount ? readTypedFoodAmount(text) : null;
  if (typed == null) return (words: text, amount: null);
  return (
    words: typed.name,
    amount: CollectedMeasure(typed.amount, typed.unit.toInventoryAmountUnit()),
  );
}

/// The rows of one group for the [typed] amount and the line above them (K62):
/// what the plus takes from each food, and what each row shows. The diary
/// ([isDiary]) eats from the [vorrat].
({List<ProductSearchRow> rows, ProductSearchGroupLine line})
productSearchTypedGroup(
  List<ProductSearchRow> rows,
  CollectedMeasure typed, {
  required bool isDiary,
  required List<InventoryItem> vorrat,
}) {
  // "für …" needs a row that fits: any one in the diary, in the Vorrat a plain
  // food, whose plus takes the amount. A brand's plus takes a pack there.
  final converts = rows.any(
    (row) => _fits(row, typed) && (isDiary || row.genericFood != null),
  );
  return (
    rows: [
      for (final row in rows)
        row.withTyped(
          _typedTake(row, typed, isDiary: isDiary, vorrat: vorrat),
          (
            forAmount: converts && _fits(row, typed) ? typed : null,
            saysBasis: converts && !_fits(row, typed),
          ),
        ),
    ],
    line: (forAmount: converts ? typed : null),
  );
}

// Whether the typed unit is the basis of the food of [row] (K12).
bool _fits(ProductSearchRow row, CollectedMeasure typed) =>
    typed.unit ==
    (row.per100Ml ? InventoryAmountUnit.milliliter : InventoryAmountUnit.gram);

// Null when the plus takes its usual amount: the unit does not fit the food,
// or the Vorrat takes a whole pack.
CollectedMeasure? _typedTake(
  ProductSearchRow row,
  CollectedMeasure typed, {
  required bool isDiary,
  required List<InventoryItem> vorrat,
}) {
  final packs = isDiary ? _packsToEat(row, vorrat) : const <InventoryItem>[];
  if (packs.isNotEmpty) {
    if (packs.map(collectedStockUnit).nonNulls.firstOrNull != typed.unit) {
      return null;
    }
    // One eat takes from one pack, and at most what is left there (S19).
    final left = collectedStockLimit([
      for (final pack in packs)
        if (collectedStockUnit(pack) == typed.unit) pack,
    ])!;
    return CollectedMeasure(min(typed.value, left), typed.unit);
  }
  if (!_fits(row, typed) || (!isDiary && _isVorratPack(row))) return null;
  return typed;
}

// The packs the diary takes the food of [row] from: those of the row, or for
// a brand hit those with its barcode (S37, S42).
List<InventoryItem> _packsToEat(
  ProductSearchRow row,
  List<InventoryItem> vorrat,
) => row.stockBarcode == null
    ? row.packs
    : [
        for (final pack in inventoryPacksWithBarcode(row.stockBarcode, vorrat))
          if (hasProductSearchPlusValues(pack.nutrition)) pack,
      ];

// Whether the Vorrat takes the food of [row] as a whole pack. A plain food
// has no packs (K34).
bool _isVorratPack(ProductSearchRow row) =>
    row.genericFood == null &&
    switch (row.source) {
      ProductSearchHitSource(:final hit) =>
        row.size != null ||
            const InventoryAmountParser().tryParse(
                  rawWeight: hit.packageWeight,
                  quantity: 1,
                ) !=
                null,
      ProductSearchOwnPackSource(newPack: final pack) ||
      ProductSearchRecentSource(item: final pack) =>
        !pack.neverStocked &&
            collectedVorratPlus(
                  pack,
                  parseProductSearchPackageSize(pack.weight),
                ) !=
                null,
      ProductSearchGenericSource() => false,
    };
