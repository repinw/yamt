import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_ticks_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_amount_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_closing_list.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_home.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_page_top.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_shop_foot.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_shop_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The list in its two states, "Zuhause" and "Im Laden". It remembers what
/// was ticked since the page opened, for "Zurückholen".
class ShoppingPageBody extends ConsumerStatefulWidget {
  /// Creates the body.
  const new({
    required this.view,
    required this.isInShop,
    required this.onAdd,
    required this.suggestions,
    required this.stockImages,
    this.onRetrySuggestions,
    super.key,
  });

  /// What the page shows.
  final ShoppingPageView view;

  /// Whether "Im Laden" is picked.
  final bool isInShop;

  /// Goes to "Zuhause".
  final VoidCallback onAdd;

  /// What the plans need and the stock runs out of.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// The current image of each Vorrat item by its id.
  final ValueNotifier<Map<String, String>> stockImages;

  /// Loads the suggestions again.
  final VoidCallback? onRetrySuggestions;

  @override
  ConsumerState<ShoppingPageBody> createState() => _ShoppingPageBodyState();
}

class _ShoppingPageBodyState extends ConsumerState<ShoppingPageBody> {
  /// Ids of the entries ticked since the page opened, the last one last.
  final _ticked = <String>[];

  /// Id of the entry taken back last, whose row the list shows.
  String? _takenBack;

  void _toggle(ShoppingListItem item) {
    setState(() {
      _ticked.remove(item.id);
      if (!item.isDone) _ticked.add(item.id);
      _takenBack = item.isDone ? item.id : null;
    });
    unawaited(
      ref
          .read(shoppingListTicksControllerProvider.notifier)
          .toggle(
            item,
            save: ({required done}) => ShoppingListEntryFlow.run(
              context,
              ref,
              (controller) => controller.setDone(item.id, done: done),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final top = ShoppingPageTop(
      view: widget.view,
      filter: widget.isInShop ? widget.view.filter : widget.view.atHome,
      emptyText: widget.isInShop && _ticked.isNotEmpty
          ? l10n.shoppingShopAllBought
          : l10n.shoppingListEmptyState,
    );
    if (widget.isInShop) return _shop(context, top);
    return ShoppingHome(
      view: widget.view,
      top: top,
      suggestions: widget.suggestions,
      stockImages: widget.stockImages,
      onRetrySuggestions: widget.onRetrySuggestions,
    );
  }

  Widget _shop(BuildContext context, Widget top) {
    final l10n = AppLocalizations.of(context)!;
    final now = ref.watch(clockProvider)();
    final rows = {for (final item in widget.view.filter.entries) item.id: item};
    final last = [for (final id in _ticked.reversed) ?widget.view.bought[id]]
        .firstOrNull;
    return ValueListenableBuilder(
      valueListenable: widget.stockImages,
      builder: (context, images, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: CustomScrollView(
              key: ShoppingListPageKeys.shopList,
              slivers: [
                SliverToBoxAdapter(child: top),
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  sliver: ShoppingClosingList(
                    ids: rows.keys.toList(),
                    reveal: _takenBack,
                    rowBuilder: (id) {
                      final item = rows[id]!;
                      return ShoppingShopRow(
                        item: item,
                        details: shoppingDetailsText(context, item, now: now),
                        amount: shoppingAmountText(l10n, item),
                        imageUrl: shoppingItemImage(item, images),
                        onTap: () => _toggle(item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          ShoppingShopFoot(
            last: last,
            imageUrl: last == null ? null : shoppingItemImage(last, images),
            onTakeBack: () {
              if (last != null) _toggle(last);
            },
            onAdd: widget.onAdd,
          ),
        ],
      ),
    );
  }
}
