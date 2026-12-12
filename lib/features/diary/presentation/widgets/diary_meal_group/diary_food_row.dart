import 'dart:math';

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
    this.amount,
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

  /// Small text under the kcal, such as the amount.
  final String? amount;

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
              // Both columns start at the same top, so the kcal stand in line
              // with the first name line whatever else the row holds.
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Name(
                            name: name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onSurface,
                            ),
                            expanded: expanded,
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
                        if (amount case final amount?)
                          Text(
                            amount,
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
            ],
          ),
        ),
      ),
    );
  }
}

/// The name in at most two lines, with the open arrow right after its last
/// line, after the ellipsis when the name is cut.
///
/// An arrow set into the text would vanish with the cut part, so the arrow
/// stands where the last line ends, and the text leaves room for it.
class _Name extends StatelessWidget {
  const new({required this.name, required this.style, required this.expanded});

  final String name;
  final TextStyle? style;

  /// Expansion state; `null` shows no arrow.
  final bool? expanded;

  static const _maxLines = 2;

  /// Lays out [name] in [maxWidth] and returns the box of its last line,
  /// with the ellipsis if the name is cut.
  static Rect _lastLine(TextPainter painter, String name, double maxWidth) {
    painter.layout(maxWidth: maxWidth);
    final metrics = painter.computeLineMetrics().last;
    final top = metrics.baseline - metrics.ascent;
    final boxes = painter
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: name.length),
        )
        .where((box) => box.top >= top - 0.5);
    final right = boxes.fold<double>(0, (right, box) => max(right, box.right));
    return Rect.fromLTRB(0, top, right, top + metrics.height);
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(
      name,
      maxLines: _maxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final expanded = this.expanded;
    if (expanded == null) return text;

    final colors = Theme.of(context).colorScheme;
    const arrowSpace = AppSpacing.xxs + AppSizes.rowOpenArrow;
    final base = DefaultTextStyle.of(context).style.merge(style);
    final span = TextSpan(
      text: name,
      style: MediaQuery.boldTextOf(context)
          ? base.copyWith(fontWeight: FontWeight.bold)
          : base,
    );
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: span,
          textDirection: direction,
          textScaler: scaler,
          maxLines: _maxLines,
          ellipsis: '\u2026',
        );
        var line = _lastLine(painter, name, constraints.maxWidth);
        var reserve = 0.0;
        if (painter.didExceedMaxLines ||
            line.right + arrowSpace > constraints.maxWidth) {
          reserve = arrowSpace;
          final width = max<double>(0, constraints.maxWidth - reserve);
          line = _lastLine(painter, name, width);
        }
        painter.dispose();
        final arrowLeft = line.right + AppSpacing.xxs;
        final arrowTop = line.top + (line.height - AppSizes.rowOpenArrow) / 2;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.only(right: reserve),
              child: text,
            ),
            Positioned(
              left: arrowLeft,
              top: arrowTop,
              child: AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: AppDurations.compactMetricExpansion,
                child: Icon(
                  Icons.expand_more_rounded,
                  size: AppSizes.rowOpenArrow,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      },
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
