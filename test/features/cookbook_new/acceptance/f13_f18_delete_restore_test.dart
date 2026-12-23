// F13: a Fassung is deleted and comes back with "Rückgängig". F18: a deleted
// recipe takes its Fassungen with it, and "Rückgängig" brings all back.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/cookbook_controller.dart';

import 'version_harness.dart';

Future<void> _listen(ProviderContainer container) async {
  final provider = cookbookControllerProvider('de');
  final subscription = container.listen(provider, (_, _) {});
  addTearDown(subscription.close);
  while (container.read(provider).isLoading) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  final recipe = originalRecipe();
  final otherRecipe = originalRecipe().copyWith(
    id: 'recipe-2',
    name: 'Eintopf',
  );

  test('F13: a deleted Fassung is gone for the household, "Rückgängig" brings '
      'it back with its lines, name, and values', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final own = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, amount: {3: ('2 Zwiebeln', 2)}),
      ),
      name: 'Mit Hähnchenhack',
    );
    await app.settle();

    await app.service.delete(own);
    await app.settle();
    expect(await app.service.ofRecipe(recipe.id), isEmpty);
    expect(await app.store.raw(), isEmpty);

    await app.service.restore([own]);
    await app.settle();
    expect(await app.service.ofRecipe(recipe.id), [own]);
  });

  test('F18: removing a recipe takes its Fassungen along and leaves the '
      'Fassungen of other recipes', () async {
    final app = await VersionApp.open(recipes: [recipe, otherRecipe]);
    await _listen(app.container);
    final mine = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Mit Hähnchenhack',
    );
    final theirs = await app.service.saveNew(
      recipe: otherRecipe,
      content: contentOf(otherRecipe, keepAll(otherRecipe)),
      name: 'Fassung 1',
    );
    await app.settle();
    final controller = app.container.read(
      cookbookControllerProvider('de').notifier,
    );

    expect(await controller.remove(recipe), isTrue);
    await app.settle();

    expect(app.templates.templates.map((t) => t.id), ['recipe-2']);
    expect(await app.stored(), [theirs]);
    expect(await app.stored(), isNot(contains(mine)));
  });

  test('F18: "Rückgängig" brings the recipe back with every Fassung', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    await _listen(app.container);
    final saved = [
      for (final name in ['Mit Hähnchenhack', 'Fassung 2'])
        await app.service.saveNew(
          recipe: recipe,
          content: contentOf(recipe, keepAll(recipe)),
          name: name,
        ),
    ];
    await app.settle();
    final controller = app.container.read(
      cookbookControllerProvider('de').notifier,
    );

    expect(await controller.remove(recipe), isTrue);
    await app.settle();
    expect(await app.stored(), isEmpty);
    expect(await controller.restore(recipe), isTrue);
    await app.settle();

    expect(app.templates.templates.single, recipe);
    expect(await app.stored(), unorderedEquals(saved));
  });

  test('F18: remove and restore bring every Fassung back although nobody '
      'listens to the controller', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final saved = [
      for (final name in ['Mit Hähnchenhack', 'Fassung 2'])
        await app.service.saveNew(
          recipe: recipe,
          content: contentOf(recipe, keepAll(recipe)),
          name: name,
        ),
    ];
    await app.settle();

    final provider = cookbookControllerProvider('de');
    expect(await app.container.read(provider.notifier).remove(recipe), isTrue);
    await app.settle();
    expect(await app.stored(), isEmpty);
    // The controller is gone with its listeners; a new one restores.
    expect(await app.container.read(provider.notifier).restore(recipe), isTrue);
    await app.settle();

    expect(app.templates.templates.single, recipe);
    expect(await app.stored(), unorderedEquals(saved));
  });

  test('F18: removing a recipe without Fassungen works as before', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    await _listen(app.container);
    final controller = app.container.read(
      cookbookControllerProvider('de').notifier,
    );

    expect(await controller.remove(recipe), isTrue);
    expect(app.templates.templates, isEmpty);
    expect(await controller.restore(recipe), isTrue);
    expect(app.templates.templates.single, recipe);
  });
}
