import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_generic_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';

/// Opens the page for the one food of [row] (K29). An own pack in the diary
/// is eaten from the Vorrat; elsewhere it starts from one new package, as a
/// recent food does, and as the plain food it is when it is one (S47). While
/// collecting, every food of the Vorrat with something left is taken from
/// there in the diary, also for a hit with its barcode (S39). A plain food
/// (#967) is completed without the editor.
///
/// Returns whether the food was eaten from the Vorrat here, so the search
/// closes.
Future<bool> openProductSearchRow({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchRow row,
  required bool isCollecting,
  required ProductSearchHubSourceBlocker isSourceBlocked,
  required ProductSearchHubResultCompleter completeResult,
}) async {
  if (args.isDiary && isCollecting) {
    final packs = await ProviderScope.containerOf(
      context,
      listen: false,
    ).read(productSearchCollectionControllerProvider.notifier).stockPacks(row);
    if (!context.mounted) return false;
    if (packs.isNotEmpty) {
      await collectProductSearchStockPage(
        context: context,
        args: args,
        packs: packs,
      );
      return false;
    }
  }
  // An own pack is eaten from the Vorrat in the diary, a plain food too (S47).
  if (row.source case ProductSearchOwnPackSource(:final packs)
      when args.isDiary) {
    return await eatProductSearchHubOwnPack(
      context: context,
      args: args,
      pack: packs.first,
    );
  }
  if (row.genericFood case final food?) {
    final result = await productSearchGenericPick(
      context: context,
      args: args,
      food: food,
      name: row.name!,
    );
    if (result != null && context.mounted) {
      await completeResult(sourceKey: row.id, result: result);
    }
    return false;
  }
  switch (row.source) {
    case ProductSearchHitSource(:final hit):
      await editAndSaveProductSearchHubProduct(
        context: context,
        args: args,
        product: hit,
        isSourceBlocked: isSourceBlocked,
        completeResult: completeResult,
      );
    case ProductSearchRecentSource(:final item):
      await editAndSaveProductSearchHubRecentItem(
        context: context,
        args: args,
        item: item,
        isSourceBlocked: isSourceBlocked,
        completeResult: completeResult,
      );
    case ProductSearchOwnPackSource(:final packs):
      await editAndSaveProductSearchHubRecentItem(
        context: context,
        args: args,
        item: packs.first,
        isSourceBlocked: isSourceBlocked,
        completeResult: completeResult,
      );
    // Completed above: a generic row always has its plain food.
    case ProductSearchGenericSource():
      break;
  }
  return false;
}
