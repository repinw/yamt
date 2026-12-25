import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food_builders.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_generic_food.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// What stands at the right end of a row's second line (K50).
sealed class ProductSearchRowEnd {
  const new();
}

/// An amount: what the plus takes, or the typed one the values are for.
final class ProductSearchAmountEnd extends ProductSearchRowEnd {
  /// Creates the end; [isTyped] says the row's values are for this amount.
  const new(this.value, this.unit, {this.isTyped = false});

  /// The amount.
  final double value;

  /// Gram, milliliter or piece.
  final InventoryAmountUnit unit;

  /// Whether it is the typed amount of K62.
  final bool isTyped;
}

/// A package size.
final class ProductSearchSizeEnd extends ProductSearchRowEnd {
  /// Creates the end for [size].
  const new(this.size);

  /// The package size.
  final ProductSearchPackageSize size;
}

/// "je 100 g" or "je 100 ml": what the values of the row are for.
final class ProductSearchBasisEnd extends ProductSearchRowEnd {
  /// Creates the end; [per100Ml] says "je 100 ml".
  const new({required this.per100Ml});

  /// Whether the values are per 100 ml.
  final bool per100Ml;
}

/// The line at the right above a group of rows, true for every row under it
/// (K62): "für `forAmount`", or "je 100 g/ml" when that is null.
typedef ProductSearchGroupLine = ({CollectedMeasure? forAmount});

/// The one rule for the right end of the second line of [row] (K50), the first
/// case that fits; null for nothing. A row converted for a typed amount says
/// that amount, but where the diary takes less than typed, what it takes. The
/// diary ([isDiary]) says what its plus takes, also of the [vorrat]; the
/// Vorrat its pack or piece, without a pack the typed amount; without a plus
/// ([offersPlus]) a known package size shows.
ProductSearchRowEnd? productSearchRowEnd(
  ProductSearchRow row, {
  required bool isDiary,
  required bool offersPlus,
  required List<InventoryItem> vorrat,
}) {
  final view = row.typedView;
  final basis = view != null && view.saysBasis
      ? ProductSearchBasisEnd(per100Ml: row.per100Ml)
      : null;
  if (!row.hasPlusValues) {
    // Known kcal stay per 100 below a "für …" line, so the row says so (K19).
    if (basis != null && row.nutrition?.per100Kcal != null) return basis;
    return offersPlus ? null : productSearchPackEnd(row);
  }
  if (basis != null) return basis;
  if (view?.forAmount case final typed?) {
    // The packs hold less than typed, so the plus takes what is left (S19).
    if (row.typedTake case final take?
        when isDiary && take.value < typed.value) {
      return _diaryPlus(row, vorrat);
    }
    return ProductSearchAmountEnd(typed.value, typed.unit, isTyped: true);
  }
  if (isDiary) return _diaryPlus(row, vorrat);
  if (offersPlus && _plusOpensForm(row)) return null;
  if (row.genericFood case final food?) {
    // One piece, else the plus asks (K36).
    return offersPlus && collectedGenericPiece(food) != null
        ? const ProductSearchAmountEnd(1, InventoryAmountUnit.piece)
        : null;
  }
  // Without a pack the plus takes the typed amount (K62).
  return productSearchPackEnd(row) ??
      switch (row.typedTake) {
        final typed? => ProductSearchAmountEnd(typed.value, typed.unit),
        null => null,
      };
}

// The plus on a hit without a barcode goes through the editor (K50).
bool _plusOpensForm(ProductSearchRow row) => switch (row.source) {
  ProductSearchHitSource(:final hit) => hit.code.trim().isEmpty,
  _ => false,
};

/// One package of the food of [row] as the Vorrat takes it (K33): its size,
/// or the pieces in it. Null where the row names none, so the plus asks
/// (K36), and for a plain food, which has no package.
ProductSearchRowEnd? productSearchPackEnd(ProductSearchRow row) {
  if (row.genericFood != null) return null;
  switch (row.source) {
    case ProductSearchHitSource(:final hit):
      if (row.size case final size?) return ProductSearchSizeEnd(size);
      final parsed = const InventoryAmountParser().tryParse(
        rawWeight: hit.packageWeight,
        quantity: 1,
      );
      if (parsed == null) return null;
      final amount = parsed.amount / parsed.scale;
      // One piece without a weight is no package size (K33).
      return parsed.unit == InventoryAmountUnit.piece && amount <= 1
          ? null
          : ProductSearchAmountEnd(amount, parsed.unit);
    case ProductSearchOwnPackSource(newPack: final pack) ||
        ProductSearchRecentSource(item: final pack):
      // Its weight was what was eaten, not a package (K54).
      if (pack.neverStocked) return null;
      return switch (collectedVorratPlus(
        pack,
        parseProductSearchPackageSize(pack.weight),
      )) {
        CollectedPacks(:final size?) => ProductSearchSizeEnd(size),
        CollectedPacks(:final pieces) => ProductSearchAmountEnd(
          (pieces ?? 1).toDouble(),
          InventoryAmountUnit.piece,
        ),
        CollectedPieces(:final count) => ProductSearchAmountEnd(
          count.toDouble(),
          InventoryAmountUnit.piece,
        ),
        CollectedMeasure() || CollectedUnweighedPieces() || null => null,
      };
    case ProductSearchGenericSource():
      return null;
  }
}

// What the plus takes in the diary (K23), as the plus itself decides it.
ProductSearchRowEnd? _diaryPlus(
  ProductSearchRow row,
  List<InventoryItem> vorrat,
) {
  ProductSearchRowEnd amount(CollectedMeasure measure) =>
      ProductSearchAmountEnd(measure.value, measure.unit);

  final packs = productSearchPacksToEat(row, vorrat);
  if (packs.isNotEmpty) {
    final take = row.typedTake ?? collectedStockPlus(packs);
    // Without a weight for one piece the plus opens the page (S59).
    if (take == null) return null;
    final pieces = collectedEatenPieces(packs, take.value);
    return pieces == null
        ? amount(take)
        : ProductSearchAmountEnd(pieces.toDouble(), InventoryAmountUnit.piece);
  }
  if (row.typedTake case final typed?) return amount(typed);
  if (row.genericFood case final food?) {
    return amount(collectedGenericPortion(food));
  }
  final List<double> portions;
  switch (row.source) {
    case ProductSearchHitSource(:final hit):
      if (_plusOpensForm(row)) return null;
      final parsed = const InventoryAmountParser().tryParse(
        rawWeight: hit.packageWeight,
        quantity: 1,
      );
      portions = [
        if (parsed?.unit != InventoryAmountUnit.piece) ?hit.servingQuantity,
      ];
    case ProductSearchOwnPackSource(newPack: final pack) ||
        ProductSearchRecentSource(item: final pack):
      portions = collectedPortions(pack);
    case ProductSearchGenericSource():
      return null;
  }
  return amount(
    CollectedMeasure(
      collectedPlusPortion(portions),
      row.per100Ml ? InventoryAmountUnit.milliliter : InventoryAmountUnit.gram,
    ),
  );
}

/// The packs the diary takes the food of [row] from: those of the row, or for
/// a brand hit those of the [vorrat] with its barcode (S37, S42).
List<InventoryItem> productSearchPacksToEat(
  ProductSearchRow row,
  List<InventoryItem> vorrat,
) => row.stockBarcode == null
    ? row.packs
    : [
        for (final pack in inventoryPacksWithBarcode(row.stockBarcode, vorrat))
          if (hasProductSearchPlusValues(pack.nutrition)) pack,
      ];
