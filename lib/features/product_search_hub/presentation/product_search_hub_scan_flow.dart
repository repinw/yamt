import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_recipe_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_coordinator.dart';

/// Scans a barcode for a picker of its own; `null` when the cook leaves
/// without one.
Future<String?> scanProductSearchHubBarcode(BuildContext context) =>
    openProductSearchHubBarcodeScanner(context: context);

/// Scans a barcode into a search whose camera does not open under the field
/// ([ProductSearchHubRouteArgs.scansInline]). The search shows the hits for
/// it; a scan never collects by itself (K51). A recipe line takes a Vorrat
/// pack of the code, or the one catalog hit, without a tap.
Future<void> scanIntoProductSearch({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required TextEditingController searchController,
  required ProductSearchHubSearchCoordinator search,
  required VoidCallback onNothingScanned,
  required ValueChanged<List<InventoryItem>> onStockPicked,
  required ValueChanged<OffProductSearchResult> onProductSelected,
}) async {
  final scanned = await scanProductSearchHubBarcode(context);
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
  search.handleSearchChanged(barcode);
}
