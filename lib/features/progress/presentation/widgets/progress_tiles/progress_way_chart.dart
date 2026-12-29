import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_way_painter.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The trend weight from the start to today and the way on to the goal.
class ProgressWayChart extends StatelessWidget {
  /// Creates the chart of [trends], which hold at least one weigh-in.
  const new({required this.trends, required this.way, super.key});

  /// The days of the chosen goal.
  final ProgressTrends trends;

  /// The way on to the goal.
  final ProgressWay way;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final theme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final days = trends.days.where((day) => day.trendKg != null).toList();
    final first = days.first;
    final last = days.last;
    final target = way.targetKg;
    final arrival = way.arrival;
    final pastDays = localDaysBetween(first.day, last.day);
    final daysLeft = way.daysLeft;
    final reachesGoal = arrival != null && daysLeft != null;
    // A far or no arrival still draws a piece of the way.
    final aheadDays = reachesGoal
        ? daysLeft
        : math.max(progressFallbackAheadDays, pastDays * _aheadShare);
    final pace = way.paceKgPerWeek ?? 0;
    final small = theme.bodySmall?.copyWith(color: colors.muted);
    final strong = context
        .graphitNameOn(theme.bodySmall)
        ?.copyWith(color: colors.ink);
    final hasWayAhead =
        way.state == ProgressWayState.towards ||
        way.state == ProgressWayState.away;
    final lastKg = last.trendKg!;
    return Semantics(
      label: l10n.progressWayLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            // Android scales large sizes less than text, so the height grows
            // with the size of the labels.
            height:
                AppProgress.wayHeight *
                MediaQuery.textScalerOf(context).scale(_labelSize) /
                _labelSize,
            child: CustomPaint(
              painter: ProgressWayPainter(
                past: [
                  for (final day in days)
                    (
                      pastDays == 0
                          ? 1
                          : localDaysBetween(first.day, day.day) / pastDays,
                      day.trendKg!,
                    ),
                ],
                todayShare: hasWayAhead
                    ? (pastDays / (pastDays + aheadDays)).clamp(
                        _minTodayShare,
                        _maxTodayShare,
                      )
                    : 1,
                aheadKg: !hasWayAhead
                    ? null
                    : reachesGoal
                    ? target
                    : lastKg + pace * aheadDays / DateTime.daysPerWeek,
                spreadKg: hasWayAhead && reachesGoal
                    ? way.spreadKg
                    : way.spreadKg *
                          (daysLeft == null ? 0 : aheadDays / daysLeft),
                goalLineKg: switch (way.state) {
                  ProgressWayState.away || ProgressWayState.still => target,
                  _ => null,
                },
                reachesGoal: reachesGoal,
                startLabel: numbers.kg(first.trendKg!),
                todayLabel: trends.endsToday ? l10n.progressToday : null,
                goalLabel: target == null
                    ? null
                    : reachesGoal
                    ? l10n.progressWayTarget(numbers.shortKg(target))
                    : l10n.progressWayTargetLine(numbers.shortKg(target)),
                lineColor: colors.accent,
                inkColor: colors.ink,
                aheadColor: way.state == ProgressWayState.away
                    ? colors.over
                    : colors.ink,
                wedgeColor: colors.accent.withValues(
                  alpha: AppProgress.wedgeOpacity,
                ),
                surface: Theme.of(context).colorScheme.surfaceContainerLow,
                startStyle: small,
                labelStyle: strong,
                textScaler: MediaQuery.textScalerOf(context),
                textDirection: Directionality.of(context),
              ),
            ),
          ),
          Divider(height: AppSpacing.tight, color: colors.rule),
          Row(
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                child: ProgressTileText(
                  numbers.dayFrom(first.day, today: trends.today),
                ),
              ),
              if (arrival != null)
                ProgressTileText(l10n.progressWayArrival(numbers.day(arrival)))
              else if (!trends.endsToday)
                ProgressTileText(
                  numbers.dayFrom(last.day, today: trends.today),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Fewest days that a way without an arrival draws ahead.
const double progressFallbackAheadDays = 28;

const _labelSize = 12.0;
const _aheadShare = 0.75;
const _minTodayShare = 0.3;
const _maxTodayShare = 0.7;
