import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_search_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_pick_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_recipe_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_scan_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The ways of "Welches nimmst du?" that start from what the cook does in the
/// sheet: a tapped Vorrat food, a scan, and "Mit KI schätzen".
abstract final class KochmodusPickInputFlow {
  const new _();

  /// The Vorrat food [item] tapped under [name], if the Vorrat still holds
  /// it.
  static Future<KochmodusPickStep> stock(
    BuildContext context,
    KochmodusPickSearchController search, {
    required InventoryItem item,
    required String name,
  }) async {
    final gone = AppLocalizations.of(context)!.kochmodusPickerItemGone;
    if (!await search.isStocked(item.id)) {
      return (picked: null, message: gone);
    }
    return (
      picked: (items: [item], name: name, fromStock: true),
      message: null,
    );
  }

  /// A scan: its Vorrat packs are the pick. Any other product goes on as in
  /// the recipe search: its one hit is taken, else the hits show under the
  /// barcode in the field [text].
  static Future<KochmodusPickStep> scan(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required KochmodusPickSearchController search,
    required TextEditingController text,
  }) async {
    const backedOut = (picked: null, message: null);
    final barcode = (await scanProductSearchHubBarcode(context))?.trim();
    if (barcode == null || barcode.isEmpty || !context.mounted) {
      return backedOut;
    }
    final packs = productSearchHubStockPacks(context, args, barcode);
    if (packs.isNotEmpty) {
      return (
        picked: (items: packs, name: packs.first.name, fromStock: true),
        message: null,
      );
    }
    text.text = barcode;
    final hits = await search.searchNow(barcode);
    if (!context.mounted || hits.length != 1) return backedOut;
    return await KochmodusPickFlow.brand(
      context,
      args,
      hit: hits.single,
      name: null,
    );
  }

  /// "Mit KI schätzen" with the [typed] word: "Hab ich" estimates the line's
  /// food; "Austauschen" ([swap]) the typed one, or opens the page under
  /// [pageKey] without one. No estimate while [offline].
  static Future<KochmodusPickStep> estimate(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required String typed,
    required bool swap,
    required bool offline,
    required Key pageKey,
  }) async {
    if (swap && typed.isEmpty) {
      return await KochmodusPickFlow.aiPage(context, args, pageKey: pageKey);
    }
    if (offline) {
      final failed = AppLocalizations.of(context)!.foodEstimateFailed;
      return (picked: null, message: failed);
    }
    return await KochmodusPickFlow.guess(
      context,
      args,
      word: swap ? typed : null,
      pageKey: pageKey,
    );
  }
}
