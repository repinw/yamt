import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One food of a meal on the item hub: name, amount and calories.
/// Tapping it opens [amountField] under the row.
class EatCombineFoodRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.name,
    required this.amount,
    required this.isOpen,
    required this.onTap,
    this.kcal,
    this.amountField,
    this.onRemove,
    this.removeKey,
    super.key,
  });

  /// Food name.
  final String name;

  /// Eaten amount, such as "80 g".
  final String amount;

  /// Calories of the amount.
  final String? kcal;

  /// Whether [amountField] shows.
  final bool isOpen;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Field to type the amount, or null when the amount stays as it is.
  final Widget? amountField;

  /// Removes the food from the meal, or null for the hub's own item.
  final VoidCallback? onRemove;

  /// Key of the remove button.
  final Key? removeKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodyMedium?.copyWith(color: colors.ink);
    final kcalText = kcal;
    final remove = onRemove;
    final amountField = this.amountField;
    final amountText = Text(
      amount,
      style: context
          .graphitNumberOn(textTheme.titleMedium)
          ?.copyWith(
            color: colors.ink,
            decoration: amountField == null ? null : TextDecoration.underline,
            decorationStyle: TextDecorationStyle.dashed,
            decorationColor: colors.muted,
          ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.ink)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppInkWell(
            onTap: amountField == null ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTapTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.ink,
                        ),
                      ),
                    ),
                    amountText,
                    if (kcalText != null) Text(kcalText, style: style),
                    if (remove != null)
                      IconButton(
                        key: removeKey,
                        tooltip: l10n.eatPageCombineRemove,
                        onPressed: remove,
                        icon: Icon(Icons.close_rounded, color: colors.muted),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (isOpen && amountField != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: amountField,
            ),
        ],
      ),
    );
  }
}
