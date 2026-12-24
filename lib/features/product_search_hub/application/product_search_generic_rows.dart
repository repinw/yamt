import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_typed_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// How many plain foods stand on top of the hits (K14).
const _genericRowLimit = 3;

/// The rows of the plain [foods] of one answer (#967), below the own packs,
/// in the order of the server. A name takes its addition only when two foods
/// of the answer share it (S23). The foods with an id in [without] are left
/// out.
List<ProductSearchRow> productSearchGenericRows(
  List<GenericFood> foods, {
  Set<String> without = const {},
}) {
  final named = foods.groupListsBy((food) => food.name);
  String rowName(GenericFood food) {
    final note = food.note;
    return note == null || named[food.name]!.length < 2
        ? food.name
        : '${food.name}, $note';
  }

  return [
    for (final food
        in foods
            .whereNot((food) => without.contains(food.id))
            .take(_genericRowLimit))
      ProductSearchRow(
        id: 'generic_${food.id}',
        foodKey: productSearchGenericFoodKey(food.id, rowName(food)),
        source: ProductSearchGenericSource(food),
        name: rowName(food),
        nutrition: food.nutrition,
        per100Ml: food.unit == InventoryAmountUnit.milliliter,
      ),
  ];
}

/// The plain food the brand hits are ordered around (K20): the first one.
ProductSearchGenericFood? productSearchOrderFood(List<GenericFood> foods) {
  final first = foods.firstOrNull;
  final kcal = first?.nutrition.per100Kcal;
  if (first == null || kcal == null) return null;
  return (kcal: kcal, per100Ml: first.unit == InventoryAmountUnit.milliliter);
}

/// The rows of one search: `cards` on top, the `brands` below them (K14),
/// each with its line. Without a `cardLine` there is no card; without a
/// `brandLine` the heading says "je 100 g/ml".
typedef ProductSearchShownRows = ({
  List<ProductSearchRow> cards,
  List<ProductSearchRow> brands,
  ProductSearchGroupLine? cardLine,
  ProductSearchGroupLine? brandLine,
});

/// What a search for [query] shows: on top the own packs of [vorrat] and
/// below them the plain [genericFoods], then the [brandRows]. What stands on
/// top already does not come again (K17, S54). With a [typed] amount each
/// group knows what it shows of it and what the plus takes (K62); the diary
/// ([isDiary]) eats from [vorrat].
ProductSearchShownRows productSearchShownRows({
  required List<InventoryItem> vorrat,
  required String query,
  required List<ProductSearchRow> brandRows,
  required List<GenericFood> genericFoods,
  required CollectedMeasure? typed,
  required bool isDiary,
}) {
  final ownRows = productSearchOwnRows(vorrat, query, brandRows: brandRows);
  final stockedFoods = {for (final row in ownRows) ?row.genericFood?.id};
  final cards = [
    ...ownRows,
    ...productSearchGenericRows(genericFoods, without: stockedFoods),
  ];
  final brands = productSearchWithoutOwnPacks(
    brandRows,
    ownRows,
    isBarcode: productSearchBarcode(query) != null,
  );
  if (typed == null) {
    return (
      cards: cards,
      brands: brands,
      cardLine: cards.isEmpty ? null : (forAmount: null),
      brandLine: null,
    );
  }
  final top = productSearchTypedGroup(
    cards,
    typed,
    isDiary: isDiary,
    vorrat: vorrat,
  );
  final below = productSearchTypedGroup(
    brands,
    typed,
    isDiary: isDiary,
    vorrat: vorrat,
  );
  return (
    cards: top.rows,
    brands: below.rows,
    // No card, no line above it.
    cardLine: cards.isEmpty ? null : top.line,
    brandLine: below.line,
  );
}
