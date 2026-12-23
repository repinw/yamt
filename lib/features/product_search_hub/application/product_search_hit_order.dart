import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// The generic food (#967) on top of the brand hits: its kcal per 100 g, or
/// per 100 ml when `per100Ml`.
typedef ProductSearchGenericFood = ({double kcal, bool per100Ml});

/// How far the kcal of a hit may lie from those of the generic food, as a
/// share of the latter, and still count as close (K20).
const _closeKcalShare = 0.3;

/// Whether [hit] counts per 100 ml: the server gave its values so (S66), its
/// package size is a volume, or the Vorrat holds the food in ml
/// ([milliliterFoods]).
bool productSearchHitPer100Ml(
  OffProductSearchResult hit,
  Set<String> milliliterFoods,
) =>
    hit.per100Ml ||
    parseProductSearchPackageSize(hit.packageWeight)?.unit ==
        InventoryAmountUnit.milliliter ||
    milliliterFoods.contains(productSearchFoodKey(hit.name, hit.brand));

/// [hits] in the order of K20; where this decides nothing, they keep the
/// order of the search.
///
/// Without a [generic] food, the hits whose name is the typed word [query]
/// come first. With one, the groups come first and the name only orders
/// inside each: in its unit and close in kcal, in its unit and far, in the
/// other unit and close, in the other unit and far, without kcal. A hit
/// without brand that only repeats the generic food is left out (S17).
List<OffProductSearchResult> productSearchOrderHits(
  List<OffProductSearchResult> hits, {
  required String query,
  required Set<String> milliliterFoods,
  ProductSearchGenericFood? generic,
}) {
  bool isNamed(OffProductSearchResult hit) =>
      isProductSearchTypedWord(hit.name, query);

  bool isClose(double kcal) =>
      generic != null &&
      (kcal - generic.kcal).abs() <= generic.kcal * _closeKcalShare;

  bool repeatsGeneric(OffProductSearchResult hit) {
    final kcal = hit.nutrition?.per100Kcal;
    return (hit.brand?.trim() ?? '').isEmpty &&
        isNamed(hit) &&
        kcal != null &&
        isClose(kcal);
  }

  int group(OffProductSearchResult hit) {
    if (generic == null) return 0;
    final kcal = hit.nutrition?.per100Kcal;
    if (kcal == null) return 4;
    final isOtherUnit =
        productSearchHitPer100Ml(hit, milliliterFoods) != generic.per100Ml;
    return (isOtherUnit ? 2 : 0) + (isClose(kcal) ? 0 : 1);
  }

  int rank(OffProductSearchResult hit) =>
      group(hit) * 2 + (isNamed(hit) ? 0 : 1);

  final ordered = hits.whereNot(repeatsGeneric).toList();
  // A merge sort keeps the order of the search inside a rank.
  mergeSort<OffProductSearchResult>(
    ordered,
    compare: (a, b) => rank(a).compareTo(rank(b)),
  );
  return ordered;
}
