import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_entry_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_large_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_stepper.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The top of a sheet about one product: its picture, name, brand and note,
/// a cross that closes the sheet, and the quantity with minus and plus. Plus
/// and minus count at once; there is no button to save them.
class ShoppingSheetHeader extends StatelessWidget {
  /// Creates the header.
  const new({
    required this.item,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
    this.note = '',
    this.imageUrl,
    this.canChangeIcon = false,
    super.key,
  });

  /// Whether a tap on the picture opens "Icon ändern", as in the details of an
  /// entry.
  final bool canChangeIcon;

  /// The entry of the product.
  final ShoppingListItem item;

  /// What stands under the name: the note and the planned meal.
  final String note;

  /// Address of the product image that stands in place of the drawn icon, or
  /// null.
  final String? imageUrl;

  /// The quantity shown.
  final int quantity;

  /// Lowers the quantity; null at the least.
  final VoidCallback? onDecrease;

  /// Raises the quantity.
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // At large text the name has no room beside the picture.
    final large = shoppingTextIsLarge(context);
    final picture = ShoppingEntryPicture(
      item: item,
      size: AppShopping.sheetItemDisc,
      imageUrl: imageUrl,
      canChangeIcon: canChangeIcon,
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.name, style: theme.textTheme.titleLarge),
        if (item.brand case final brand? when brand.isNotEmpty)
          Text(brand, style: muted),
        if (note.isNotEmpty)
          Text(note, key: ShoppingListPageKeys.sheetNote, style: muted),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          // The cross stays at the top; picture and words share a middle.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                children: [
                  picture,
                  if (!large) ...[
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: words),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        if (large) ...[const SizedBox(height: AppSpacing.xs), words],
        const SizedBox(height: AppSpacing.md),
        Center(
          child: ShoppingStepper(
            decreaseLabel: l10n.shoppingListDecreaseQuantityAction,
            increaseLabel: l10n.shoppingListIncreaseQuantityAction,
            onDecrease: onDecrease,
            onIncrease: onIncrease,
            child: Text(
              '$quantity',
              key: ShoppingListPageKeys.sheetQuantity,
              style: context.graphitRegularNumberOn(
                theme.textTheme.titleMedium,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
