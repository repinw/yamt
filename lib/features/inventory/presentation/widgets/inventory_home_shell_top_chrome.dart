import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_shell_tab_top_chrome.dart';
import 'package:yamt/core/widgets/home_shell_top_sliver_chrome.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meal_selection_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/'
    'shopping_header_tool.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Home-shell top chrome for the inventory tab.
class InventoryHomeShellTopChrome extends ConsumerWidget {
  /// Creates inventory top chrome.
  const new({super.key, this.tools = const <Widget>[]});

  /// Key of the button that turns the selection into a meal.
  static const confirmSelectionKey = Key('inventory_selection_confirm');

  /// Tools of the current view, placed before Einkauf.
  final List<Widget> tools;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selectionState = ref.watch(preparedMealSelectionControllerProvider);
    return HomeShellTabTopChrome(
      // While selecting, the header holds the selection actions.
      pinned: selectionState.isSelectionMode,
      showMenu: !selectionState.isSelectionMode,
      // Only catalog foods: confirming waits for a stock food (#728).
      kicker:
          selectionState.isSelectionMode &&
              selectionState.selectedItemIds.isEmpty
          ? l10n.preparedMealSelectionNeedsStockFood
          : null,
      title: selectionState.isSelectionMode
          ? l10n.preparedMealSelectionCount(selectionState.selectedCount)
          : l10n.inventoryPageTitle,
      tools: _buildTools(ref, l10n, selectionState),
    );
  }

  List<Widget> _buildTools(
    WidgetRef ref,
    AppLocalizations l10n,
    PreparedMealSelectionState selectionState,
  ) {
    if (selectionState.isSelectionMode) {
      return _buildSelectionActions(ref, l10n, selectionState);
    }

    return [...tools, const ShoppingHeaderTool()];
  }

  /// Icon buttons with their words as tooltips: labelled buttons leave the
  /// title "2 ausgewählt" no room on a phone.
  List<Widget> _buildSelectionActions(
    WidgetRef ref,
    AppLocalizations l10n,
    PreparedMealSelectionState selectionState,
  ) {
    final canConfirmSelection = selectionState.canConfirm;
    return [
      IconButton(
        tooltip: l10n.inventoryReceiptReviewCancelAction,
        onPressed: () {
          ref
              .read(preparedMealSelectionControllerProvider.notifier)
              .clearSelection();
        },
        icon: const Icon(Icons.close_rounded),
      ),
      IconButton.filledTonal(
        key: confirmSelectionKey,
        tooltip: l10n.preparedMealBindAction,
        onPressed: canConfirmSelection
            ? () {
                ref
                    .read(preparedMealSelectionControllerProvider.notifier)
                    .confirmSelection();
              }
            : null,
        icon: const Icon(Icons.check_rounded),
      ),
    ];
  }
}

/// Strip behind the status bar that goes before [InventoryHomeShellTopChrome]:
/// the header scrolls away and leaves the content below the status bar.
/// While a selection pins the header, the header holds the inset itself.
class InventoryHomeShellStatusBarSliver extends ConsumerWidget {
  /// Creates the strip.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelecting = ref.watch(
      preparedMealSelectionControllerProvider.select(
        (state) => state.isSelectionMode,
      ),
    );
    return isSelecting
        ? const SliverToBoxAdapter()
        : const HomeShellStatusBarSliver();
  }
}
