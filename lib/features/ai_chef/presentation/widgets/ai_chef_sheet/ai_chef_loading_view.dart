import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Wir stellen ein Rezept zusammen …" with the app's progress indicator
/// while the recipe idea comes.
class AiChefLoadingView extends StatelessWidget {
  /// Creates a loading view.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);

    // A modal sheet is only as wide as its content: without the full width
    // the sheet would follow the length of the sentence.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.aiChefGeneratingTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}
