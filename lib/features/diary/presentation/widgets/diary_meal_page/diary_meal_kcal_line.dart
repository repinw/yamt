import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The kcal of the meal at the top of its page: the eaten kcal as a big
/// number with the target after it, the open plans on the right, and under
/// them the thin bar with the parts of the bar in the diary.
class DiaryMealKcalLine extends StatelessWidget {
  /// Creates the line. [barPlanned] is the planned kcal the bar shows,
  /// [openPlanned] the kcal of the open plans that the right side names.
  const new({
    required this.eaten,
    required this.barPlanned,
    required this.openPlanned,
    required this.target,
    this.overIsMiss = true,
    super.key,
  });

  /// Eaten kcal.
  final int eaten;

  /// Planned kcal that the bar shows after the eaten part; 0 for none.
  final int barPlanned;

  /// Kcal of the open plans; 0 for none.
  final int openPlanned;

  /// The meal's target, or null without one.
  final int? target;

  /// Whether going over the target is a miss, which shows in orange.
  final bool overIsMiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = FoodLabelColors.of(context);
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final target = this.target;
    final hasTarget = target != null && target > 0;
    final isOver = hasTarget && eaten > target;
    final numberText = numberFormat.format(eaten);
    final numberStyle = context.graphitStrongNumberStyle.copyWith(
      fontSize: AppMealView.pageKcalSize,
      color: isOver && overIsMiss ? label.over : colors.onSurface,
    );
    final targetText = hasTarget
        ? l10n.diaryMealPageKcalTarget(numberFormat.format(target))
        : l10n.caloriesUnitKcal;
    final targetStyle = theme.textTheme.bodyLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final number = Text(
      numberText,
      key: DiaryMealPageKeys.kcalNumber,
      style: numberStyle,
    );
    final targetPart = Text(
      targetText,
      key: DiaryMealPageKeys.kcalTarget,
      style: targetStyle,
    );
    final planText = l10n.diaryMealPageKcalPlanned(
      numberFormat.format(openPlanned),
    );
    final planStyle = context
        .graphitNameOn(theme.textTheme.bodyMedium)
        ?.copyWith(color: label.plan);
    final plan = openPlanned > 0
        ? Text(planText, key: DiaryMealPageKeys.kcalPlanned, style: planStyle)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The number and the target stand on one baseline, the open plans at
        // the right edge of it. Where they do not fit, the open plans move to
        // a line of their own; where even the target has no room beside the
        // number, it takes a line of its own as well, and only such a line
        // shrinks.
        LayoutBuilder(
          builder: (context, box) {
            final numberWidth = measureTextWidth(
              context,
              numberText,
              numberStyle,
            );
            final targetWidth = measureTextWidth(
              context,
              targetText,
              targetStyle,
            );
            final planWidth = plan == null
                ? 0.0
                : measureTextWidth(context, planText, planStyle);
            // The width of the row as it is built: its gaps and a margin
            // against the rounding of the measured widths.
            final leftWidth = numberWidth + AppSpacing.xs + targetWidth;
            final stacked = leftWidth + AppSpacing.xxs > box.maxWidth;
            final planBeside =
                plan != null &&
                leftWidth + AppSpacing.xs + planWidth + AppSpacing.xxs <=
                    box.maxWidth;
            final left = Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: AppSpacing.xs,
              children: [number, targetPart],
            );
            return Column(
              key: DiaryMealPageKeys.kcalLine,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (stacked) ...[
                  _Shrunk(alignment: Alignment.centerLeft, child: number),
                  _Shrunk(alignment: Alignment.centerLeft, child: targetPart),
                ] else if (planBeside)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [left, plan],
                  )
                else
                  Align(alignment: Alignment.centerLeft, child: left),
                if (plan != null && !planBeside)
                  _Shrunk(alignment: Alignment.centerRight, child: plan),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        DiaryMealKcalBar(
          keys: const DiaryMealKcalBarKeys.page(),
          eaten: eaten,
          planned: barPlanned,
          target: hasTarget ? target : null,
          format: numberFormat.format,
          overIsMiss: overIsMiss,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

/// A line on its own: it shrinks to the width of the page rather than wrap
/// or run out of it.
class _Shrunk extends StatelessWidget {
  const new({required this.alignment, required this.child});

  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
  );
}
