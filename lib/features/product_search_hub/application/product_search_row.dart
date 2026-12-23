import 'package:meta/meta.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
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

/// What the plus takes of the amount typed with a food (K62). `isWhole` when
/// that is all of the typed amount, which the row then shows.
typedef ProductSearchTypedTake = ({CollectedMeasure amount, bool isWhole});

/// What stands at the right end of a row's second line (K50).
sealed class ProductSearchRowEnd {
  const new();
}

/// The typed amount, which the plus takes (K62).
final class ProductSearchTypedEnd extends ProductSearchRowEnd {
  /// Creates the end for [amount].
  const new(this.amount);

  /// The typed amount.
  final CollectedMeasure amount;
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
  final ProductSearchTypedTake? typedTake;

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

  /// The one rule for the right end of the second line (K50), the first case
  /// that fits; in the diary ([isDiary]) no package size shows. Null for
  /// nothing. The plain foods on top say their basis instead (K17), unless the
  /// plus takes the typed amount (K62).
  ProductSearchRowEnd? end({required bool isDiary}) {
    if (!hasPlusValues) return null;
    if (typedTake case (:final amount, isWhole: true)) {
      return ProductSearchTypedEnd(amount);
    }
    if (stock case final stock?) return ProductSearchStockEnd(stock);
    if (size case final size? when !isDiary) return ProductSearchSizeEnd(size);
    return per100Ml ? const ProductSearchMilliliterEnd() : null;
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

  /// This row with what the plus takes of the typed amount (K62).
  ProductSearchRow withTypedTake(ProductSearchTypedTake? take) =>
      ProductSearchRow(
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
      );

  /// The packs of the food in the Vorrat, the one to eat from first.
  List<InventoryItem> get packs => switch (source) {
    ProductSearchOwnPackSource(:final packs) ||
    ProductSearchRecentSource(:final packs) => packs,
    ProductSearchHitSource() || ProductSearchGenericSource() => const [],
  };
}
