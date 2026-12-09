import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the amount sheet of a tile that is not on the list ([item], a
/// suggestion or a favorite): plus and minus count in the sheet alone, the
/// button "Auf die Liste" puts that many on the list, and closing it leaves
/// the list as it is. A tile that is a stored entry ([isStored], a favorite)
/// can be saved as a favorite or dropped as one here; the sheet stays open.
Future<void> showShoppingOfferSheet(
  BuildContext context, {
  required ShoppingListItem item,
  required ShoppingShelfPlacement placement,
  bool isStored = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _OfferSheet(item: item, placement: placement, isStored: isStored),
);

class _OfferSheet extends ConsumerStatefulWidget {
  const new({
    required this.item,
    required this.placement,
    required this.isStored,
  });

  final ShoppingListItem item;
  final ShoppingShelfPlacement placement;
  final bool isStored;

  @override
  ConsumerState<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends ConsumerState<_OfferSheet> {
  var _quantity = 1;

  void _add() {
    final item = widget.item;
    final isPrivate = ref.read(shoppingListScopeControllerProvider).addsPrivate;
    unawaited(
      ShoppingListEntryFlow.run(
        context,
        ref,
        // A stored tile comes back on its own list, whatever the scope.
        (controller) => widget.isStored
            ? controller.addSavedItem(item.id, quantity: _quantity)
            : controller.addItem(
                name: item.name,
                brand: item.brand,
                plannedFor: item.plannedFor,
                stock: item.stock,
                quantity: _quantity,
                isPrivate: isPrivate,
              ),
      ),
    );
    Navigator.of(context).pop();
  }

  Widget _favoriteButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFavorite = ref.watch(
      shoppingListControllerProvider.select(
        (state) =>
            state.asData?.value
                .where((entry) => entry.id == widget.item.id)
                .firstOrNull
                ?.isFavorite ??
            false,
      ),
    );
    return FilledButton.tonalIcon(
      key: ShoppingListPageKeys.sheetFavorite,
      onPressed: () =>
          ShoppingListEntryFlow.toggleFavorite(context, ref, widget.item),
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
    final item = widget.item;
    return Padding(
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
            name: item.name,
            brand: item.brand,
            note: shoppingEntryNoteText(
              context,
              item,
              now: ref.watch(clockProvider)(),
            ),
            placement: widget.placement,
            quantity: _quantity,
            onDecrease: _quantity > 1
                ? () => setState(() => _quantity--)
                : null,
            onIncrease: () => setState(() => _quantity++),
          ),
          const SizedBox(height: AppSpacing.md),
          if (widget.isStored) ...[
            _favoriteButton(context),
            const SizedBox(height: AppSpacing.xs),
          ],
          FilledButton(
            onPressed: _add,
            child: Text(
              AppLocalizations.of(context)!.shoppingSheetAddToListAction,
            ),
          ),
        ],
      ),
    );
  }
}
