import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion_queue.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_shelf_choices_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_suggestion_queue_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_suggestion_views.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_list_shelf_grid.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_empty_message.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_offer_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tiles of the tab "Vorschläge" as slivers. A tap puts one piece on the
/// list, a long press opens the amount, the cross pushes the suggestion
/// behind the others. When the suggestions failed to load, [error] shows.
class ShoppingSuggestionTab extends ConsumerWidget {
  /// Creates the tab.
  const new({
    required this.suggestions,
    required this.flyTo,
    this.error,
    super.key,
  });

  /// The raw suggestions value to filter and display.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// What shows when the suggestions failed to load, such as a retry button
  /// of the feature that owns them.
  final Widget? error;

  /// The tab "Liste", which a tapped tile flies into.
  final GlobalKey flyTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return switch (suggestions) {
      AsyncError() => SliverToBoxAdapter(child: error),
      AsyncData(:final value) => _tiles(context, ref, l10n, value),
      _ => const SliverToBoxAdapter(),
    };
  }

  Widget _tiles(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<ShoppingSuggestion> all,
  ) {
    final list = ShoppingSuggestionList(all);
    final visible = ref.watch(shoppingVisibleSuggestionsProvider(list));
    if (visible.isEmpty) {
      return SliverToBoxAdapter(
        child: ShoppingEmptyMessage(message: l10n.shoppingSuggestionsAllListed),
      );
    }
    final byKey = {
      for (final suggestion in visible)
        shoppingSuggestionKey(suggestion): suggestion,
    };
    final groups = ref.watch(shoppingSuggestionGroupsProvider(list));
    final choices =
        ref.watch(shoppingShelfChoicesControllerProvider).value ?? const {};
    final now = ref.watch(clockProvider)();
    return ShoppingListShelfGrid(
      groups: groups,
      actions: ShoppingTileActions(
        flyTo: flyTo,
        reasonOf: (context, item) =>
            _reason(context, l10n, now, byKey[item.id]),
        onTap: (item) => ShoppingListEntryFlow.run(
          context,
          ref,
          (controller) => controller.addItem(
            name: item.name,
            brand: item.brand,
            plannedFor: item.plannedFor,
            stock: item.stock,
            isPrivate: ref
                .read(shoppingListScopeControllerProvider)
                .addsPrivate,
          ),
        ),
        onLongPress: (item) => showShoppingOfferSheet(
          context,
          item: item,
          placement: placeShoppingItem(item.name, choices, brand: item.brand),
        ),
        onPushBack: (item) => ref
            .read(shoppingSuggestionQueueControllerProvider.notifier)
            .pushBack(
              ShoppingSuggestion(name: item.name, brand: item.brand),
              current: all,
            ),
      ),
    );
  }

  String _reason(
    BuildContext context,
    AppLocalizations l10n,
    DateTime now,
    ShoppingSuggestion? suggestion,
  ) {
    if (suggestion == null) return '';
    final plan = suggestion.plannedFor;
    if (plan != null) {
      return shoppingPlannedForText(context, plan, now: now);
    }
    return suggestion.isOutOfStock
        ? l10n.shoppingListOutOfStock
        : suggestion.isLowStock
        ? l10n.shoppingListLowStock
        : l10n.shoppingListPurchaseCount(suggestion.purchaseCount);
  }
}
