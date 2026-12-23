import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../acceptance/version_harness.dart';

void main() {
  final recipe = originalRecipe();
  final other = originalRecipe().copyWith(id: 'recipe-2', name: 'Eintopf');

  test('F10: saveNew stores a new version of the recipe with the content and '
      'the name, and returns it', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final content = contentOf(
      recipe,
      editLines(recipe, amount: {0: ('400 g Rinderhack', 0.8)}),
    );

    final saved = await app.service.saveNew(
      recipe: recipe,
      content: content,
      name: 'Weniger Hack',
    );
    await app.settle();

    expect(saved.recipeId, recipe.id);
    expect(saved.name, 'Weniger Hack');
    expect(saved.createdAt, versionNow);
    expect(saved.ingredients, content.ingredients);
    expect(saved.steps, content.steps);
    expect(saved.portions, 4);
    expect(saved.lineWeights, content.lineWeights);
    expect(saved.estimate, content.estimate);
    expect(saved.assignment, content.assignment);
    expect(await app.stored(), [saved]);
  });

  test('F10: two saves make two versions with their own ids', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final content = contentOf(recipe, keepAll(recipe));

    final first = await app.service.saveNew(
      recipe: recipe,
      content: content,
      name: 'Fassung 1',
    );
    final second = await app.service.saveNew(
      recipe: recipe,
      content: content,
      name: 'Fassung 2',
    );

    expect(first.id, isNot(second.id));
    expect(await app.stored(), hasLength(2));
  });

  test('F10: saveOnto keeps the id and the date it was made, takes the '
      'content and the name, and leaves every other version', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final own = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Mit Hähnchenhack',
    );
    final sibling = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Fassung 2',
    );
    await app.settle();
    final siblingRaw = (await app.store.raw())[sibling.id];

    final changed = await app.service.saveOnto(
      own,
      content: contentOf(
        recipe,
        editLines(recipe, amount: {0: ('400 g Rinderhack', 0.8)}),
      ),
      name: 'Hähnchen-Pfanne',
    );
    await app.settle();

    expect(changed.id, own.id);
    expect(changed.createdAt, own.createdAt);
    expect(changed.name, 'Hähnchen-Pfanne');
    expect(changed.ingredients.first, '400 g Rinderhack');
    expect(await app.stored(), hasLength(2));
    expect((await app.store.raw())[sibling.id], siblingRaw);
  });

  test(
    'F13: delete removes the version, restore brings it back as it was',
    () async {
      final app = await VersionApp.open(recipes: [recipe]);
      final one = await app.service.saveNew(
        recipe: recipe,
        content: contentOf(recipe, keepAll(recipe)),
        name: 'Mit Hähnchenhack',
      );
      final two = await app.service.saveNew(
        recipe: recipe,
        content: contentOf(recipe, keepAll(recipe)),
        name: 'Fassung 2',
      );

      await app.service.delete(one);
      await app.settle();
      expect(await app.stored(), [two]);

      await app.service.restore([one]);
      await app.settle();
      expect(await app.stored(), unorderedEquals([one, two]));
    },
  );

  test('F18: ofRecipe lists the versions of that recipe only, deleteOfRecipe '
      'takes them away and returns them', () async {
    final app = await VersionApp.open(recipes: [recipe, other]);
    final mine = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Fassung 1',
    );
    final theirs = await app.service.saveNew(
      recipe: other,
      content: contentOf(other, keepAll(other)),
      name: 'Fassung 1',
    );
    await app.settle();

    expect(await app.service.ofRecipe(recipe.id), [mine]);

    final removed = await app.service.deleteOfRecipe(recipe.id);
    await app.settle();

    expect(removed, [mine]);
    expect(await app.stored(), [theirs]);
    expect(await app.service.ofRecipe(recipe.id), isEmpty);
  });

  test(
    'F18: restore brings back every version of a recipe that was removed',
    () async {
      final app = await VersionApp.open(recipes: [recipe]);
      for (final name in ['Fassung 1', 'Fassung 2', 'Fassung 3']) {
        await app.service.saveNew(
          recipe: recipe,
          content: contentOf(recipe, keepAll(recipe)),
          name: name,
        );
      }
      await app.settle();
      final before = await app.service.ofRecipe(recipe.id);

      final removed = await app.service.deleteOfRecipe(recipe.id);
      await app.settle();
      expect(await app.stored(), isEmpty);
      await app.service.restore(removed);
      await app.settle();

      expect(await app.service.ofRecipe(recipe.id), unorderedEquals(before));
    },
  );

  test(
    'F4: saveNew and saveOnto store the Original line of each line',
    () async {
      final app = await VersionApp.open(recipes: [recipe]);
      final swapped = contentOf(
        recipe,
        editLines(recipe, swap: {1: '800 g Chinakohl'}, add: ['50 g Sahne']),
      );

      final saved = await app.service.saveNew(
        recipe: recipe,
        content: swapped,
        name: 'Mit Chinakohl',
      );
      await app.settle();

      expect(saved.originals, [...originalLines, null]);
      expect((await app.stored()).single.originals, [...originalLines, null]);

      final removed = contentOf(recipe, editLines(recipe, remove: {0}));
      final changed = await app.service.saveOnto(
        saved,
        content: removed,
        name: 'Mit Chinakohl',
      );
      await app.settle();

      expect(changed.originals, originalLines.skip(1));
      expect((await app.stored()).single.originals, originalLines.skip(1));
    },
  );

  test('F10: ofRecipe lists the oldest version first', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    for (final (id, day) in [('c', 3), ('a', 1), ('b', 2)]) {
      await app.versions.save(
        versionOf(
          recipe,
          id: id,
          name: 'Fassung $id',
          createdAt: DateTime.utc(2026, 12, day),
        ),
      );
    }
    await app.settle();

    expect((await app.service.ofRecipe(recipe.id)).map((v) => v.id), [
      'a',
      'b',
      'c',
    ]);
  });

  test('F24: a recipe nobody saved a version of has none', () async {
    final app = await VersionApp.open(recipes: [recipe]);

    expect(await app.service.ofRecipe(recipe.id), isEmpty);
  });

  test(
    'F17: a failed AI call leaves the version saved, without values',
    () async {
      final app = await VersionApp.open(recipes: [recipe]);
      app.estimates.failure = Exception('offline');
      app.assignments.failure = Exception('offline');

      final saved = await app.service.saveNew(
        recipe: recipe,
        content: contentOf(
          recipe,
          editLines(recipe, swap: {1: '800 g Chinakohl'}),
        ),
        name: 'Mit Chinakohl',
      );
      await app.settle();

      final stored = (await app.stored()).single;
      expect(stored.id, saved.id);
      expect(stored.estimate, isNull);
      expect(stored.assignment, isNull);
      expect(app.estimates.calls, 1);
      expect(app.assignments.calls, 1);
    },
  );

  test('F23: the recipe keeps no trace of a version, so 3.11.1 reads it '
      'unchanged', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final before = jsonEncode(recipe.toJson());

    await app.service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, swap: {1: '800 g Chinakohl'}),
      ),
      name: 'Mit Chinakohl',
    );
    await app.settle();

    expect(app.templates.writeCount, 0);
    expect(jsonEncode(app.templates.templates.single.toJson()), before);
  });
}
