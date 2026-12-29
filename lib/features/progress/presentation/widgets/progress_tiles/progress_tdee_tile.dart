import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_number.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tile "Verbrauch": the value, how certain it is, and its small line.
class ProgressTdeeTile extends ConsumerWidget {
  /// Creates the tile for [scope].
  const new({required this.scope, required this.onTap, super.key});

  /// The chosen goal.
  final ProgressScope scope;

  /// Opens the page "Verbrauch".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ProgressTile(
      title: l10n.progressTileTdee,
      onTap: onTap,
      child: ref
          .watch(progressTrendsProvider(scope))
          .when(
            skipLoadingOnReload: true,
            data: (trends) => _content(context, trends),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }

  Widget _content(BuildContext context, ProgressTrends trends) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final colors = FoodLabelColors.of(context);
    final kcal = trends.days.lastOrNull?.tdeeKcal;
    if (kcal == null) {
      return ProgressSectionNote(text: l10n.progressTdeeFirstGoal);
    }
    final known = [
      for (final day in trends.days)
        if ((day.tdeeKcal, day.tdeeHalfWidthKcal) case (
          final kcal?,
          final half?,
        ))
          (kcal, half),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressTileNumber(
          value: numbers.whole(kcal),
          unit: l10n.caloriesUnitKcal,
        ),
        ProgressTileText(
          scope is ProgressPastGoalScope
              ? l10n.progressTdeeOnDay(
                  numbers.dayFrom(trends.days.last.day, today: trends.today),
                )
              : switch (trends.certainty) {
                  ProgressCertainty.fairlySure => l10n.progressTdeeFairlySure,
                  ProgressCertainty.gettingSurer =>
                    l10n.progressTdeeGettingSurer,
                  ProgressCertainty.notWeighed => l10n.progressTdeeNotWeighed(
                    '${trends.daysWithoutWeighIn ?? trends.days.length}',
                  ),
                  ProgressCertainty.unsure || null => l10n.progressTdeeUnsure,
                },
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: l10n.progressTdeeLabel,
          child: SizedBox(
            height: AppProgress.sparkHeight,
            child: CustomPaint(
              painter: _SparkPainter(
                days: known.sublist(
                  math.max(0, known.length - AppProgress.sparkDays),
                ),
                lineColor: colors.ink,
                areaColor: colors.accent.withValues(
                  alpha: AppProgress.areaOpacity,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The Verbrauch of the last days with the area around it.
class _SparkPainter extends CustomPainter {
  const new({
    required this.days,
    required this.lineColor,
    required this.areaColor,
  });

  /// Value and distance to the edge of the area, per day.
  final List<(double, double)> days;
  final Color lineColor;
  final Color areaColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final low = days.map((day) => day.$1 - day.$2).reduce(math.min);
    final high = days.map((day) => day.$1 + day.$2).reduce(math.max);
    final range = math.max(high - low, 1);
    const inset = AppProgress.sparkPointRadius;
    double x(int index) => days.length == 1
        ? size.width - inset
        : inset + index / (days.length - 1) * (size.width - 2 * inset);
    double y(double kcal) => (high - kcal) / range * size.height;
    final line = [
      for (final (index, day) in days.indexed) Offset(x(index), y(day.$1)),
    ];
    final edge = [
      for (final (index, day) in days.indexed)
        Offset(x(index), y(day.$1 + day.$2)),
      for (final (index, day) in days.indexed.toList().reversed)
        Offset(x(index), y(day.$1 - day.$2)),
    ];
    canvas
      ..drawPath(Path()..addPolygon(edge, true), Paint()..color = areaColor)
      ..drawPath(
        Path()..addPolygon(line, false),
        Paint()
          ..color = lineColor
          ..strokeWidth = AppProgress.trendStroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      )
      ..drawCircle(
        line.last,
        AppProgress.sparkPointRadius,
        Paint()..color = lineColor,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter oldDelegate) =>
      !listEquals(oldDelegate.days, days) ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.areaColor != areaColor;
}
