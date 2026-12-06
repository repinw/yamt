import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Prompt shown when the selected diary day has no weight entry.
class DiaryWeightMissingPromptCard extends StatelessWidget {
  /// Creates a missing weight prompt.
  const new({required this.onTrack, required this.onDismiss, super.key});

  /// Opens the weight entry dialog.
  final VoidCallback onTrack;

  /// Dismisses the prompt for the selected day.
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final accentColors = MetricAccentColors.of(context);
    final titleColor = accentColors.activityFor(colors.brightness);
    final textColor = accentColors.activityTextFor(colors.brightness);
    final backgroundColor = Color.alphaBlend(
      titleColor.withValues(alpha: AppOpacities.weakTint),
      colors.surfaceContainerLow,
    );
    final borderColor = titleColor.withValues(alpha: AppOpacities.strongTint);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Stack(
          children: [
            Positioned(
              top: -16,
              right: -16,
              child: Icon(
                Icons.trending_down_rounded,
                size: 82,
                color: titleColor.withValues(alpha: AppOpacities.weakTint),
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              right: AppSpacing.md,
              child: Icon(Icons.add_rounded, color: titleColor, size: 18),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: titleColor,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.diaryWeightTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.graphitHeadingStyle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.diaryWeightMissingPrompt,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: textColor, height: 1.25),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: onDismiss,
                        style: TextButton.styleFrom(
                          foregroundColor: textColor,
                          backgroundColor: titleColor.withValues(
                            alpha: AppOpacities.strongTint,
                          ),
                          minimumSize: const Size(44, 30),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          textStyle: Theme.of(context).textTheme.labelSmall,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        child: Text(l10n.diaryOkAction),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: TextButton(
                          onPressed: onTrack,
                          style: TextButton.styleFrom(
                            foregroundColor: titleColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            textStyle: Theme.of(context).textTheme.labelSmall,
                          ),
                          child: Text(l10n.diaryWeightTrackNowAction),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
