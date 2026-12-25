import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';

part 'recipe_versions.g.dart';

/// Watches the Fassungen of the recipe [recipeId], the oldest first.
@riverpod
Stream<List<RecipeVersion>> recipeVersions(Ref ref, String recipeId) => ref
    .watch(recipeVersionRepositoryProvider)
    .watchAll()
    .map((versions) => recipeVersionsOf(versions, recipeId));
