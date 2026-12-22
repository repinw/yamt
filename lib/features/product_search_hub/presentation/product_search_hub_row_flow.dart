import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';

/// Opens the page for the one food of [row] (K29). An own pack in the diary
/// is eaten from the Vorrat; elsewhere it starts from one new package, as a
/// recent food does. While collecting, every food of the Vorrat with
/// something left is taken from there in the diary.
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
  if (args.isDiary && isCollecting && row.packs.isNotEmpty) {
    await collectProductSearchStockPage(
      context: context,
      args: args,
      packs: row.packs,
    );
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
    case ProductSearchOwnPackSource(:final packs) when args.isDiary:
      return await eatProductSearchHubOwnPack(
        context: context,
        args: args,
        pack: packs.first,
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
  }
  return false;
}
