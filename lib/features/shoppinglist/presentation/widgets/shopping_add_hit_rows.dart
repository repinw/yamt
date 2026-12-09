import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_offer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_shelf_labels.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The rows the open add line offers: the known products that match, then
/// the typed text as a new entry; with nothing typed, the favorites and the
/// suggestions. A tap on a row puts [quantity] of it on the list.
class ShoppingAddHitRows extends StatelessWidget {
  /// Creates the rows.
  const new({
    required this.offer,
    required this.typedText,
    required this.quantity,
    required this.onAdd,
    super.key,
  });

  /// What the line offers.
  final ShoppingAddOffer offer;

  /// The typed text without its quantity; empty when nothing is typed.
  final String typedText;

  /// How many a tap adds.
  final int quantity;

  /// Puts the product on the list, for the planned meal and from the Vorrat
  /// item a suggestion names.
  final ValueChanged<ShoppingAddPick> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typed = offer.typed;
    return ListView(
      shrinkWrap: true,
      children: [
        for (final (:hit, :placement) in offer.hits)
          _row(
            context,
            key: ShoppingListPageKeys.addSheetHit(hit.key),
            icon: placement.icon,
            title: hit.name,
            details: _details(l10n, hit, placement),
            onTap: () => onAdd((
              name: hit.name,
              brand: hit.brand,
              plannedFor: hit.plannedFor,
              stock: hit.stock,
            )),
          ),
        if (typedText.isNotEmpty)
          _row(
            context,
            key: ShoppingListPageKeys.addSheetNewEntry,
            icon: typed.icon,
            title: l10n.shoppingAddNewEntry(typedText),
            details: typed.isAssigned
                ? shoppingShelfLabel(l10n, typed.shelf)
                : l10n.shoppingAddNewEntryUnknown,
            onTap: () => onAdd((
              name: typedText,
              brand: null,
              plannedFor: null,
              stock: null,
            )),
          ),
      ],
    );
  }

  String _details(
    AppLocalizations l10n,
    ShoppingAddHit hit,
    ShoppingShelfPlacement placement,
  ) {
    final reason = switch (hit.source) {
      ShoppingAddHitSource.saved => l10n.shoppingListFavorite,
      ShoppingAddHitSource.outOfStock => l10n.shoppingAddHitOutOfStock,
      ShoppingAddHitSource.lowStock => l10n.shoppingListLowStock,
      ShoppingAddHitSource.purchased => l10n.shoppingListPurchaseCount(
        hit.purchaseCount,
      ),
      ShoppingAddHitSource.catalog => null,
    };
    final brand = hit.brand?.trim() ?? '';
    return [
      if (placement.isAssigned) shoppingShelfLabel(l10n, placement.shelf),
      if (brand.isNotEmpty) brand,
      ?reason,
    ].join(l10n.shoppingDetailSeparator);
  }

  Widget _row(
    BuildContext context, {
    required Key key,
    required ShoppingItemIcon icon,
    required String title,
    required String details,
    required VoidCallback onTap,
  }) => ListTile(
    key: key,
    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    leading: ShoppingItemDisc(icon: icon, size: AppShopping.itemDisc),
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: details.isEmpty ? null : Text(details),
    trailing: _plus(context),
    onTap: onTap,
  );

  Widget _plus(BuildContext context) => quantity > 1
      ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded),
            Text(AppLocalizations.of(context)!.shoppingAddQuantity(quantity)),
          ],
        )
      : const Icon(Icons.add_rounded);
}
