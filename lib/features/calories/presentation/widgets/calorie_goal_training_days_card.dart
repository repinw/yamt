import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/calories/presentation/widgets/calorie_goal_result_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Card to configure training days and calorie cycling offset.
class CalorieGoalTrainingDaysCard extends StatelessWidget {
  /// Creates the training days configuration card.
  const new({
    required this.baseGoalKcal,
    required this.trainingWeekdays,
    required this.trainingDayKcalOffset,
    required this.onTrainingWeekdaysChanged,
    required this.onOffsetChanged,
    super.key,
  });

  /// Base daily calorie target.
  final double baseGoalKcal;

  /// Selected weekdays (1 = Monday, 7 = Sunday).
  final List<int> trainingWeekdays;

  /// Calorie offset for training days.
  final double trainingDayKcalOffset;

  /// Callback when weekdays change.
  final ValueChanged<List<int>> onTrainingWeekdaysChanged;

  /// Callback when offset changes.
  final ValueChanged<double> onOffsetChanged;

  static const _dayChipSize = 40.0;
  static const _offsetOptions = [0.0, 150.0, 200.0, 250.0, 300.0];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();

    final trainingCount = trainingWeekdays.length;
    final restCount = 7 - trainingCount;
    final hasCycling =
        trainingDayKcalOffset > 0 && trainingCount > 0 && restCount > 0;
    final restOffset = hasCycling
        ? (trainingCount * trainingDayKcalOffset) / restCount
        : 0.0;
    final trainingGoal = (baseGoalKcal + trainingDayKcalOffset).round();
    final restGoal = (baseGoalKcal - restOffset).round().clamp(1200, 10000);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fitness_center_rounded,
                size: AppSizes.iconSmall,
                color: colors.secondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.caloriesTrainingDaysTitle,
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            l10n.caloriesTrainingDaysHint,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.caloriesTrainingDaysPickLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final weekday = index + 1;
              final isSelected = trainingWeekdays.contains(weekday);
              return AppInkWell(
                onTap: () {
                  final next = List<int>.from(trainingWeekdays);
                  if (isSelected) {
                    next.remove(weekday);
                  } else {
                    next
                      ..add(weekday)
                      ..sort();
                  }
                  onTrainingWeekdaysChanged(next);
                },
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  width: _dayChipSize,
                  height: _dayChipSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primary
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    // 2024-01-01 is a Monday.
                    calendarWeekdayLabel(DateTime(2024, 1, weekday), locale),
                    style: textTheme.labelMedium?.copyWith(
                      color: isSelected ? colors.onPrimary : colors.onSurface,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.caloriesTrainingDaysKcalLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: _offsetOptions.map((offset) {
              return ChoiceChip(
                label: Text(
                  offset == 0
                      ? l10n.caloriesTrainingDaysNoOffset
                      : l10n.commonKcalValue(offset.toInt()),
                ),
                selected: trainingDayKcalOffset == offset,
                onSelected: (_) => onOffsetChanged(offset),
              );
            }).toList(),
          ),
          if (hasCycling) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(
                  alpha: AppOpacities.strongTint,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                children: [
                  CalorieGoalResultRow(
                    label: l10n.caloriesTrainingDaysTrainingResult(
                      trainingCount,
                    ),
                    value: l10n.commonKcalValue(trainingGoal),
                  ),
                  const SizedBox(height: AppSpacing.tight),
                  CalorieGoalResultRow(
                    label: l10n.caloriesTrainingDaysRestResult(restCount),
                    value: l10n.commonKcalValue(restGoal),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
