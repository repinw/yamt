import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The words wrap at a large text size: the planned kcal go to a line
        // of their own, and the target goes under a wide number.
        Wrap(
          key: DiaryMealPageKeys.kcalLine,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          runSpacing: AppSpacing.xs,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  numberFormat.format(eaten),
                  key: DiaryMealPageKeys.kcalNumber,
                  style: context.graphitStrongNumberStyle.copyWith(
                    fontSize: AppMealView.pageKcalSize,
                    color: isOver ? label.over : colors.onSurface,
                  ),
                ),
                // Under a very large text the words shrink before they are cut.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hasTarget
                        ? l10n.diaryMealPageKcalTarget(
                            numberFormat.format(target),
                          )
                        : l10n.caloriesUnitKcal,
                    key: DiaryMealPageKeys.kcalTarget,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (openPlanned > 0)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.diaryMealPageKcalPlanned(
                    numberFormat.format(openPlanned),
                  ),
                  key: DiaryMealPageKeys.kcalPlanned,
                  style: context
                      .graphitNameOn(theme.textTheme.bodyMedium)
                      ?.copyWith(color: label.plan),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        DiaryMealKcalBar(
          keys: const DiaryMealKcalBarKeys.page(),
          eaten: eaten,
          planned: barPlanned,
          target: hasTarget ? target : null,
          format: numberFormat.format,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
