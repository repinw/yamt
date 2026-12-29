import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/currency_format.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_nutrition_summary.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_leading_avatar.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_missing_values_line.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_scan_button.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_suggestion_tile.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_suggestions_unavailable_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Card representing a single line item with traffic-light status.
class ReceiptReviewItemCard extends StatelessWidget {
  /// Creates a [ReceiptReviewItemCard].
  const new({
    required this.item,
    required this.currencyCode,
    required this.onTap,
    super.key,
    this.pictureWidth,
    this.onConfirmSuggestion,
    this.onToggleIgnore,
    this.onScan,
  });

  /// The receipt line item displayed.
  final ReceiptLineItem item;

  /// The currency code for formatting prices.
  final String currencyCode;

  /// Callback when the card is tapped to open item details.
  final VoidCallback onTap;

  /// The one width of the product pictures of the receipt; without one each
  /// picture has its own.
  final double? pictureWidth;

  /// Callback to confirm the suggested candidate.
  final VoidCallback? onConfirmSuggestion;

  /// Callback to toggle ignore status.
  final VoidCallback? onToggleIgnore;

  /// Scans the product of this line; without it the card has no button (B18).
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final formatter = buildCurrencyFormat(
      locale: locale,
      currencyCode: currencyCode,
    );

    final isIgnored = item.status == ReceiptItemStatus.ignored;
    final price = _buildPriceAndActions(context, colors, formatter, isIgnored);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: 4,
      ),
      color: _cardColor(colors),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _borderColor(colors),
          width: item.status == ReceiptItemStatus.suggested ? 1.5 : 1,
        ),
      ),
      child: AppInkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLeadingQuantity(context, colors),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildItemDetails(context, colors, isIgnored),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  if (onScan case final onScan?)
                    ReceiptItemScanButton(
                      itemId: item.id,
                      price: price,
                      onScan: onScan,
                    )
                  else
                    price,
                ],
              ),
              if (item.suggestion case final suggestion?)
                ReceiptItemSuggestionTile(
                  key: Key('receipt_suggestion_${item.id}'),
                  suggestion: suggestion,
                  pictureWidth: pictureWidth,
                  onAccept: onConfirmSuggestion,
                ),
              if (item.matchedProduct?.hasNutrition == true) ...[
                const SizedBox(height: AppSpacing.xs),
                ProductNutritionSummary(
                  product: item.matchedProduct!,
                  packageSize:
                      item.packageWeight ?? item.matchedProduct!.packageSize,
                ),
              ],
              ReceiptItemMissingValuesLine(item: item),
              if (item.suggestionsUnavailable &&
                  item.status == ReceiptItemStatus.unmatched)
                ReceiptSuggestionsUnavailableLine(itemId: item.id),
            ],
          ),
        ),
      ),
    );
  }

  Color _cardColor(ColorScheme colors) => switch (item.status) {
    ReceiptItemStatus.confirmed => colors.surface,
    ReceiptItemStatus.suggested => colors.tertiaryContainer.withValues(
      alpha: 0.15,
    ),
    ReceiptItemStatus.unmatched => colors.surfaceContainerLowest,
    ReceiptItemStatus.ignored => colors.surfaceContainerHighest.withValues(
      alpha: 0.3,
    ),
  };

  Widget _buildLeadingQuantity(BuildContext context, ColorScheme colors) {
    return SizedBox(
      width: item.matchedProduct == null ? 38 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Align(
            widthFactor: 1,
            child: ReceiptItemLeadingAvatar(
              status: item.status,
              product: item.matchedProduct,
              width: pictureWidth,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppLocalizations.of(context)!.receiptLineQuantity(item.quantity),
            key: Key('receipt_item_quantity_${item.id}'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: colors.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Color _borderColor(ColorScheme colors) => switch (item.status) {
    ReceiptItemStatus.confirmed => Colors.green.withValues(alpha: 0.3),
    ReceiptItemStatus.suggested => Colors.amber.shade700,
    ReceiptItemStatus.unmatched => colors.outlineVariant,
    ReceiptItemStatus.ignored => colors.outlineVariant.withValues(alpha: 0.3),
  };

  Widget _buildItemDetails(
    BuildContext context,
    ColorScheme colors,
    bool isIgnored,
  ) {
    final l10n = AppLocalizations.of(context);
    final title = item.displayName;
    final subtitle = title != item.rawName ? item.rawName : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            decoration: isIgnored ? TextDecoration.lineThrough : null,
            color: isIgnored ? colors.outline : colors.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              '${l10n?.receiptReviewReceiptPrefix ?? 'Bon'}: $subtitle',
              style: TextStyle(
                fontSize: 11,
                color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                fontStyle: FontStyle.italic,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        const SizedBox(height: 4),
        _buildItemBadges(context, colors),
      ],
    );
  }

  Widget _buildItemBadges(BuildContext context, ColorScheme colors) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      children: [
        if (item.isDeposit)
          _badge(
            l10n?.receiptReviewDepositBadge ?? 'Pfand',
            colors.surfaceContainerHighest,
            null,
          ),
        if (item.discount > 0)
          _badge(
            '-${item.discount.toStringAsFixed(2)} €',
            Colors.teal.withValues(alpha: 0.12),
            Colors.teal,
          ),
      ],
    );
  }

  Widget _badge(String label, Color bg, Color? text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: text),
    ),
  );

  Widget _buildPriceAndActions(
    BuildContext context,
    ColorScheme colors,
    NumberFormat formatter,
    bool isIgnored,
  ) {
    final effectivePrice = item.effectivePrice;
    final hasDiscount = item.discount > 0;
    final priceColor = hasDiscount
        ? Colors.teal
        : (isIgnored ? colors.outline : colors.onSurface);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasDiscount)
              Text(
                formatter.format(item.totalPrice),
                style: TextStyle(
                  fontSize: 11,
                  decoration: TextDecoration.lineThrough,
                  color: colors.outline,
                ),
              ),
            Text(
              formatter.format(effectivePrice),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                decoration: isIgnored ? TextDecoration.lineThrough : null,
                color: priceColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
