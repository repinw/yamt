import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';

part 'recipe_versions.g.dart';

/// The Fassungen of the recipe [recipeId], the oldest first, as
/// [allRecipeVersionsProvider] holds them. A retry reloads that provider.
@riverpod
Stream<List<RecipeVersion>> recipeVersions(Ref ref, String recipeId) {
  final versions = StreamController<List<RecipeVersion>>();
  ref
    // Another household's Fassungen are loading again, not the old ones.
    ..watch(recipeVersionRepositoryProvider)
    ..onDispose(versions.close)
    ..listen(allRecipeVersionsProvider, fireImmediately: true, (_, all) {
      switch (all) {
        // Also the error of a try that is followed by another one.
        case AsyncValue(:final error?, :final stackTrace?):
          versions.addError(error, stackTrace);
        case AsyncValue(isLoading: false, :final value?):
          versions.add(recipeVersionsOf(value, recipeId));
        case _:
      }
    });
  return versions.stream;
}

/// Watches the Fassungen of all recipes, the one listener on their documents.
@riverpod
Stream<List<RecipeVersion>> allRecipeVersions(Ref ref) =>
    ref.watch(recipeVersionRepositoryProvider).watchAll();
