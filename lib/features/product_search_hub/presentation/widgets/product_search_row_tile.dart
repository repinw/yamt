import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_values.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The one row of a food in the search: own pack, brand hit, or "Zuletzt".
class ProductSearchRowTile extends StatelessWidget {
  /// Creates the row of [row].
  new({
    required this.row,
    required this.onTap,
    this.onPlus,
    this.isCollected = false,
  }) : super(key: ValueKey<String>('search_row_${row.id}'));

  /// Key of the plus of the row [rowId].
  static Key plusKey(String rowId) => Key('search_plus_$rowId');

  /// The food.
  final ProductSearchRow row;

  /// Opens the food; the tap area beside the plus.
  final VoidCallback onTap;

  /// Collects the food. Without it the row has no plus.
  final VoidCallback? onPlus;

  /// Whether the food is collected, so the plus shows a check mark.
  final bool isCollected;

  @override
  Widget build(BuildContext context) {
    final onPlus = this.onPlus;
    return Row(
      children: [
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: AppInkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppProductSearch.rowMinHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      _RowPicture(row: row),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: ProductSearchRowValues(row: row)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onPlus != null) ...[
          const SizedBox(width: AppSpacing.xs),
          _PlusButton(row: row, isCollected: isCollected, onPressed: onPlus),
        ],
      ],
    );
  }
}

/// The picture of the food of [row]: an own pack or recent food shows that of
/// its item, a plain food its drawn icon, a brand hit its photo, else the icon
/// that the household knows for its product name.
class _RowPicture extends StatelessWidget {
  const new({required this.row});

  final ProductSearchRow row;

  @override
  Widget build(BuildContext context) => ProductSearchRowPicture(
    // The letter is that of the title the row shows.
    name: row.name ?? AppLocalizations.of(context)!.productSearchNoBrand,
    // A brand row may be titled with the brand; the icon goes by the product.
    iconName: switch (row.source) {
      ProductSearchHitSource(:final hit) => hit.name,
      _ => null,
    },
    imageUrl: row.imageUrl,
    item: switch (row.source) {
      ProductSearchOwnPackSource(:final packs) => packs.first,
      ProductSearchRecentSource(:final item) => item,
      ProductSearchHitSource() || ProductSearchGenericSource() => null,
    },
    icon: switch (row.source) {
      ProductSearchGenericSource(:final food) => ItemIcon.given(food.icon),
      _ => null,
    },
  );
}

class _PlusButton extends StatelessWidget {
  const new({
    required this.row,
    required this.isCollected,
    required this.onPressed,
  });

  final ProductSearchRow row;
  final bool isCollected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final name = row.name ?? l10n.productSearchNoBrand;
    return IconButton(
      key: ProductSearchRowTile.plusKey(row.id),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: isCollected ? colors.accent : colors.track,
        foregroundColor: isCollected ? colors.onAccent : colors.ink,
        fixedSize: const Size.square(AppProductSearch.plusSize),
        shape: const CircleBorder(),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(
        isCollected ? Icons.check_rounded : Icons.add_rounded,
        semanticLabel: isCollected
            ? l10n.productSearchLabelInCollection(name)
            : l10n.productSearchLabelAdd(name),
      ),
    );
  }
}
