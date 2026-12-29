import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_intake_content.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_intake_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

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
    return ProgressIntakeTile(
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
        return ProgressIntakeContent(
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
