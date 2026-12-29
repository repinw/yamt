import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/domain/progress_average.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_bar_row.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_bar.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_head.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_scaffold.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page "Trainingstage": what was eaten on training days against normal days.
class ProgressTrainingPage extends ConsumerWidget {
  /// Creates the page for the goals named [scopeName].
  const new({required this.scopeName, super.key});

  /// Name of the chosen goal.
  final String? scopeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProgressDetailScaffold(
      title: AppLocalizations.of(context)!.progressTileTraining,
      child: ref
          .watch(progressIntakeProvider(ProgressScope.byName(scopeName)))
          .when(
            skipLoadingOnReload: true,
            data: (intake) => _content(context, intake),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }

  Widget _content(BuildContext context, ProgressIntake intake) {
    final l10n = AppLocalizations.of(context)!;
    final (:training, :rest) = (training: intake.training, rest: intake.rest);
    if (training.dayCount == 0) {
      return ProgressSectionNote(text: l10n.progressTrainingNoTraining);
    }
    if (rest.dayCount == 0) {
      return ProgressSectionNote(text: l10n.progressTrainingNoNormal);
    }
    final numbers = ProgressNumbers(context);
    final accents = MetricAccentColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final groups = [
      for (final (name, color, unit, value) in [
        (
          l10n.progressTrainingKcal,
          FoodLabelColors.of(context).ink,
          l10n.progressKcal,
          (ProgressAverage average) => average.eatenKcal,
        ),
        (
          l10n.caloriesFatLabel,
          accents.fat,
          l10n.progressGrams,
          (ProgressAverage average) => average.fatGrams,
        ),
        (
          l10n.caloriesCarbsLabel,
          accents.carbs,
          l10n.progressGrams,
          (ProgressAverage average) => average.carbsGrams,
        ),
        (
          l10n.caloriesProteinLabel,
          accents.protein,
          l10n.progressGrams,
          (ProgressAverage average) => average.proteinGrams,
        ),
      ])
        (
          name: name,
          rows: _rows(
            context,
            color: color,
            training: value(training),
            rest: value(rest),
            format: (value) => unit(numbers.whole(value)),
          ),
        ),
    ];
    final columnRows = [for (final group in groups) ...group.rows];
    final end = intake.comparisonEnd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressDetailHead(
          // From the numbers as they show, so the difference fits them.
          value: numbers.signedWhole(
            training.eatenKcal.roundToDouble() - rest.eatenKcal.roundToDouble(),
          ),
          unit: l10n.caloriesUnitKcal,
          strong: l10n.progressTrainingOnDays,
          text: l10n.progressTrainingAgainst,
        ),
        for (final group in groups) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(group.name, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          ProgressBarRows(rows: group.rows, columnRows: columnRows),
        ],
        const SizedBox(height: AppSpacing.xl),
        ProgressTileText(
          l10n.progressTrainingCount(
            end == null
                ? l10n.progressTrainingSince(
                    numbers.dayFrom(
                      intake.comparisonStart,
                      today: intake.today,
                    ),
                  )
                : switch (numbers.days(
                    intake.comparisonStart,
                    end,
                    today: intake.today,
                  )) {
                    (final from, final to) => l10n.progressTrainingFromTo(
                      from,
                      to,
                    ),
                  },
            training.dayCount,
            rest.dayCount,
          ),
        ),
      ],
    );
  }

  static List<ProgressBarEntry> _rows(
    BuildContext context, {
    required Color color,
    required double training,
    required double rest,
    required String Function(double value) format,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.bodyMedium;
    final muted = style?.copyWith(color: FoodLabelColors.of(context).muted);
    final most = math.max(1, math.max(training, rest));
    ProgressBarEntry row(String name, double value, Color color) => (
      name: TextSpan(text: name, style: muted),
      bar: ProgressDetailBar(
        share: value / most,
        color: color,
        hasTrack: false,
      ),
      value: TextSpan(
        text: format(value),
        style: context.graphitRegularNumberOn(style),
      ),
    );
    return [
      row(l10n.progressTrainingBar, training, color),
      row(
        l10n.progressTrainingNormalBar,
        rest,
        color.withValues(alpha: AppProgress.restBarOpacity),
      ),
    ];
  }
}
