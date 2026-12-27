import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// The indexes of the up to four heaviest ingredient lines of [recipe],
/// heaviest first. A line weighs its amount in g or ml as [read] finds it,
/// else the weight the recipe's estimate gave it, else nothing. Lines without
/// a weight follow all others; equal lines keep the recipe's order.
List<int> heaviestRecipeLines(
  PreparedMeal recipe, {
  required TemplateIngredientRequirement? Function(String line) read,
}) {
  int weightOf(String line) => switch (read(line)) {
    TemplateIngredientRequirement(
      :final amount,
      unit: TemplateIngredientUnit.gram || TemplateIngredientUnit.milliliter,
    ) =>
      amount,
    // An estimated weight is above zero, so 0 stands for none.
    _ => recipe.recipeLineWeights[line]?.amount ?? 0,
  };

  final weights = [for (final line in recipe.recipeIngredients) weightOf(line)];
  final indexes = [for (var i = 0; i < weights.length; i++) i]
    ..sort((a, b) {
      final byWeight = weights[b].compareTo(weights[a]);
      return byWeight != 0 ? byWeight : a.compareTo(b);
    });
  return indexes.take(4).toList();
}
