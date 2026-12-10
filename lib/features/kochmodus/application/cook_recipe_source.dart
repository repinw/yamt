import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'cook_recipe_source.g.dart';

/// The Kochbuch recipe `recipeId` as stored today, read only, or `null`
/// when it is gone or a Vorlage. Until the recipes move to their own
/// collection, the Kochmodus reads them from the cookbook templates.
@riverpod
Future<PreparedMeal?> cookRecipeTemplate(Ref ref, String recipeId) {
  return ref.watch(
    preparedMealTemplatesProvider.selectAsync(
      (templates) => templates.firstWhereOrNull(
        (template) =>
            template.id == recipeId && template.recipeIngredients.isNotEmpty,
      ),
    ),
  );
}
