// F17: the page's failed try and the Kochbuch's own try for the Original do
// not take each other away, and the retry of the Kochbuch also reloads the
// Fassungen.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/cookbook_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_estimates_controller.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import 'shown_harness.dart';
import 'shown_page.dart';

/// Versions that fail to load while [failing] is on.
class _FlakyVersions extends RecipeVersionRepository {
  new(this.version) : super(scope: null);

  final RecipeVersion version;
  bool failing = false;

  @override
  Stream<List<RecipeVersion>> watchAll() => failing
      ? Stream.error(StateError('The versions did not load.'))
      : Stream.value([version]);
}

void main() {
  final bare = originalRecipe(hasEstimate: false);

  test('F17: a failed try on the page leaves the Kochbuch its own try for '
      'the Original', () async {
    final app = await ShownApp.open(recipes: [bare], keepDraft: false);
    app.estimates.failure = Exception('offline');
    final page = await openPage(app);
    await app.settle();
    expect(app.estimates.calls, 1);
    await page.close();

    app.container.listen(recipeEstimatesControllerProvider, (_, _) {});
    await app.settle();

    expect(app.estimates.calls, 2);
  });

  test(
    'F17: a failed try of the Kochbuch leaves the page its own try',
    () async {
      final app = await ShownApp.open(recipes: [bare], keepDraft: false);
      app.estimates.failure = Exception('offline');
      app.container.listen(recipeEstimatesControllerProvider, (_, _) {});
      await app.settle();
      expect(app.estimates.calls, 1);

      final page = await openPage(app);
      await app.settle();

      expect(app.estimates.calls, 2);
      expect(page.waits, isFalse);
    },
  );

  test('F17: the retry of the Kochbuch reloads the Fassungen', () async {
    final versions = _FlakyVersions(hackVersion());
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(const []),
        ),
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(),
        ),
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          FakePreparedMealTemplateRepository(templates: [originalRecipe()]),
        ),
        recipeVersionRepositoryProvider.overrideWithValue(versions),
      ],
    );
    addTearDown(container.dispose);
    final provider = recipeVersionsProvider(recipeId);
    addTearDown(container.listen(provider, (_, _) {}).close);
    versions.failing = true;
    container.invalidate(provider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(provider).hasError, isTrue);

    versions.failing = false;
    container.read(cookbookControllerProvider('de').notifier).retry();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(provider).value?.single.id, 'v-hack');
  });
}
