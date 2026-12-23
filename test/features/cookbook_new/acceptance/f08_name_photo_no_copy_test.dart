// F8: name and photo change without a copy and hold for every Fassung. The
// recipe holds them; a version shows the recipe's name and photo.
import 'package:flutter_test/flutter_test.dart';

import 'version_harness.dart';

void main() {
  final recipe = originalRecipe();

  test('F8: a new name and photo of the recipe show on every Fassung and make '
      'no copy and no write of a version', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final own = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, amount: {0: ('400 g Rinderhack', 0.8)}),
      ),
      name: 'Mit Hähnchenhack',
    );
    await app.settle();
    final raw = await app.store.raw();

    await app.templates.update(
      recipe.id,
      (current) => current.copyWith(
        name: 'Hack-Kohl-Pfanne',
        imageUrl: 'https://example.test/neu.jpg',
      ),
    );
    final renamed = app.templates.templates.single;
    await app.settle();

    final shown = (await app.stored()).single.applyTo(renamed);
    expect(shown.name, 'Hack-Kohl-Pfanne');
    expect(shown.imageUrl, 'https://example.test/neu.jpg');
    // The Fassung keeps its own name and content; nothing was written.
    expect((await app.stored()).single.name, 'Mit Hähnchenhack');
    expect((await app.stored()).single.id, own.id);
    expectSameRaw(await app.store.raw(), raw);
    expect(await app.store.raw(), hasLength(1));
    // The Original keeps what it had.
    expect(renamed.recipeIngredients, recipe.recipeIngredients);
    expect(renamed.totalPortions, recipe.totalPortions);
  });

  test(
    'Z7: a save with only the name asks no AI and keeps the values',
    () async {
      final app = await VersionApp.open(recipes: [recipe]);
      final own = await app.service.saveNew(
        recipe: recipe,
        content: contentOf(recipe, keepAll(recipe)),
        name: 'Mit Hähnchenhack',
      );
      await app.settle();

      final renamed = await app.service.saveOnto(
        own,
        content: contentOf(recipe, keepAll(recipe)),
        name: 'Hähnchen-Pfanne',
      );
      await app.settle();

      expect(renamed.name, 'Hähnchen-Pfanne');
      expect(renamed.estimate, own.estimate);
      expect(renamed.assignment, own.assignment);
      expect(app.estimates.calls, 0);
      expect(app.assignments.calls, 0);
    },
  );
}
