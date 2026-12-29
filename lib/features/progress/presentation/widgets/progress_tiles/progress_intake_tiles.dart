import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/domain/progress_average.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_macro_rows.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tile "Diese Woche": what was eaten per day this week, against the goal.
class ProgressWeekTile extends ConsumerWidget {
  /// Creates the tile.
  const new({required this.onTap, super.key});

  /// Opens the page "Diese Woche".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Eating more than the goal is no warning while gaining (diary K23).
    final isGaining =
        ref
            .watch(calorieGoalControllerProvider)
            .value
            ?.calculatorProfile
            ?.goalMode ==
        CalorieGoalMode.gain;
    return _IntakeTile(
      title: AppLocalizations.of(context)!.progressTileWeek,
      scope: ProgressScope.goal,
      onTap: onTap,
      builder: (context, intake) {
        final l10n = AppLocalizations.of(context)!;
        final numbers = ProgressNumbers(context);
        final week = intake.week;
        final goal = intake.weekDayGoalKcal;
        final isOver =
            !isGaining && goal > 0 && week.eatenKcal.round() > goal.round();
        return _IntakeContent(
          kcal: numbers.whole(week.eatenKcal),
          text: goal <= 0
              ? l10n.progressWeekNoGoal
              : intake.isWeekToday
              ? l10n.progressWeekToday(numbers.whole(goal))
              : l10n.progressWeekPerDay(numbers.whole(goal)),
          textColor: isOver ? FoodLabelColors.of(context).over : null,
          macros: _macros(week),
          format: numbers.whole,
        );
      },
    );
  }
}

/// Tile "Trainingstage": how much more was eaten on training days.
class ProgressTrainingTile extends ConsumerWidget {
  /// Creates the tile for [scope].
  const new({required this.scope, required this.onTap, super.key});

  /// The chosen goal.
  final ProgressScope scope;

  /// Opens the page "Trainingstage".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _IntakeTile(
      title: AppLocalizations.of(context)!.progressTileTraining,
      scope: scope,
      onTap: onTap,
      builder: (context, intake) {
        final l10n = AppLocalizations.of(context)!;
        final numbers = ProgressNumbers(context);
        final (:training, :rest) = (
          training: intake.training,
          rest: intake.rest,
        );
        if (training.dayCount == 0) {
          return ProgressSectionNote(text: l10n.progressTrainingNoTraining);
        }
        if (rest.dayCount == 0) {
          return ProgressSectionNote(text: l10n.progressTrainingNoNormal);
        }
        // From the numbers as the page shows them, so they fit together.
        double more(double a, double b) => (a.round() - b.round()).toDouble();
        return _IntakeContent(
          kcal: numbers.signedWhole(more(training.eatenKcal, rest.eatenKcal)),
          text: l10n.progressTrainingAgainst,
          macros: (
            fat: more(training.fatGrams, rest.fatGrams),
            carbs: more(training.carbsGrams, rest.carbsGrams),
            protein: more(training.proteinGrams, rest.proteinGrams),
          ),
          format: numbers.signedWhole,
        );
      },
    );
  }
}

ProgressMacros _macros(ProgressAverage average) => (
  fat: average.fatGrams,
  carbs: average.carbsGrams,
  protein: average.proteinGrams,
);

class _IntakeTile extends ConsumerWidget {
  const new({
    required this.title,
    required this.scope,
    required this.onTap,
    required this.builder,
  });

  final String title;
  final ProgressScope scope;
  final VoidCallback onTap;
  final Widget Function(BuildContext context, ProgressIntake intake) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProgressTile(
      title: title,
      onTap: onTap,
      child: ref
          .watch(progressIntakeProvider(scope))
          .when(
            skipLoadingOnReload: true,
            data: (intake) => builder(context, intake),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }
}

class _IntakeContent extends StatelessWidget {
  const new({
    required this.kcal,
    required this.text,
    required this.macros,
    required this.format,
    this.textColor,
  });

  final String kcal;
  final String text;
  final Color? textColor;
  final ProgressMacros macros;
  final String Function(double grams) format;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressTileNumber(
          value: kcal,
          unit: AppLocalizations.of(context)!.caloriesUnitKcal,
        ),
        ProgressTileText(text, color: textColor),
        const SizedBox(height: AppSpacing.tight),
        ProgressMacroRows(macros: macros, format: format),
      ],
    );
  }
}
