import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tappable row under a receipt line that offers its suggested product.
///
/// Shows image with the kcal in a bar, "Name · Brand" and the macros, so the
/// cook sees which product is meant. Tapping accepts the suggestion like a
/// pick.
class ReceiptItemSuggestionTile extends StatelessWidget {
  /// Creates a [ReceiptItemSuggestionTile].
  const new({
    required this.suggestion,
    required this.onAccept,
    this.pictureWidth,
    super.key,
  });

  /// The suggested product.
  final ProductCandidate suggestion;

  /// The one width of the product pictures of the receipt.
  final double? pictureWidth;

  /// Callback when the cook accepts the suggestion.
  final VoidCallback? onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final identity = [
      if (suggestion.brand case final brand? when brand.isNotEmpty) brand,
      if (suggestion.packageSize?.trim() case final size? when size.isNotEmpty)
        size,
    ].join(' · ');
    final protein = suggestion.protein;
    final carbs = suggestion.carbs;
    final fat = suggestion.fat;
    final nameStyle = theme.textTheme.bodyMedium;
    final acceptStyle = theme.textTheme.labelLarge?.copyWith(
      color: colors.primary,
    );
    final name = Text(
      suggestion.name,
      style: nameStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final accept = Text(
      l10n.receiptReviewAcceptSuggestionAction,
      style: acceptStyle,
    );
    // Larger text would leave the name too little room beside the action.
    final isEnlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
    double lineWidth() =>
        measureTextWidth(context, suggestion.name, nameStyle) +
        AppSpacing.xs +
        measureTextWidth(
          context,
          l10n.receiptReviewAcceptSuggestionAction,
          acceptStyle,
        );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Tooltip(
        message: l10n.receiptReviewConfirmSuggestionTooltip,
        child: AppInkWell(
          onTap: onAccept,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Row(
              spacing: AppSpacing.xs,
              children: [
                ProductCandidateThumbnail(
                  product: suggestion,
                  width: pictureWidth,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) =>
                            isEnlarged && lineWidth() > constraints.maxWidth
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [name, accept],
                              )
                            : Row(
                                spacing: AppSpacing.xs,
                                children: [
                                  Expanded(child: name),
                                  accept,
                                ],
                              ),
                      ),
                      if (identity.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          child: Text(
                            identity,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (protein != null && carbs != null && fat != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          // Shrinks before a value is cut off.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: MacroGrams.line(
                              protein: protein,
                              carbs: carbs,
                              fat: fat,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
