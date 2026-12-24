import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// What stands at the right end of a row's second line (K50).
sealed class ProductSearchRowEnd {
  const new();
}

/// What the Vorrat holds of the food.
final class ProductSearchStockEnd extends ProductSearchRowEnd {
  /// Creates the end for [stock].
  const new(this.stock);

  /// The stock.
  final ProductSearchStock stock;
}

/// The package size.
final class ProductSearchSizeEnd extends ProductSearchRowEnd {
  /// Creates the end for [size].
  const new(this.size);

  /// The size of one package.
  final ProductSearchPackageSize size;
}

/// "ml": the food counts per 100 ml.
final class ProductSearchMilliliterEnd extends ProductSearchRowEnd {
  /// Creates the end.
  const new();
}

/// "je 100 g" or "je 100 ml": what the values of the row are for.
final class ProductSearchBasisEnd extends ProductSearchRowEnd {
  /// Creates the end; [per100Ml] says "je 100 ml".
  const new({required this.per100Ml});

  /// Whether the values are per 100 ml.
  final bool per100Ml;
}

/// The line at the right above a group of rows, true for every row under it
/// (K62): "für [forAmount]", or "je 100 g/ml" when that is null.
typedef ProductSearchGroupLine = ({CollectedMeasure? forAmount});

/// How a row shows while an amount is typed (K62): the values for [forAmount],
/// else per 100. A row per 100 below a "für …" line [saysBasis] itself.
typedef ProductSearchTypedView = ({
  CollectedMeasure? forAmount,
  bool saysBasis,
});
