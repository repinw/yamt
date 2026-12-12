import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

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
    this.count = 1,
    this.countLabel,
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

  /// How many entries or foods the row stands for; above one, the count
  /// shows as a badge on the image.
  final int count;

  /// What the count badge reads aloud; needed when [count] is above one.
  final String? countLabel;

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
              if (count > 1)
                _CountBadge(count: count, label: countLabel!, child: thumb)
              else
                thumb,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        if (expanded != null)
                          AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: AppDurations.compactMetricExpansion,
                            child: Icon(
                              Icons.expand_more_rounded,
                              size: AppSizes.rowOpenArrow,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows how many entries or foods a row stands for, on the food image.
class _CountBadge extends StatelessWidget {
  const new({required this.count, required this.label, required this.child});

  final int count;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned(
            right: -AppSpacing.xxs,
            bottom: -AppSpacing.xxs,
            child: ExcludeSemantics(
              child: DecoratedBox(
                key: DiaryMealsSectionKeys.entryCountBadge,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: colors.surface,
                    width: AppSizes.badgeBorderWidth,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    '$count',
                    style: context.graphitNumberOn(
                      theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
