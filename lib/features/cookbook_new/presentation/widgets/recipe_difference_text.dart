import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _separator = ' · ';

/// [difference] as the line under a version's name says it, with every part:
/// the portions first, the steps last.
String recipeDifferenceText(
  RecipeDifference difference,
  AppLocalizations l10n,
) {
  if (difference.isEmpty) return l10n.recipeVersionDiffSameAsOriginal;
  return [
    if (difference.portions case final count?) l10n.recipeVersionDiffFor(count),
    for (final part in difference.parts) _partText(part, l10n),
    if (difference.stepsChanged) l10n.recipeVersionDiffStepsChanged,
  ].join(_separator);
}

String _partText(RecipeDifferencePart part, AppLocalizations l10n) =>
    switch (part) {
      RecipeFoodSwapped(
        :final food,
        :final originalFood,
        :final amount?,
        :final originalAmount?,
      ) =>
        l10n.recipeVersionDiffSwapAmount(
          amount,
          food,
          originalAmount,
          originalFood,
        ),
      RecipeFoodSwapped(:final food, :final originalFood, :final amount?) =>
        l10n.recipeVersionDiffSwapNewAmount(amount, food, originalFood),
      RecipeFoodSwapped(
        :final food,
        :final originalFood,
        :final originalAmount?,
      ) =>
        l10n.recipeVersionDiffSwapOriginalAmount(
          food,
          originalAmount,
          originalFood,
        ),
      RecipeFoodSwapped(:final food, :final originalFood) =>
        l10n.recipeVersionDiffSwap(food, originalFood),
      RecipeFoodRemoved(:final food) => l10n.recipeVersionDiffWithout(food),
      RecipeFoodAdded(:final food) => l10n.recipeVersionDiffAdded(food),
      RecipeAmountChanged(
        :final food,
        :final amount,
        :final originalAmount,
        :final unit?,
      ) =>
        l10n.recipeVersionDiffAmount(food, amount, originalAmount, unit),
      // Without a shared unit each amount carries its own, so none follows.
      RecipeAmountChanged(:final food, :final amount, :final originalAmount) =>
        l10n.recipeVersionDiffAmountFull(food, amount, originalAmount),
    };
