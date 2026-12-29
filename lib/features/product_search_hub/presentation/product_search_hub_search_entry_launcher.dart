import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_context.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens edited entries from the hub search view.
typedef ProductSearchHubSearchEditedEntryOpener =
    Future<ProductSearchHubEditedResult?> Function(AppLocalizations l10n);

/// Opens the AI page from a search with [text] in its field.
ProductSearchHubSearchEditedEntryOpener productSearchHubAiEntryOpener(
  BuildContext context,
  ProductSearchHubRouteArgs args,
  String text,
) =>
    (l10n) => openProductSearchHubAiEntry(
      context: context,
      l10n: l10n,
      args: args,
      initialPrompt: productSearchHubAiPrompt(args, text),
    );

/// Opens the form for an own product from a search with [text] in its field.
ProductSearchHubSearchEditedEntryOpener productSearchHubOwnEntryOpener(
  BuildContext context,
  ProductSearchHubRouteArgs args,
  String text,
) =>
    (l10n) => openProductSearchHubCustomEntry(
      context: context,
      l10n: l10n,
      args: args,
      searchQuery: text,
    );

/// Coordinates keyboard and view state while opening an edited search entry.
/// The keyboard comes back with the search: after a cancel, also of a form
/// opened again (S86), and once the food has joined the collection (S75); not
/// when the food was saved and the page closes.
Future<void> openProductSearchHubSearchEditedEntry({
  required BuildContext context,
  required bool isOpeningEntry,
  required ValueChanged<bool> setOpeningEntry,
  required VoidCallback hideKeyboard,
  required VoidCallback restoreKeyboard,
  required Future<void> Function(ProductSearchHubEditedResult) onResult,
  required ProductSearchHubSearchEditedEntryOpener openEntry,
}) async {
  if (isOpeningEntry) {
    return;
  }
  setOpeningEntry(true);
  hideKeyboard();

  final result = await openEntry(AppLocalizations.of(context)!);
  if (!context.mounted) {
    return;
  }
  setOpeningEntry(false);
  if (result != null) {
    await onResult(result);
  }
  if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
    return;
  }
  restoreKeyboard();
}
