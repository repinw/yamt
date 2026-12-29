import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trend_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_legend.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_view.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_tdee_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_head.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_row.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_scaffold.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_macro_line.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page "Verbrauch": the calculated Verbrauch over time with its area,
/// against what was eaten.
class ProgressTdeePage extends ConsumerWidget {
  /// Creates the page for the goals named [scopeName].
  const new({required this.scopeName, super.key});

  /// Name of the chosen goal.
  final String? scopeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ProgressDetailScaffold(
      title: l10n.progressTileTdee,
      child: ref
          .watch(progressTrendsProvider(ProgressScope.byName(scopeName)))
          .when(
            skipLoadingOnReload: true,
            data: (trends) => trends.days.last.tdeeKcal == null
                ? ProgressSectionNote(text: l10n.progressTdeeFirstGoal)
                : _content(context, trends),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }

  Widget _content(BuildContext context, ProgressTrends trends) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final nextCheckIn = trends.nextCheckInDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressChartView(
          trends: trends,
          label: l10n.progressTdeeLabel,
          head: (period, picked) => _Head(period: period, picked: picked),
          painter: (period, picked, style) =>
              ProgressTdeePainter(period: period, picked: picked, style: style),
          legend: ProgressChartLegend(
            entries: [
              (ProgressLegendMark.line, colors.ink, l10n.progressLegendTdee),
              (
                ProgressLegendMark.area,
                colors.accent.withValues(alpha: AppProgress.areaOpacity),
                l10n.progressLegendLikely,
              ),
              (
                ProgressLegendMark.area,
                colors.muted.withValues(alpha: AppProgress.eatenBarOpacity),
                l10n.progressLegendEaten,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (trends.isCheckInOpen)
          ProgressDetailRow(name: l10n.progressTdeeCheckInOpen)
        else if (nextCheckIn != null)
          ProgressDetailRow(
            name: l10n.progressDetailNextReview,
            value: ProgressNumbers(context).day(nextCheckIn),
          ),
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.tight,
            children: [
              Text(l10n.progressDetailWhyArea, style: textTheme.titleSmall),
              Text(
                l10n.progressDetailWhyAreaBody,
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The Verbrauch of the picked or the last day, and what was eaten then or
/// per day in the period.
class _Head extends StatelessWidget {
  const new({required this.period, required this.picked});

  final ProgressTrendPeriod period;
  final int? picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final textTheme = Theme.of(context).textTheme;
    final days = period.trends.days;
    final index = picked ?? period.last;
    final day = days[index];
    final isToday = period.trends.endsToday && index == days.length - 1;
    final kcal = day.tdeeKcal;
    final half = day.tdeeHalfWidthKcal;
    final perDay = period.eatenPerDay;
    final (eaten, macros) = picked == null
        ? (perDay?.kcal, perDay?.macros)
        : (day.eatenKcal, day.macros);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressDetailHead(
          value: kcal == null ? '–' : numbers.whole(kcal),
          unit: l10n.caloriesUnitKcal,
          strong: isToday
              ? l10n.progressToday
              : numbers.weekdayDay(day.day, today: period.trends.today),
          text: kcal == null || half == null
              ? null
              : l10n.progressDetailLikely(
                  numbers.wholeTen(kcal - half),
                  numbers.wholeTen(kcal + half),
                ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            Text(
              picked == null
                  ? l10n.progressDetailEatenPerDay
                  : isToday
                  ? l10n.progressDetailEatenSoFar
                  : l10n.progressDetailEatenOnDay,
              style: textTheme.bodyMedium,
            ),
            Text(
              eaten == null
                  ? l10n.progressDetailNothingLogged
                  : l10n.progressKcal(numbers.whole(eaten)),
              style: context.graphitRegularNumberOn(textTheme.titleMedium),
            ),
          ],
        ),
        // An empty day keeps the line, so the chart does not move.
        if (macros == null)
          const ProgressTileText('')
        else
          ProgressMacroLine(macros: macros),
      ],
    );
  }
}
