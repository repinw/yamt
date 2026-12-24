// F18: removing a recipe deletes the Fassungen that the server holds, also
// those that this phone's cache lacks, and the undo writes all of them back.
// The service reads through `RecipeVersionRepository.readAllFromServer()`
// (server first, the cache when that read fails). It does not compile until
// the builder adds that method, so this file runs apart from the others.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/cookbook_controller.dart';

import 'version_harness.dart';

/// A repository whose cache knows [cached] while the server holds [onServer].
/// Deletes and writes go to the real store, which then holds [onServer].
class _PartialCache extends RecipeVersionRepository {
  new({
    required super.scope,
    required this.cached,
    required this.onServer,
    this.serverFails = false,
  }) : super();

  final List<RecipeVersion> cached;
  final List<RecipeVersion> onServer;
  final bool serverFails;

  @override
  Future<List<RecipeVersion>> readAll() async => cached;

  @override
  Future<List<RecipeVersion>> readAllFromServer() async =>
      serverFails ? cached : onServer;
}

void main() {
  final recipe = originalRecipe();

  Future<(VersionApp, List<RecipeVersion>)> household({
    required bool serverFails,
  }) async {
    final store = await VersionStore.open();
    final plain = RecipeVersionRepository(scope: store.scope);
    final first = versionOf(recipe, id: 'v1', name: 'Eins');
    final second = versionOf(recipe, id: 'v2', name: 'Zwei');
    await plain.save(first);
    await plain.save(second);
    final app = await VersionApp.open(
      recipes: [recipe],
      store: store,
      repository: _PartialCache(
        scope: store.scope,
        cached: [first],
        onServer: [first, second],
        serverFails: serverFails,
      ),
    );
    await app.settle();
    return (app, [first, second]);
  }

  Future<List<RecipeVersion>> stored(VersionApp app) =>
      RecipeVersionRepository(scope: app.store.scope).readAll();

  test('F18: a Fassung that only the server holds is deleted with the '
      'recipe, and the undo brings both back', () async {
    final (app, both) = await household(serverFails: false);
    // Nobody listens, so the controller is new for every call.
    CookbookController controller() =>
        app.container.read(cookbookControllerProvider('de').notifier);

    expect(await controller().remove(recipe), isTrue);
    await app.settle();
    expect(await stored(app), isEmpty);

    expect(await controller().restore(recipe), isTrue);
    await app.settle();
    expect(await stored(app), unorderedEquals(both));
  });

  test('F18: offline, the Fassungen that the cache knows are still deleted '
      'and come back', () async {
    final (app, both) = await household(serverFails: true);
    // Nobody listens, so the controller is new for every call.
    CookbookController controller() =>
        app.container.read(cookbookControllerProvider('de').notifier);

    expect(await controller().remove(recipe), isTrue);
    await app.settle();
    expect((await stored(app)).map((v) => v.id), ['v2']);

    expect(await controller().restore(recipe), isTrue);
    await app.settle();
    expect(await stored(app), unorderedEquals(both));
  });
}
