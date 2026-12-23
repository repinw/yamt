import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_entry_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens edited entries from the hub search view.
typedef ProductSearchHubSearchEditedEntryOpener =
    Future<ProductSearchHubEditedResult?> Function(AppLocalizations l10n);

/// Coordinates keyboard and view state while opening an edited search entry.
/// The keyboard comes back after a cancel, and once the food has joined the
/// collection (S75), as [additions] counts; not when the food was saved at
/// once and the page closes.
Future<void> openProductSearchHubSearchEditedEntry({
  required BuildContext context,
  required bool isOpeningEntry,
  required ValueChanged<bool> setOpeningEntry,
  required VoidCallback hideKeyboard,
  required VoidCallback restoreKeyboard,
  required ValueGetter<int> additions,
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
    final before = additions();
    await onResult(result);
    if (!context.mounted || additions() == before) {
      return;
    }
  }
  restoreKeyboard();
}
