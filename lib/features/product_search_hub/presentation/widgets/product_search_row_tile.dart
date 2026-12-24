import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_values.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The one row of a food in the search: own pack, brand hit, or "Zuletzt".
class ProductSearchRowTile extends StatelessWidget {
  /// Creates the row of [row].
  new({
    required this.row,
    required this.isDiary,
    required this.onTap,
    this.onPlus,
    this.isCollected = false,
    this.listed = const [],
  }) : super(key: ValueKey<String>('search_row_${row.id}'));

  /// Key of the plus of the row [rowId].
  static Key plusKey(String rowId) => Key('search_plus_$rowId');

  /// Key of the pencil of the row [rowId].
  static Key fillInKey(String rowId) => Key('search_fill_in_$rowId');

  /// The food.
  final ProductSearchRow row;

  /// Whether the search eats, where no package size shows (K50).
  final bool isDiary;

  /// Opens the food; the tap area beside the plus, and the pencil.
  final VoidCallback onTap;

  /// Collects the food. Without it the row has no plus. A food that lacks a
  /// value has the pencil instead (K19).
  final VoidCallback? onPlus;

  /// Whether the food is collected, so the plus shows a check mark.
  final bool isCollected;

  /// The values of all rows on the page, which widen the columns (K57).
  final List<ProductSearchMacroGrams> listed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = row.name ?? l10n.productSearchNoBrand;
    final onPlus = this.onPlus;
    final Widget? button = !row.hasPlusValues
        ? _RowButton(
            key: fillInKey(row.id),
            icon: Icons.edit_rounded,
            label: l10n.productSearchLabelFillIn(name),
            onPressed: onTap,
          )
        : onPlus == null
        ? null
        : _RowButton(
            key: plusKey(row.id),
            icon: isCollected ? Icons.check_rounded : Icons.add_rounded,
            label: isCollected
                ? l10n.productSearchLabelInCollection(name)
                : l10n.productSearchLabelAdd(name),
            isCollected: isCollected,
            onPressed: onPlus,
          );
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
                      Expanded(
                        child: ProductSearchRowValues(
                          row: row,
                          isDiary: isDiary,
                          listed: listed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (button != null) ...[const SizedBox(width: AppSpacing.xs), button],
      ],
    );
  }
}

/// The picture of the food of [row]: an own pack or recent food shows that of
/// its item, a plain food its drawn icon, a brand hit its photo, else the icon
/// that the household knows for its product name, else that of the plain food
/// of this name.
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
    plainIcon: switch (row.source) {
      ProductSearchHitSource(:final plainIcon) => plainIcon,
      _ => null,
    },
  );
}

/// The round button at the right end of a row: plus, check mark or pencil.
class _RowButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isCollected = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool isCollected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: isCollected ? colors.accent : colors.track,
        foregroundColor: isCollected ? colors.onAccent : colors.ink,
        fixedSize: const Size.square(AppProductSearch.plusSize),
        shape: const CircleBorder(),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(icon, semanticLabel: label),
    );
  }
}
