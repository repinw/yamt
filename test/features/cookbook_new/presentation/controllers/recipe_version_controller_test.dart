import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_version_controller.dart';

import '../../acceptance/version_harness.dart';

/// A service that cannot write, as when the household is not there.
class _FailingVersions implements RecipeVersionService {
  @override
  Future<void> delete(RecipeVersion version) async =>
      throw StateError('Recipe versions are not available.');

  @override
  Future<void> restore(List<RecipeVersion> versions) async =>
      throw StateError('Recipe versions are not available.');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final recipe = originalRecipe();
  final version = versionOf(recipe, id: 'v-1', name: 'Fassung 1');

  ProviderContainer failing() {
    final container = ProviderContainer(
      overrides: [
        recipeVersionServiceProvider.overrideWithValue(_FailingVersions()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// The states the controller of the recipe goes through during [act].
  Future<(List<AsyncValue<void>>, bool)> states(
    ProviderContainer container,
    Future<bool> Function(RecipeVersionController controller) act,
  ) async {
    final seen = <AsyncValue<void>>[];
    final sub = container.listen(
      recipeVersionControllerProvider(recipe.id),
      (_, next) => seen.add(next),
    );
    addTearDown(sub.close);
    final done = await act(
      container.read(recipeVersionControllerProvider(recipe.id).notifier),
    );
    return (seen, done);
  }

  test('delete removes the Fassung: loading, then data, and true', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    await app.versions.save(version);

    final (seen, done) = await states(app.container, (c) => c.delete(version));

    expect(done, isTrue);
    expect(seen.map((s) => s.isLoading), [true, false]);
    expect(seen.last.hasError, isFalse);
    expect(await app.stored(), isEmpty);
  });

  test('delete that fails: loading, then an error, and false', () async {
    final (seen, done) = await states(failing(), (c) => c.delete(version));

    expect(done, isFalse);
    expect(seen.map((s) => s.isLoading), [true, false]);
    expect(seen.last.hasError, isTrue);
  });

  test('restore writes the deleted Fassung back as it was: true', () async {
    final app = await VersionApp.open(recipes: [recipe]);

    final (seen, done) = await states(app.container, (c) => c.restore(version));

    expect(done, isTrue);
    expect(seen.map((s) => s.isLoading), [true, false]);
    expect(await app.stored(), [version]);
  });

  test('restore that fails: an error, and false', () async {
    final (seen, done) = await states(failing(), (c) => c.restore(version));

    expect(done, isFalse);
    expect(seen.last.hasError, isTrue);
  });

  test('an undo that runs after the page closed still writes and answers '
      'true', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    // Nothing listens to the controller, as after the page closed.
    final controller = app.container.read(
      recipeVersionControllerProvider(recipe.id).notifier,
    );

    final done = await controller.restore(version);

    expect(done, isTrue);
    expect(await app.stored(), [version]);
  });

  test('a failing undo after the page closed answers false and throws '
      'nothing', () async {
    final container = failing();
    final controller = container.read(
      recipeVersionControllerProvider(recipe.id).notifier,
    );

    expect(await controller.restore(version), isFalse);
  });
}
