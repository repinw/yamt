import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_favorites.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_tray_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the amount sheet of a tile that is not on the list ([item], a
/// product on offer or a stored entry): plus and minus count in the sheet
/// alone, the button "Auf die Liste" puts that many on the list, and closing
/// it leaves the list as it is. The product can be saved as a favorite or
/// dropped as one here; the sheet stays open. A stored entry ([isStored])
/// comes back on its own list; with [canDelete] it can be deleted for good.
Future<void> showShoppingOfferSheet(
  BuildContext context, {
  required ShoppingListItem item,
  String? imageUrl,
  bool isStored = false,
  bool canDelete = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _OfferSheet(
    item: item,
    imageUrl: imageUrl,
    isStored: isStored,
    canDelete: canDelete,
  ),
);

class _OfferSheet extends ConsumerStatefulWidget {
  const new({
    required this.item,
    required this.imageUrl,
    required this.isStored,
    required this.canDelete,
  });

  final ShoppingListItem item;
  final String? imageUrl;
  final bool isStored;
  final bool canDelete;

  @override
  ConsumerState<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends ConsumerState<_OfferSheet> {
  var _quantity = 1;

  void _add() {
    final item = widget.item;
    final isPrivate = ref.read(shoppingListScopeControllerProvider).addsPrivate;
    ShoppingTrayFlow.showAll(ref);
    unawaited(
      ShoppingListEntryFlow.run(
        context,
        ref,
        // A stored tile comes back on its own list, whatever the scope.
        (controller) => widget.isStored
            ? controller.addSavedItem(item, quantity: _quantity)
            : controller.addItem(
                name: item.name,
                brand: item.brand,
                plannedFor: item.plannedFor,
                recipe: item.recipes.firstOrNull,
                stock: item.stock,
                quantity: _quantity,
                isPrivate: isPrivate,
              ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await askConfirmation(
      context,
      title: l10n.shoppingRecentDeleteTitle(widget.item.name),
      deed: l10n.shoppingRecentDeleteAction,
      consequence: l10n.shoppingRecentDeleteMessage,
    );
    if (!confirmed || !mounted) return;
    final view = ref.read(shoppingListScopeControllerProvider);
    unawaited(
      ShoppingListEntryFlow.run(
        context,
        ref,
        (controller) => controller.removeTicked(widget.item.id, view: view),
      ),
    );
    Navigator.of(context).pop();
  }

  /// The stored entry that stands for the product of this sheet, if any.
  ShoppingListItem? _stored(List<ShoppingListItem> items) => widget.isStored
      ? items.where((item) => item.id == widget.item.id).firstOrNull
      : shoppingEntryOfProduct(items, widget.item);

  Widget _favoriteButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entry = ref.watch(
      shoppingListControllerProvider.select(
        (state) => _stored(state.asData?.value ?? const []),
      ),
    );
    final isFavorite = entry?.isFavorite ?? false;
    return FilledButton.tonalIcon(
      key: ShoppingListPageKeys.sheetFavorite,
      onPressed: () => unawaited(
        ShoppingListEntryFlow.run(
          context,
          ref,
          (controller) => entry == null || !entry.isFavorite && !widget.isStored
              ? controller.saveAsFavorite(widget.item)
              : controller.toggleFavorite(entry.id),
        ),
      ),
      icon: Icon(isFavorite ? Icons.star_rounded : Icons.star_border_rounded),
      label: Text(
        isFavorite
            ? l10n.shoppingListRemoveFavorite
            : l10n.shoppingListAddFavorite,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    final plan = widget.isStored ? null : item.plannedFor;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.md,
        AppSpacing.xxl,
        AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShoppingSheetHeader(
            item: item,
            imageUrl: widget.imageUrl,
            note: plan == null
                ? ''
                : shoppingPlannedForText(
                    context,
                    plan,
                    now: ref.watch(clockProvider)(),
                  ),
            quantity: _quantity,
            onDecrease: _quantity > 1
                ? () => setState(() => _quantity--)
                : null,
            onIncrease: () => setState(() => _quantity++),
          ),
          const SizedBox(height: AppSpacing.md),
          _favoriteButton(context),
          const SizedBox(height: AppSpacing.xs),
          if (widget.canDelete) ...[
            TextButton(
              key: ShoppingListPageKeys.traySheetDelete,
              onPressed: () => unawaited(_delete()),
              child: Text(l10n.shoppingRecentDeleteAction),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          FilledButton(
            key: ShoppingListPageKeys.traySheetAdd,
            onPressed: _add,
            child: Text(l10n.shoppingSheetAddToListAction),
          ),
        ],
      ),
    );
  }
}
