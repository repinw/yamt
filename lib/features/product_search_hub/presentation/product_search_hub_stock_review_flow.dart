import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_stock_add_result.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';

/// Shows the Vorrat page for [result] before it is saved. "Bearbeiten" there
/// opens the editor and comes back to the page with the edited product.
///
/// Returns [result] with the picked count of packages, or of pieces for a
/// plain food without packages (S51), or null when the user
/// closes the page. With [offersEat], the user may eat the product instead
/// (`eats`), or plan it from the picked packages on the day `planOn` (#946).
/// With [collects] the page's button says "Hinzufügen" (K52). A food without
/// a pack shows, and is returned, as one pack of the [typed] amount (K62);
/// "Bearbeiten" does not take that amount into the editor. With [offersMore]
/// the page has "Noch etwas", and the result then joins a collection.
Future<
  ({InventoryReceiptManualProductResult result, bool eats, DateTime? planOn})?
>
reviewProductSearchHubStockResult({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
  bool offersEat = false,
  bool collects = false,
  bool offersMore = false,
  CollectedMeasure? typed,
}) async {
  var packages = 1;
  InventoryReceiptManualProductResult typedPack(
    InventoryReceiptManualProductResult result,
  ) => typed == null ? result : _withTypedPack(result, typed);
  final shown = await showProductSearchHubPickPage<InventoryStockAddResult>(
    context: context,
    args: args,
    result: result,
    show: (current) => showInventoryStockAddPage(
      context: context,
      item: typedPack(current).item,
      initialPackages: packages,
      offersEat: offersEat,
      collects: collects,
      // A food that still lacks a value joins no collection by "Noch etwas"
      // (K19).
      offersMore:
          offersMore &&
          hasProductSearchPlusValues(typedPack(current).item.nutrition),
    ),
    isEdit: (step) {
      if (step case InventoryStockAddEdit(packages: final count)) {
        packages = count;
        return true;
      }
      return false;
    },
  );
  final current = typedPack(shown.result);
  return switch (shown.step) {
    null || InventoryStockAddEdit() => null,
    InventoryStockAddConfirmed(:final packages, :final collectsMore) => (
      result: collectsMore
          ? _withCount(current, packages).joiningCollection()
          : _withCount(current, packages),
      eats: false,
      planOn: null,
    ),
    InventoryStockAddEat() => (result: current, eats: true, planOn: null),
    InventoryStockAddPlan(:final day, :final packages) => (
      result: _withCount(current, packages),
      eats: false,
      planOn: day,
    ),
  };
}

// [result] as one pack of the [typed] amount, where its food names no pack
// yet.
InventoryReceiptManualProductResult _withTypedPack(
  InventoryReceiptManualProductResult result,
  CollectedMeasure typed,
) {
  final item = result.item;
  final size = parseProductSearchPackageSize(item.weight);
  return collectedVorratPlus(item, size) != null
      ? result
      : result.withItem(
          // The stock takes whole units, at least one (S64).
          stockItemWithPackWeight(
            item,
            max(1, typed.value.round()),
            typed.unit,
          ),
        );
}

// [result] with the [count] of the Vorrat page: that many pieces of one plain
// food, else that many packages.
InventoryReceiptManualProductResult _withCount(
  InventoryReceiptManualProductResult result,
  int count,
) => isPlainFoodInPieces(result.item)
    ? result.withItem(stockItemWithPieces(result.item, count, null))
    : result.withPackages(count);
