import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_content.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The one row of a food in the search: own pack, brand hit, or "Zuletzt".
class ProductSearchRowTile extends StatelessWidget {
  /// Creates the row of [row].
  new({
    required this.row,
    required this.end,
    required this.listed,
    required this.onTap,
    this.onPlus,
    this.onFillIn,
    this.note,
    this.isCollected = false,
  }) : super(key: ValueKey<String>('search_row_${row.id}'));

  /// Key of the plus of the row [rowId].
  static Key plusKey(String rowId) => Key('search_plus_$rowId');

  /// Key of the pencil of the row [rowId].
  static Key fillInKey(String rowId) => Key('search_fill_in_$rowId');

  /// The food.
  final ProductSearchRow row;

  /// What stands at the right end of the second line (K50).
  final ProductSearchRowEnd? end;

  /// Opens the food; the tap area beside the plus, and the pencil.
  final VoidCallback onTap;

  /// What the pencil does in place of [onTap].
  final VoidCallback? onFillIn;

  /// The text at the right of the name in place of the stock of [row].
  final ProductSearchRowNote? note;

  /// Collects the food. Without it the row has no plus. A food that lacks a
  /// value has the pencil instead (K19).
  final VoidCallback? onPlus;

  /// Whether the food is collected, so the plus shows a check mark.
  final bool isCollected;

  /// The rows of the page, which share one width of the kcal bars (K85) and
  /// of the columns (K57).
  final List<ProductSearchRow> listed;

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
            onPressed: onFillIn ?? onTap,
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
                // Centres a row that is lower than that.
                child: Center(
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.tight,
                    ),
                    child: ProductSearchRowContent(
                      row: row,
                      end: end,
                      listed: listed,
                      note: note,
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
