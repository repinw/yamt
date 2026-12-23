// F23: an older app (3.11.1) in the same household reads the recipe
// unchanged: the recipe document never holds a version, and the versions sit
// in a collection that app does not read. F24: a new recipe starts with only
// the Original.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';

import 'version_harness.dart';

void main() {
  final recipe = originalRecipe();

  test('F23: saving, changing, and deleting versions changes no other '
      'document, and the recipe reads the same', () async {
    final store = await VersionStore.open();
    final templates = FirestorePreparedMealTemplateRepository(
      household: (
        householdId: 'h1',
        store: FirestorePreparedMealTemplateStore(
          firestore: store.firestore,
          cipher: store.cipher,
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
    );
    expect(await templates.save(recipe), isTrue);
    // The save lands in the background; wait until the document is there.
    while ((await templates.readAll()).isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
        recipeVersionRepositoryProvider.overrideWithValue(
          RecipeVersionRepository(scope: store.scope),
        ),
        recipeEstimateRepositoryProvider.overrideWithValue(
          FakeVersionEstimates(),
        ),
        recipeAssignmentRepositoryProvider.overrideWithValue(
          FakeVersionAssignments(),
        ),
        clockProvider.overrideWithValue(() => versionNow),
      ],
    );
    addTearDown(container.dispose);
    final service = container.read(recipeVersionServiceProvider);
    final before = jsonEncode(store.everythingButVersions());
    final readBefore = jsonEncode((await templates.readAll()).single.toJson());

    final saved = await service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, swap: {1: '800 g Chinakohl'}),
      ),
      name: 'Mit Chinakohl',
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await service.saveOnto(
      saved,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Fassung 1',
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await service.delete(saved);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(jsonEncode(store.everythingButVersions()), before);
    expect(jsonEncode((await templates.readAll()).single.toJson()), readBefore);
    expect(jsonEncode(recipe.toJson()), isNot(contains('"version')));
  });

  test('F24: a new recipe has no Fassung but the Original', () async {
    final app = await VersionApp.open(recipes: [recipe]);

    expect(await app.service.ofRecipe(recipe.id), isEmpty);
    expect(await app.store.raw(), isEmpty);
  });
}
