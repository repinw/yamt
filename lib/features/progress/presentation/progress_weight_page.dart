import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/application/progress_last_weighings_provider.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trend_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';
import 'package:yamt/features/progress/domain/progress_weight_list.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_legend.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_view.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_weight_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_head.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_row.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_scaffold.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page "Gewicht": the weigh-ins and the trend of the chosen goal over time.
class ProgressWeightPage extends ConsumerWidget {
  /// Creates the page for the goals named [scopeName].
  const new({required this.scopeName, super.key});

  /// Name of the chosen goal.
  final String? scopeName;

  /// Key of the row that opens every weigh-in.
  static const allKey = ValueKey<String>('progress-weight-all');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scope = ProgressScope.byName(scopeName);
    return ProgressDetailScaffold(
      title: l10n.progressTileWeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ref
              .watch(progressTrendsProvider(scope))
              .when(
                skipLoadingOnReload: true,
                data: (trends) => trends.way == null
                    ? ProgressSectionNote(text: l10n.progressWayEmpty)
                    : _Weights(scope: scope, trends: trends),
                loading: () => const ProgressSectionLoading(),
                error: (_, _) => const ProgressSectionError(),
              ),
          ProgressDetailRow(
            key: allKey,
            name: l10n.progressWeightsAll,
            onTap: () => unawaited(context.push(AppRoutes.homeProgressWeights)),
          ),
        ],
      ),
    );
  }
}

class _Weights extends ConsumerWidget {
  const new({required this.scope, required this.trends});

  final ProgressScope scope;
  final ProgressTrends trends;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final numbers = ProgressNumbers(context);
    final last = trends.days.last.day;
    final left = _left(l10n, numbers);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressChartView(
          trends: trends,
          label: l10n.progressDetailWeightLabel,
          head: (period, picked) => _Head(period: period, picked: picked),
          painter: (period, picked, style) => ProgressWeightPainter(
            period: period,
            picked: picked,
            style: style,
          ),
          legend: ProgressChartLegend(
            entries: [
              (
                ProgressLegendMark.line,
                colors.accent,
                l10n.progressLegendTrend,
              ),
              (
                ProgressLegendMark.dot,
                colors.muted,
                l10n.progressLegendWeighed,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (left != null) ProgressDetailRow(name: left.name, value: left.value),
        ref
            .watch(progressLastWeighingsProvider(scope))
            .when(
              skipLoadingOnReload: true,
              data: (weighings) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final weighing in weighings)
                    ProgressDetailRow(
                      name: _day(
                        l10n,
                        numbers,
                        weighing,
                        isToday: weighing.day == last,
                      ),
                      value: l10n.progressWayTarget(
                        numbers.kg(weighing.weightKg),
                      ),
                    ),
                ],
              ),
              loading: () => const ProgressSectionLoading(),
              error: (_, _) => const ProgressSectionError(),
            ),
      ],
    );
  }

  /// The way left to the goal; nothing without one.
  ({String name, String value})? _left(
    AppLocalizations l10n,
    ProgressNumbers numbers,
  ) {
    final way = trends.way;
    final target = way?.targetKg;
    final trendKg = trends.lastTrendKg;
    if (way == null || target == null || trendKg == null) return null;
    final kg = numbers.kgLeft(trendKg, target);
    final arrival = way.arrival;
    return (
      name: l10n.progressDetailToTarget(numbers.shortKg(target)),
      value: way.state == ProgressWayState.reached
          ? l10n.progressWayReached
          : arrival == null
          ? l10n.progressDetailLeft(kg)
          : l10n.progressDetailLeftBy(kg, numbers.day(arrival)),
    );
  }

  String _day(
    AppLocalizations l10n,
    ProgressNumbers numbers,
    ProgressWeighing weighing, {
    required bool isToday,
  }) {
    final at = weighing.at;
    final time = at == null ? null : numbers.time(at);
    if (isToday && trends.endsToday) {
      return time == null
          ? l10n.progressDetailToday
          : l10n.progressDetailTodayAt(time);
    }
    final day = numbers.weekdayDay(weighing.day, today: trends.today);
    return time == null ? day : l10n.progressDetailDayAt(day, time);
  }
}

/// The change over the period, or the weight of the picked day.
class _Head extends StatelessWidget {
  const new({required this.period, required this.picked});

  final ProgressTrendPeriod period;
  final int? picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final unit = l10n.caloriesUnitKg;
    if (picked case final index?) {
      final day = period.trends.days[index];
      final weight = day.weightKg;
      final trend = day.trendKg;
      return ProgressDetailHead(
        value: switch (weight ?? trend) {
          final kg? => numbers.kg(kg),
          null => '–',
        },
        unit: unit,
        strong: numbers.weekdayDay(day.day, today: period.trends.today),
        text: weight == null || trend == null
            ? l10n.progressDetailNotWeighed
            : l10n.progressDetailTrend(numbers.kg(trend)),
      );
    }
    final (from, to) = (period.fromKg, period.toKg);
    if (from == null || to == null) {
      return ProgressDetailHead(
        value: '–',
        unit: unit,
        text: l10n.progressDetailNoWeights,
      );
    }
    return ProgressDetailHead(
      value: numbers.signedKg(roundedKg(to) - roundedKg(from)),
      unit: unit,
      strong: l10n.progressWayFromTo(numbers.kg(from), numbers.kg(to)),
      text: l10n.progressDetailTrendInPeriod,
    );
  }
}
