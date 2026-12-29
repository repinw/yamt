import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/progress/domain/progress_average.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What was eaten per full day of the week, with each nutrient and its goal.
class ProgressWeekAverage extends StatelessWidget {
  /// Creates the averages.
  const new({required this.average, super.key});

  /// Averages of the full days.
  final ProgressAverage average;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = FoodLabelColors.of(context).muted;
    final accents = MetricAccentColors.of(context);
    final hasGoal = average.goalKcal > 0;
    final of = hasGoal
        ? l10n.progressWeekOfKcal(numbers.whole(average.goalKcal))
        : l10n.caloriesUnitKcal;
    final macros = [
      (
        l10n.caloriesFatLabel,
        accents.fat,
        average.fatGrams,
        average.fatGoalGrams,
      ),
      (
        l10n.caloriesCarbsLabel,
        accents.carbs,
        average.carbsGrams,
        average.carbsGoalGrams,
      ),
      (
        l10n.caloriesProteinLabel,
        accents.protein,
        average.proteinGrams,
        average.proteinGoalGrams,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            Text(
              l10n.progressWeekAverage(average.dayCount),
              style: textTheme.titleMedium,
            ),
            Text.rich(
              TextSpan(
                text: numbers.whole(average.eatenKcal),
                style: context.graphitRegularNumberOn(textTheme.bodyMedium),
                children: [
                  TextSpan(
                    text: ' $of',
                    style: textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (name, color, grams, goal) in macros)
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.progressGrams(numbers.whole(grams)),
                      style: context
                          .graphitNumberOn(textTheme.titleLarge)
                          ?.copyWith(color: color),
                    ),
                    Text(
                      name,
                      style: textTheme.bodySmall?.copyWith(color: color),
                    ),
                    if (hasGoal)
                      ProgressTileText(
                        l10n.progressWeekGoalGrams(numbers.whole(goal)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
