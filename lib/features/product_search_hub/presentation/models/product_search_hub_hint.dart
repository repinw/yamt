import 'package:yamt/features/product_search_hub/domain/product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The hint of the search field.
extension ProductSearchHubHint on ProductSearchHubRouteArgs {
  /// The hint of the empty search field, which names the way in (K9).
  String searchHint(AppLocalizations l10n) {
    if (isRecipe) return l10n.productSearchHintRecipe;
    final line = (item?.ocrName ?? item?.name ?? '').trim();
    return switch (mode) {
      ProductSearchHubMode.inventory => l10n.productSearchHintInventory,
      ProductSearchHubMode.diary => l10n.productSearchHintEat,
      ProductSearchHubMode.mealFood => l10n.productSearchHintCombine,
      // A new line without a name has nothing to ask about.
      ProductSearchHubMode.selection when line.isEmpty =>
        l10n.productSearchHubSearchHint,
      ProductSearchHubMode.selection =>
        isReceiptLine
            ? l10n.productSearchHintReceiptLine(line)
            : l10n.productSearchHintReplace,
    };
  }
}
