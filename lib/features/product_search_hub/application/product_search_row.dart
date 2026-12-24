import 'package:meta/meta.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// Where the food of a search row comes from, which decides what a tap opens.
sealed class ProductSearchRowSource {
  const new();
}

/// A food in the Vorrat with something left.
final class ProductSearchOwnPackSource extends ProductSearchRowSource {
  /// Creates the source of [packs], the one to eat from first.
  const new(this.packs, {this.hitWeight});

  /// The stocked packs of the food.
  final List<InventoryItem> packs;

  /// The package size that a hit with the barcode of the food names.
  final String? hitWeight;

  /// The pack a new package of the food is made after (K33, K51): the first
  /// one, with the size of the hit where it has none of its own.
  InventoryItem get newPack => (packs.first.weight?.trim() ?? '').isEmpty
      ? packs.first.copyWith(weight: hitWeight)
      : packs.first;
}

/// A hit of the product search.
final class ProductSearchHitSource extends ProductSearchRowSource {
  /// Creates the source of [hit].
  const new(this.hit, {this.plainIcon, this.isOwnProduct = false});

  /// The search hit.
  final OffProductSearchResult hit;

  /// The drawn icon of the plain food of the same answer with the hit's name.
  final ItemIcon? plainIcon;

  /// Whether the hit is a product of its own (K51): under its searched code
  /// its values differ from the own pack, or from an earlier hit of the same
  /// name and brand.
  final bool isOwnProduct;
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
    this.typedTake,
    this.typedView,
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

  /// What the plus takes of the typed amount (K62); null when it takes its
  /// usual amount.
  final CollectedMeasure? typedTake;

  /// How the row shows while an amount is typed (K62); null without one.
  final ProductSearchTypedView? typedView;

  /// The kcal the row shows: per 100 g or ml, or for the typed amount.
  double? get shownKcal => _shown(nutrition?.per100Kcal);

  /// The F, KH and E the row shows, as [shownKcal].
  ({double? fat, double? carbs, double? protein}) get shownMacros => (
    fat: _shown(nutrition?.per100Fat),
    carbs: _shown(nutrition?.per100Carbs),
    protein: _shown(nutrition?.per100Protein),
  );

  // Computed from the exact values per 100; the widgets round once.
  double? _shown(double? per100) => switch (typedView?.forAmount) {
    final amount? when per100 != null => per100 * amount.value / 100,
    _ => per100,
  };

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

  /// The one rule for the right end of the second line (K50), the first case
  /// that fits; in the diary ([isDiary]) no package size shows. Null for
  /// nothing. The plain foods on top say their basis instead (K17). While an
  /// amount is typed, only the rows per 100 below "für …" say one (K62).
  ProductSearchRowEnd? end({required bool isDiary}) {
    final view = typedView;
    // Also a row that lacks a value: its kcal stay per 100 (K19).
    if (view != null && view.saysBasis) {
      return ProductSearchBasisEnd(per100Ml: per100Ml);
    }
    if (!hasPlusValues) return null;
    if (source case ProductSearchGenericSource(:final namesBasis)
        when view == null) {
      return namesBasis ? ProductSearchBasisEnd(per100Ml: per100Ml) : null;
    }
    if (stock case final stock?) return ProductSearchStockEnd(stock);
    if (view?.forAmount != null) return null;
    if (size case final size? when !isDiary) return ProductSearchSizeEnd(size);
    return per100Ml && view == null ? const ProductSearchMilliliterEnd() : null;
  }

  /// The barcode by which the row also stands for a pack of the Vorrat (S37):
  /// that of a hit, unless it is a product of its own.
  String? get stockBarcode => switch (source) {
    ProductSearchHitSource(:final hit, isOwnProduct: false) => hit.code,
    _ => null,
  };

  /// The key of a hit that is collected under a key of its own, else null.
  String? get ownProductKey => switch (source) {
    ProductSearchHitSource(:final hit)
        when foodKey != productSearchFoodKey(hit.name, hit.brand) =>
      foodKey,
    _ => null,
  };

  /// This hit row under a key of its own, so it is collected apart from
  /// another hit of the same name and brand. A Vorrat pack with its barcode
  /// still counts for it (S37).
  ProductSearchRow withOwnKey() => _underOwnKey(isOwnProduct: false);

  /// This hit row as a product of its own (K51): under a key of its own, and
  /// no Vorrat pack counts for it.
  ProductSearchRow asOwnProduct() => _underOwnKey(isOwnProduct: true);

  ProductSearchRow _underOwnKey({required bool isOwnProduct}) {
    final source = this.source;
    if (source is! ProductSearchHitSource) return this;
    final hit = source.hit;
    final (kcal, fat, carbs, protein) = productSearchShownValues(nutrition);
    return ProductSearchRow(
      id: id,
      foodKey:
          '${productSearchFoodKey(hit.name, hit.brand)}'
          '|${hit.code}|$kcal|$fat|$carbs|$protein|$size',
      source: ProductSearchHitSource(
        hit,
        plainIcon: source.plainIcon,
        isOwnProduct: isOwnProduct,
      ),
      name: name,
      nutrition: nutrition,
      imageUrl: imageUrl,
      size: size,
      per100Ml: per100Ml,
    );
  }

  /// This row with what the plus [take]s of the typed amount, and how it
  /// shows for it (K62).
  ProductSearchRow withTyped(
    CollectedMeasure? take,
    ProductSearchTypedView view,
  ) => ProductSearchRow(
    id: id,
    foodKey: foodKey,
    source: source,
    name: name,
    nutrition: nutrition,
    imageUrl: imageUrl,
    size: size,
    stock: stock,
    per100Ml: per100Ml,
    typedTake: take,
    typedView: view,
  );

  /// The packs of the food in the Vorrat, the one to eat from first.
  List<InventoryItem> get packs => switch (source) {
    ProductSearchOwnPackSource(:final packs) ||
    ProductSearchRecentSource(:final packs) => packs,
    ProductSearchHitSource() || ProductSearchGenericSource() => const [],
  };
}
