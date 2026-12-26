import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The kcal and macros of one portion of a recipe ([RecipePortion]), the
/// macros in their colors in three columns, "≈ … · geschätzt" while an
/// estimate is in them.
class RecipeEstimateLine extends StatelessWidget {
  /// Creates the line for [portion].
  const new({required this.portion, super.key});

  /// Key of the line.
  static const lineKey = ValueKey<String>('recipe-estimate');

  /// The portion.
  final RecipePortion portion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final values = portion.values;

    return Column(
      key: lineKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          portion.estimated
              ? l10n.recipeEstimateKcal(values.kcal.round())
              : l10n.recipePlannedKcal(values.kcal.round()),
          style: context
              .graphitRegularNumberOn(textTheme.bodyMedium)
              ?.copyWith(color: colors.ink),
        ),
        MacroGrams.columns(
          protein: values.protein,
          carbs: values.carbs,
          fat: values.fat,
        ),
      ],
    );
  }
}
