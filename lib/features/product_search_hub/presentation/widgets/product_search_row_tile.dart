import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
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
    this.isPicked = false,
    this.frameOutset = 0,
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

  /// Whether the food is picked to replace with (K72): the row has a frame in
  /// the accent colour and is read as selected.
  final bool isPicked;

  /// How far the frame reaches past each side of the row.
  final double frameOutset;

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
    final tile = Row(
      children: [
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: AppInkWell(
              onTap: onTap,
              child: Semantics(
                selected: isPicked ? true : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppProductSearch.rowMinHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        ProductSearchFoodPicture(row: row),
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
        ),
        if (button != null) ...[const SizedBox(width: AppSpacing.xs), button],
      ],
    );
    // The frame lies over the row, so picking moves nothing.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        tile,
        if (isPicked)
          Positioned.fill(
            left: -frameOutset,
            right: -frameOutset,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: FoodLabelColors.of(context).accent,
                    width: AppSizes.selectedBorder,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
            ),
          ),
      ],
    );
  }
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
        fixedSize: const Size.square(AppSizes.minTapTarget),
        // Centres the icon in the circle, which stands at the end.
        padding: const EdgeInsetsDirectional.only(
          start: AppSizes.minTapTarget - AppProductSearch.plusSize,
        ),
        shape: const _EndCircle(),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(icon, semanticLabel: label),
    );
  }
}

/// The circle of a [_RowButton], drawn at the end of its tap area, so that it
/// ends where the lines of the rows end (K79).
class _EndCircle extends CircleBorder {
  const new({super.side});

  Rect _circle(Rect rect, TextDirection? textDirection) {
    const size = AppProductSearch.plusSize;
    return Rect.fromLTWH(
      textDirection == TextDirection.rtl ? rect.left : rect.right - size,
      rect.center.dy - size / 2,
      size,
      size,
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addOval(_circle(rect, textDirection));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  // The inherited shortcuts would fill and morph a centred circle.
  @override
  bool get preferPaintInterior => false;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is _EndCircle ? this : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is _EndCircle ? b : super.lerpTo(b, t);

  @override
  _EndCircle copyWith({BorderSide? side, double? eccentricity}) =>
      _EndCircle(side: side ?? this.side);
}
