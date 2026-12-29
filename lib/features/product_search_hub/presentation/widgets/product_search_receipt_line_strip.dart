import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_receipt_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Says under the search field which line of the receipt the search is for.
class ProductSearchReceiptLineStrip extends StatelessWidget {
  /// Creates the strip.
  const new({required this.line, super.key});

  /// The line.
  final ProductSearchReceiptLine line;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      key: const Key('product_search_receipt_line'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.rule),
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.productSearchFromReceipt,
                  style: text.bodySmall?.copyWith(color: colors.muted),
                ),
                Text(line.name, style: text.titleSmall),
              ],
            ),
          ),
          Text(line.quantity, style: text.titleSmall),
          Text(line.price, style: text.titleSmall),
        ],
      ),
    );
  }
}
