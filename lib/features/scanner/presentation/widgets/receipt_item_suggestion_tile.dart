import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tappable row under a receipt line that offers its suggested product.
///
/// Shows image, "Name · Brand" and the nutrition per 100 g, so the cook sees
/// which product is meant. Tapping accepts the suggestion like a pick.
class ReceiptItemSuggestionTile extends StatelessWidget {
  /// Creates a [ReceiptItemSuggestionTile].
  const new({required this.suggestion, required this.onAccept, super.key});

  /// The suggested product.
  final ProductCandidate suggestion;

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
    final kcal = suggestion.kcal;
    final protein = suggestion.protein;
    final carbs = suggestion.carbs;
    final fat = suggestion.fat;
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
                  name: suggestion.name,
                  imageUrl: suggestion.imageUrl,
                  iconName: suggestion.iconName,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: AppSpacing.xs,
                        children: [
                          Expanded(
                            child: Text(
                              suggestion.name,
                              style: theme.textTheme.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            l10n.receiptReviewAcceptSuggestionAction,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ],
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
                      if (kcal != null ||
                          (protein != null && carbs != null && fat != null))
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          child: Wrap(
                            spacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (kcal != null)
                                Text(
                                  '${kcal.round()} ${l10n.caloriesUnitKcal}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              if (protein != null &&
                                  carbs != null &&
                                  fat != null)
                                MacroGrams.line(
                                  protein: protein,
                                  carbs: carbs,
                                  fat: fat,
                                ),
                            ],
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
