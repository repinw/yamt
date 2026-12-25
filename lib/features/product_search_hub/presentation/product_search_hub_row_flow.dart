import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_item_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_generic_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The name of [row] as it shows, which its collected food keeps (S89).
String productSearchRowName(BuildContext context, ProductSearchRow row) =>
    row.name ?? AppLocalizations.of(context)!.productSearchNoBrand;

/// Opens the page for the one food of [row] (K29). A food with a pack in the
/// Vorrat is eaten from there in the diary (S55); elsewhere it starts from
/// one new package, as a recent food does, and as the plain food it is when
/// it is one (S47). While collecting, every food of the Vorrat with something
/// left is taken from there in the diary, also for a hit with its barcode
/// (S39). A plain food (#967) is completed without the editor. An eat page of
/// the Vorrat and a plain food start with the typed amount that the row's plus
/// takes (K62).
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
  final typed = row.typedTake;
  final rowName = productSearchRowName(context, row);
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
        rowName: rowName,
        typed: typed,
      );
      return false;
    }
  }
  // A food of the Vorrat with something left is eaten from there in the
  // diary: an own pack, a plain food too (S47), and a "Zuletzt" row (S55).
  // A "Zuletzt" food without any value cannot be eaten from the Vorrat: its
  // row opens the editor, where the values are added.
  final pack = typed == null || row.packs.isEmpty
      ? row.packs.firstOrNull
      : collectedStockPack(row.packs, typed.value);
  if (args.isDiary &&
      pack != null &&
      (row.source is! ProductSearchRecentSource ||
          (pack.nutrition?.hasAnyNutritionValue ?? false))) {
    return await _eatOwnPack(
      context: context,
      args: args,
      pack: pack,
      typed: typed,
    );
  }
  if (row.genericFood case final food?) {
    final result = await productSearchGenericPick(
      context: context,
      args: args,
      row: row,
      food: food,
      typed: typed,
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

/// Eats an own pack from the Vorrat on the eat sheet of its stock, as the
/// Vorrat does (S19). Returns whether an entry or a plan was saved.
Future<bool> _eatOwnPack({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryItem pack,
  required CollectedMeasure? typed,
}) async {
  final request = await showInventoryItemEatSheet(
    context: context,
    item: pack,
    initialInventoryAmount: collectedStartAmount(pack, typed),
    initialLoggedAt: args.preselectedLoggedAt,
    initialMealType: args.preselectedMealType,
  );
  if (request == null || !context.mounted) return false;
  final entry = await InventoryItemEatFlow.logRequest(
    context: context,
    item: pack,
    request: request,
  );
  return entry != null;
}
