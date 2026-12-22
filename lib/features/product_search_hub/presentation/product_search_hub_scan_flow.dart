import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_recipe_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_coordinator.dart';

/// Scans a barcode into the search.
///
/// While foods are collected ([isCollecting]), one found product joins them
/// with the amount the plus takes (S11). A recipe line takes a Vorrat pack of
/// it, or the one catalog hit, without a tap.
Future<void> scanIntoProductSearch({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchHubBarcodeScan scan,
  required TextEditingController searchController,
  required ProductSearchHubSearchCoordinator search,
  required bool isCollecting,
  required VoidCallback onNothingScanned,
  required ValueChanged<ProductSearchRow> onScanned,
  required ValueChanged<List<InventoryItem>> onStockPicked,
  required ValueChanged<OffProductSearchResult> onProductSelected,
}) async {
  final scanned = await scan(context: context);
  if (!context.mounted) return;
  final barcode = scanned?.trim() ?? '';
  if (barcode.isEmpty) return onNothingScanned();
  searchController.text = barcode;
  if (args.isRecipe) {
    final packs = productSearchHubStockPacks(context, args, barcode);
    if (packs.isNotEmpty) return onStockPicked(packs);
    final found = await search.searchNow(barcode);
    if (context.mounted && found?.length == 1) onProductSelected(found!.single);
    return;
  }
  if (!isCollecting) return search.handleSearchChanged(barcode);
  // A newer search replaced the scan's: its rows are not of this barcode.
  if (await search.searchNow(barcode) == null || !context.mounted) return;
  // An unknown barcode, or one with several products, stays on the page.
  final rows = search.brandRows;
  if (rows.length == 1 && rows.single.hasPlusValues) onScanned(rows.single);
}
