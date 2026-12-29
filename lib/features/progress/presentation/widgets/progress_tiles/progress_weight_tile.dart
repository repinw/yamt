import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_head.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_way_chart.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tile "Gewicht": the trend weight, its pace, and the way to the goal.
class ProgressWeightTile extends ConsumerWidget {
  /// Creates the tile for [scope].
  const new({required this.scope, required this.onTap, super.key});

  /// The chosen goal.
  final ProgressScope scope;

  /// Opens the page "Gewicht".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ProgressTile(
      title: l10n.progressTileWeight,
      onTap: onTap,
      child: ref
          .watch(progressTrendsProvider(scope))
          .when(
            skipLoadingOnReload: true,
            data: (trends) => switch ((trends.way, trends.lastTrendKg)) {
              (final way?, final kg?) => _Content(
                scope: scope,
                trends: trends,
                way: way,
                trendKg: kg,
              ),
              _ => ProgressSectionNote(text: l10n.progressWayEmpty),
            },
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }
}

class _Content extends ConsumerWidget {
  const new({
    required this.scope,
    required this.trends,
    required this.way,
    required this.trendKg,
  });

  final ProgressScope scope;
  final ProgressTrends trends;
  final ProgressWay way;
  final double trendKg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final pace = way.paceKgPerWeek;
    final isAway = way.state == ProgressWayState.away;
    final target = way.targetKg;
    final below = switch (way.state) {
      ProgressWayState.away => switch (ref
          .watch(progressIntakeProvider(scope))
          .value
          ?.weekDayGoalKcal) {
        final kcal? when kcal > 0 => l10n.progressWayBack(numbers.whole(kcal)),
        _ => null,
      },
      ProgressWayState.reached => l10n.progressWayReached,
      ProgressWayState.maintain => l10n.progressWayMaintain,
      ProgressWayState.noGoal => switch (trends.firstWeighed?.trendKg) {
        final from? when scope != ProgressScope.goal => l10n.progressWayFromTo(
          numbers.kg(from),
          numbers.kg(trendKg),
        ),
        _ => null,
      },
      _ when target != null => l10n.progressWayLeft(
        numbers.kgLeft(trendKg, target),
        numbers.shortKg(target),
      ),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressDetailHead(
          value: numbers.kg(trendKg),
          unit: l10n.caloriesUnitKg,
          strong: pace == null
              ? null
              : l10n.progressPace(numbers.signedKg(pace)),
          strongColor: isAway ? FoodLabelColors.of(context).over : null,
          text: below,
        ),
        const SizedBox(height: AppSpacing.tight),
        ProgressWayChart(trends: trends, way: way),
      ],
    );
  }
}
