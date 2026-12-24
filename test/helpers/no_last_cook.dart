import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

/// A [RecipeLastCookService] that has no household to write to, so a test
/// that is not about the last cooking records nothing.
RecipeLastCookService noLastCook() => RecipeLastCookService(
  repository: RecipeLastCookRepository(scope: null),
  clock: DateTime.now,
);
