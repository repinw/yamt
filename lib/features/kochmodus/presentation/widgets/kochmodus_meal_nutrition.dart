import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_portion_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_nutrition_label.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The nutrition label of one meal: per portion or piece, and per
/// 100 g of the cooked food, "–" until the pot is weighed.
class KochmodusMealNutrition extends StatelessWidget {
  /// Creates the label of [meal].
  const new({
    required this.meal,
    required this.view,
    required this.title,
    super.key,
  });

  /// The meal.
  final KochmodusMealView meal;

  /// The cooking.
  final KochmodusView view;

  /// The meal's name above the label when there are several meals.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final kind = meal.inPieces ? 'piece' : 'portion';
    final grams = meal.gramsPerCount;
    final title = this.title;
    final eaten = meal.nutrition.perPortion(meal.count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (title != null)
          Text(title, style: textTheme.titleSmall?.copyWith(color: colors.ink)),
        KochmodusNutritionLabel(
          eaten: eaten,
          isApproximate: kochmodusMealIsApproximate(view, meal.potId),
          unknownNote: kochmodusUnknownNote(
            l10n,
            view,
            kcal: eaten.total.kcal,
            potId: meal.potId,
          ),
          per100: meal.per100,
          per100Header: l10n.caloriesEntryPer100Label(l10n.caloriesUnitGram),
          eatenHeader: grams == null
              ? l10n.kochmodusNutritionPer(kind)
              : l10n.kochmodusNutritionPerWeight(kind, grams),
        ),
      ],
    );
  }
}
