import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_intake_content.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_intake_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tile "Dieser Abschnitt": what was eaten per day this week, against the goal.
class ProgressWeekTile extends ConsumerWidget {
  /// Creates the tile.
  const new({required this.onTap, super.key});

  /// Opens the page "Dieser Abschnitt".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProgressIntakeTile(
      title: AppLocalizations.of(context)!.progressTileWeek,
      scope: ProgressScope.goal,
      onTap: onTap,
      builder: (context, intake) {
        final l10n = AppLocalizations.of(context)!;
        final numbers = ProgressNumbers(context);
        final week = intake.week;
        final goal = intake.weekDayGoalKcal;
        return ProgressIntakeContent(
          kcal: numbers.whole(week.eatenKcal),
          text: goal <= 0
              ? l10n.progressWeekNoGoal
              : intake.isWeekToday
              ? l10n.progressWeekToday(numbers.whole(goal))
              : l10n.progressWeekPerDay(numbers.whole(goal)),
          textColor: intake.isWeekOver
              ? FoodLabelColors.of(context).over
              : null,
          macros: (
            fat: week.fatGrams,
            carbs: week.carbsGrams,
            protein: week.proteinGrams,
          ),
          format: numbers.whole,
        );
      },
    );
  }
}
