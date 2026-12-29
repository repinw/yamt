import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/progress/domain/progress_day.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_bar_row.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_bar.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One row per day of the week: what was eaten against the goal of that day.
class ProgressWeekDays extends StatelessWidget {
  /// Creates the rows of the week in [intake].
  const new({required this.intake, super.key});

  /// Intake of the week.
  final ProgressIntake intake;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = intake.weekDays;
    final mostEaten = days
        .map((day) => day.eatenKcal)
        .fold<double>(1, math.max);
    final hasGoal = days.any((day) => day.goalKcal > 0);
    final today = days.lastWhere((day) => !day.isFuture).day;
    final rows = [
      for (final day in days)
        _row(context, day, isToday: day.day == today, mostEaten: mostEaten),
    ];
    return ProgressBarRows(
      rows: rows,
      columnRows: rows,
      barTitle: hasGoal
          // Centered in the part of the bar that has the line in its middle.
          ? FractionallySizedBox(
              alignment: Alignment.centerRight,
              widthFactor: 2 * (1 - AppProgress.goalLineShare),
              child: Center(child: ProgressTileText(l10n.progressWeekGoal)),
            )
          : null,
    );
  }

  ProgressBarEntry _row(
    BuildContext context,
    ProgressDay day, {
    required bool isToday,
    required double mostEaten,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final colors = FoodLabelColors.of(context);
    final style = Theme.of(context).textTheme.bodyMedium;
    final muted = style?.copyWith(color: colors.muted);
    final goal = day.goalKcal;
    final hasGoal = goal > 0 && !day.isPauseDay;
    final eaten = day.counts || (isToday && !day.isPauseDay)
        ? numbers.whole(day.eatenKcal)
        : '–';
    return (
      name: TextSpan(
        text: isToday ? l10n.progressDetailToday : numbers.weekday(day.day),
        style: (isToday ? context.graphitNameOn(style) : style)?.copyWith(
          color: day.isFuture ? colors.muted : colors.ink,
        ),
      ),
      bar: ProgressDetailBar(
        share: !day.counts
            ? 0
            : (hasGoal ? day.eatenKcal / goal : day.eatenKcal / mostEaten) *
                  AppProgress.goalLineShare,
        color: colors.accent,
        goalShare: hasGoal ? AppProgress.goalLineShare : null,
        overColor: intake.isGaining ? null : colors.over,
        hasGoalLine: hasGoal,
      ),
      value: day.isPauseDay
          ? TextSpan(text: l10n.progressWeekPause, style: muted)
          : TextSpan(
              text: eaten,
              style: eaten == '–'
                  ? muted
                  : context
                        .graphitRegularNumberOn(style)
                        ?.copyWith(
                          color: intake.isDayOver(day)
                              ? colors.over
                              : intake.isDayShort(day)
                              ? colors.low
                              : colors.ink,
                        ),
              children: [
                if (goal > 0)
                  TextSpan(
                    text: ' ${l10n.progressWeekOf(numbers.whole(goal))}',
                    style: muted,
                  ),
              ],
            ),
    );
  }
}
