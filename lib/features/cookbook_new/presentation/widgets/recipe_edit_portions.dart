import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/portion_stepper.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Portionen" of "Bearbeiten" with the Original's count under it and the
/// stepper.
class RecipeEditPortions extends StatelessWidget {
  /// Creates the row for [portions].
  const new({
    required this.portions,
    required this.originalPortions,
    required this.onChanged,
    super.key,
  });

  /// Key of the row.
  static const portionsKey = ValueKey<String>('recipe-editor-portions');

  /// Key of the minus button.
  static const lessKey = ValueKey<String>('recipe-editor-less');

  /// Key of the plus button.
  static const moreKey = ValueKey<String>('recipe-editor-more');

  /// The portions of the lines.
  final int portions;

  /// The portions of the Original.
  final int originalPortions;

  /// Called with the new count.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      key: portionsKey,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recipePortionsLabel,
                style: textTheme.titleMedium?.copyWith(color: colors.ink),
              ),
              Text(
                l10n.recipeOriginalPortions(originalPortions),
                style: textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        PortionStepper(
          count: portions,
          onChanged: onChanged,
          lessTooltip: l10n.cookedPortionsLess,
          moreTooltip: l10n.cookedPortionsMore,
          lessKey: lessKey,
          moreKey: moreKey,
        ),
      ],
    );
  }
}
