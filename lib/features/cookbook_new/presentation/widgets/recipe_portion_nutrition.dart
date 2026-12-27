import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_cooked_date.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';
import 'package:yamt/l10n/app_localizations.dart';

// The rows the table always shows, also where their value is unknown.
const _listed = NutritionFacts(
  kcal: 0,
  fat: 0,
  saturatedFat: 0,
  carbs: 0,
  sugar: 0,
  fiber: 0,
  protein: 0,
  salt: 0,
);

/// "Nährwerte" below the steps of the recipe page: the app's nutrition table
/// with one portion of what the page shows, a value nobody knows as "–", and
/// beside the title where the values come from.
class RecipePortionNutrition extends ConsumerWidget {
  /// Creates the table of [shown] with its [portion].
  const new({required this.shown, required this.portion, super.key});

  /// What the page shows.
  final ShownRecipe shown;

  /// One portion of it; `null` without values.
  final ShownRecipePortion? portion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final portion = this.portion;
    final now = ref.watch(clockProvider)();
    final facts = portion?.facts ?? const NutritionFacts();
    // The last cooking, else the running one, else the estimate.
    final note = switch (shown.lastCook) {
      _ when portion == null => null,
      final last? => l10n.recipeNutritionPortionCooked(
        recipeCookedDate(l10n.localeName, last.cookedAt, now),
      ),
      null when shown.run == null => l10n.recipeNutritionPortionEstimated,
      null => l10n.recipeNutritionPortionCooking,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: EatLabelTable(
        rows: nutritionFactsRows(
          context,
          // Whole grams for what also stands in the strip on top, so the two
          // never differ.
          eaten: NutritionFacts(
            kcal: facts.kcal,
            fat: facts.fat?.roundToDouble(),
            saturatedFat: facts.saturatedFat,
            carbs: facts.carbs?.roundToDouble(),
            sugar: facts.sugar,
            fiber: facts.fiber,
            protein: facts.protein?.roundToDouble(),
            salt: facts.salt,
          ),
          unknownEaten: l10n.eatPageMealUnknownValue,
          listed: _listed,
          // Some food of the cooking did not give these.
          atLeast: shown.lastCook?.atLeast ?? const {},
          isApproximate: portion?.estimated ?? false,
        ),
        eatenHeader: note,
      ),
    );
  }
}
