import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';

/// Layout of one diary food row: image, name over macros, and kcal over
/// amount lines. Used by logged entries and by the foods of a combined one.
class DiaryFoodRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.thumb,
    required this.name,
    required this.kcalText,
    required this.onTap,
    this.macros,
    this.tag,
    this.trailingLines = const [],
    this.expanded,
    super.key,
  });

  /// Image at the start.
  final Widget thumb;

  /// Food name.
  final String name;

  /// Calories text, such as "190 kcal".
  final String kcalText;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Macros under the name.
  final Widget? macros;

  /// Shown under the macros, or under the name when there are none, for
  /// example the Meal Prep tag of a plan.
  final Widget? tag;

  /// Small lines under the kcal, such as the amount.
  final List<String> trailingLines;

  /// Expansion state of a row that opens to more rows; `null` shows no
  /// arrow.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final expanded = this.expanded;

    return AppInkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: Row(
            children: [
              thumb,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    ?macros,
                    if (tag case final tag?) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      tag,
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    kcalText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (final line in trailingLines)
                    Text(
                      line,
                      maxLines: 1,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              if (expanded != null) ...[
                const SizedBox(width: AppSpacing.xxs),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: AppDurations.compactMetricExpansion,
                  child: Icon(
                    Icons.expand_more_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
