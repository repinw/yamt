import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_flights.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_line_cut.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_picture_spot.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_syllable_name.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// An entry "Im Laden": a large row that a tap ticks off.
class ShoppingShopRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.item,
    required this.details,
    required this.amount,
    required this.onTap,
    this.imageUrl,
    super.key,
  });

  /// The entry; ticked for a moment before it goes.
  final ShoppingListItem item;

  /// What stands under the name.
  final String details;

  /// How much to buy.
  final String amount;

  /// Address of the product image.
  final String? imageUrl;

  /// Ticks the entry off, or takes the tick back.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      selected: item.isDone,
      onTapHint: item.isDone
          ? l10n.shoppingListPutBackHint
          : l10n.shoppingListTickOffHint,
      child: AppInkWell(
        onTap: onTap,
        child: Padding(
          key: ShoppingListPageKeys.row(item.name),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              SizedBox.square(
                dimension: AppShopping.rowPicture,
                child: ShoppingPictureSpot(
                  moveKey: item.normalizedName,
                  zone: ShoppingPictureZone.shop,
                  child: ShoppingPicture(item: item, imageUrl: imageUrl),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, room) => _text(context, room.maxWidth),
                ),
              ),
              _ring(context),
            ],
          ),
        ),
      ),
    );
  }

  /// The name, what stands under it, and the amount: beside the name while
  /// every word of the name fits there, else on a line of its own under it.
  Widget _text(BuildContext context, double width) {
    final theme = Theme.of(context);
    final nameStyle = theme.textTheme.titleLarge?.copyWith(
      fontSize: AppShopping.rowNameSize,
      height: AppShopping.nameLineHeight,
    );
    final amountStyle = context.graphitRegularNumberOn(
      theme.textTheme.titleLarge?.copyWith(fontSize: AppShopping.rowAmountSize),
    );
    final beside = amount.isEmpty
        ? null
        : _nameWidth(context, width, nameStyle);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShoppingSyllableName(
          name: item.name,
          width: beside ?? width,
          textAlign: TextAlign.start,
          style: nameStyle,
        ),
        if (amount.isNotEmpty && beside == null)
          Text(amount, style: amountStyle),
        if (details.isNotEmpty)
          Text(
            details,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
    if (beside == null) return column;
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(child: column),
        Text(amount, style: amountStyle),
      ],
    );
  }

  /// The room of the name with the amount beside it; null when a word of the
  /// name would have to break there.
  double? _nameWidth(BuildContext context, double width, TextStyle? style) {
    final theme = Theme.of(context);
    final amountMeasure = shoppingMeasure(
      context,
      context.graphitRegularNumberOn(
        theme.textTheme.titleLarge?.copyWith(
          fontSize: AppShopping.rowAmountSize,
        ),
      ),
    );
    final left = width - amountMeasure.width(amount) - AppSpacing.md;
    amountMeasure.dispose();
    final nameMeasure = shoppingMeasure(context, style);
    final fits = item.name
        .split(' ')
        .every((word) => nameMeasure.width(word) <= left);
    nameMeasure.dispose();
    return fits ? left : null;
  }

  Widget _ring(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: ShoppingListPageKeys.rowCheck(item.name),
      width: AppShopping.rowRing,
      height: AppShopping.rowRing,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: item.isDone ? colors.primary : null,
        border: Border.all(
          width: AppShopping.strongLine,
          color: item.isDone ? colors.primary : colors.outline,
        ),
      ),
      child: item.isDone
          ? Icon(
              Icons.check_rounded,
              size: AppShopping.rowCheckIcon,
              color: colors.onPrimary,
            )
          : null,
    );
  }
}
