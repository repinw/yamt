import 'package:intl/intl.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A number without grouping, so "1000 g" stays "1000 g".
String productSearchNumber(AppLocalizations l10n, double value) =>
    NumberFormat('0.###', l10n.localeName).format(value);

/// The number of a kcal value with the thousands dot, as elsewhere in the
/// app: "1.250".
String productSearchKcalNumber(AppLocalizations l10n, double kcal) =>
    NumberFormat('#,##0', l10n.localeName).format(kcal.round());

/// The word of [unit]: "g", "ml", or "Stück". A food the Vorrat counts
/// without a unit counts in pieces, as on the Vorrat page.
String productSearchUnitText(
  AppLocalizations l10n,
  InventoryAmountUnit? unit,
) => switch (unit) {
  InventoryAmountUnit.gram => l10n.inventoryUnitGram,
  InventoryAmountUnit.milliliter => l10n.inventoryUnitMilliliter,
  InventoryAmountUnit.piece || null => l10n.productSearchUnitPieces,
};

/// [value] with its unit as every place reads it: "450 g", "1 kg", "6 Stück"
/// (K60).
String productSearchAmountText(
  AppLocalizations l10n,
  double value,
  InventoryAmountUnit? unit,
) => productSearchAmountParts(l10n, value, unit).text;

/// [productSearchAmountText] and the number that stands in it, such as "1" in
/// "1 kg".
({String text, String number}) productSearchAmountParts(
  AppLocalizations l10n,
  double value,
  InventoryAmountUnit? unit,
) {
  final symbol = switch (unit) {
    InventoryAmountUnit.gram => 'g',
    InventoryAmountUnit.milliliter => 'ml',
    InventoryAmountUnit.piece || null => null,
  };
  if (_wholeKiloText(l10n, value, symbol) case final text?) {
    return (text: text, number: productSearchNumber(l10n, value / 1000));
  }
  final number = productSearchNumber(l10n, value);
  return (
    text: switch (unit) {
      // "1 piece", "3 pieces" (K60); a part of a piece counts as more.
      InventoryAmountUnit.piece || null => l10n.inventoryEatSheetPiecesHeader(
        value % 1 == 0 ? value : 2,
        number,
      ),
      _ => l10n.inventoryEatSheetAmountWithUnit(
        number,
        productSearchUnitText(l10n, unit),
      ),
    },
    number: number,
  );
}

// Whole kilograms and litres read "kg" and "l" (K60); null for the rest.
String? _wholeKiloText(AppLocalizations l10n, double value, String? symbol) {
  if (value < 1000 || value % 1000 != 0) return null;
  final number = productSearchNumber(l10n, value / 1000);
  return switch (symbol) {
    'g' => l10n.stockAmountKilograms(number),
    'ml' => l10n.stockAmountLiters(number),
    _ => null,
  };
}

/// What the Vorrat holds, as before "da" (K16): as [productSearchAmountText],
/// and from 1000 g or ml on in kg or l where two decimals say it exactly
/// (K60).
String productSearchStockAmountText(
  AppLocalizations l10n,
  double value,
  InventoryAmountUnit? unit,
) {
  final hundredths = value / 10;
  if (value >= 1000 && (hundredths - hundredths.round()).abs() < 1e-6) {
    final number = productSearchNumber(l10n, value / 1000);
    if (unit == InventoryAmountUnit.gram) {
      return l10n.stockAmountKilograms(number);
    }
    if (unit == InventoryAmountUnit.milliliter) {
      return l10n.stockAmountLiters(number);
    }
  }
  return productSearchAmountText(l10n, value, unit);
}

/// A package size: "500 g", "1 kg", "200 ml", "6 × 1,5 l". Under a litre or
/// a kilo it reads in ml or g (K18).
String productSearchSizeText(
  AppLocalizations l10n,
  ProductSearchPackageSize size,
) {
  final (value, symbol) = switch (size.symbol) {
    'l' when size.value < 1 => (size.value * 1000, 'ml'),
    'kg' when size.value < 1 => (size.value * 1000, 'g'),
    _ => (size.value, size.symbol),
  };
  final one =
      _wholeKiloText(l10n, value, symbol) ??
      l10n.inventoryEatSheetAmountWithUnit(
        productSearchNumber(l10n, value),
        symbol,
      );
  final count = size.count;
  return count == null ? one : l10n.productSearchPackageCount(count, one);
}

/// An amount as the bar says it below a name: "1 Packung, 500 g",
/// "1 Stück, 125 g", "1 kg". g or ml that make whole [pieces] name them
/// first, as the list does too (K24).
String productSearchBarAmountText(
  AppLocalizations l10n,
  CollectedAmount amount, {
  int? pieces,
}) => switch (amount) {
  CollectedPacks(:final count, :final size?) => l10n.productSearchBarPackage(
    count,
    productSearchSizeText(l10n, size),
  ),
  CollectedPacks(:final count, :final pieces?) => l10n.productSearchBarPackage(
    count,
    productSearchAmountText(l10n, pieces.toDouble(), InventoryAmountUnit.piece),
  ),
  CollectedPacks(:final count) => l10n.productSearchListPackages(count),
  CollectedPieces(:final count, :final pieceWeight, :final unit) =>
    l10n.productSearchBarPieces(
      count,
      productSearchAmountText(l10n, pieceWeight, unit),
    ),
  CollectedMeasure() when amount.isEmpty => '',
  CollectedMeasure(:final value, :final unit) => switch (pieces) {
    null => productSearchAmountText(l10n, value, unit),
    final count => l10n.productSearchBarPieces(
      count,
      productSearchAmountText(l10n, value, unit),
    ),
  },
  CollectedUnweighedPieces(:final count) => productSearchAmountText(
    l10n,
    count,
    InventoryAmountUnit.piece,
  ),
};
