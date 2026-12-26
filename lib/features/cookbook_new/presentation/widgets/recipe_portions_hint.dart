import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A box above the steps of the recipe page: the amounts in their text are
/// for [textPortions], not for the [portions] the cook chose.
class RecipePortionsHint extends StatelessWidget {
  /// Creates the hint.
  const new({required this.textPortions, required this.portions, super.key});

  /// Key of the hint's sentence.
  static const hintKey = ValueKey<String>('recipe-portions-hint');

  /// The portions the steps are written for.
  final int textPortions;

  /// The portions the page shows.
  final int portions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = FoodLabelColors.of(context).ink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xs,
      ),
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            Icon(Icons.info_outline_rounded, color: ink),
            Expanded(
              child: Text(
                // Keeps "4 Portionen" on one line.
                keepNumbersWithUnits(
                  l10n.recipePortionsHint(textPortions, portions),
                ),
                key: hintKey,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
