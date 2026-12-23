import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_sentence.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A notice above the sentence of a step: the amounts in its text are for the
/// recipe's own portions and, [withTiles], where those of this cooking stand.
class KochmodusPortionsHint extends StatelessWidget {
  /// Creates the hint for a recipe written for [basePortions].
  const new({required this.basePortions, required this.withTiles, super.key});

  /// The portions the recipe's text is written for.
  final int basePortions;

  /// Whether the step has tiles with the amounts of this cooking.
  final bool withTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = FoodLabelColors.of(context).ink;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Icon(Icons.info_outline_rounded, color: ink),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.tight,
              children: [
                // Keeps "4 Portionen" on one line.
                KochmodusStepSentence(
                  text: l10n.kochmodusGuidePortions(basePortions),
                  style: textTheme.titleMedium?.copyWith(color: ink),
                ),
                if (withTiles)
                  Text(
                    l10n.kochmodusGuideTilesHaveAmounts,
                    style: textTheme.bodyMedium?.copyWith(color: ink),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
