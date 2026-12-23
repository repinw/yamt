// F10: "Weiter" saves the changes as a new Fassung or into the own one. In
// every case the Original keeps its lines, amounts, portions, and steps, and
// the other Fassungen stay as they were. The household sees the change.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'version_harness.dart';

void main() {
  final recipe = originalRecipe();

  test('F10: "Als neue Fassung" from the Original adds "Fassung 2" with the '
      'changes, and the Original stays', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final before = jsonEncode(recipe.toJson());
    final own = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Mit Hähnchenhack',
    );
    await app.settle();
    final ownRaw = (await app.store.raw())[own.id];

    final saved = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, amount: {0: ('400 g Rinderhack', 0.8)}),
      ),
      name: 'Fassung 2',
    );
    await app.settle();

    expect(
      (await app.service.ofRecipe(recipe.id)).map((v) => v.name),
      unorderedEquals(['Mit Hähnchenhack', 'Fassung 2']),
    );
    expect(saved.ingredients.first, '400 g Rinderhack');
    expect((await app.store.raw())[own.id], ownRaw);
    expect(jsonEncode(app.templates.templates.single.toJson()), before);
  });

  test('F10: "Als neue Fassung" from an own Fassung starts from its lines, '
      'and that Fassung stays', () async {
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
    final ownRaw = (await app.store.raw())[own.id];
    final shown = own.applyTo(recipe);

    final saved = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(
        shown,
        editLines(shown, amount: {1: ('400 g Spitzkohl', 0.5)}),
      ),
      name: 'Fassung 2',
    );
    await app.settle();

    expect(saved.ingredients[0], '400 g Rinderhack');
    expect(saved.ingredients[1], '400 g Spitzkohl');
    expect((await app.store.raw())[own.id], ownRaw);
  });

  test('F10: "„Mit Hähnchenhack“ ändern" holds the changes, keeps the id, and '
      'leaves the Original and the other Fassungen', () async {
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
    final before = jsonEncode(recipe.toJson());

    final changed = await app.service.saveOnto(
      own,
      content: contentOf(
        recipe,
        editLines(recipe, amount: {3: ('2 Zwiebeln', 2)}),
      ),
      name: own.name,
    );
    await app.settle();

    expect(changed.id, own.id);
    expect(changed.name, 'Mit Hähnchenhack');
    expect(changed.ingredients[3], '2 Zwiebeln');
    expect((await app.store.raw())[sibling.id], siblingRaw);
    expect(jsonEncode(app.templates.templates.single.toJson()), before);
  });

  test('F10: the household sees the new and the changed Fassung', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final member = await VersionApp.open(recipes: [recipe], store: app.store);
    final seen = member.versions.watchAll().map(
      (v) => v.map((e) => e.name).toList(),
    );
    final names = <List<String>>[];
    final subscription = seen.listen(names.add);
    addTearDown(subscription.cancel);

    final own = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Fassung 1',
    );
    await app.settle();
    await app.service.saveOnto(
      own,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Hähnchen-Pfanne',
    );
    await app.settle();

    expect(names.last, ['Hähnchen-Pfanne']);
    expect(names.any((n) => n.contains('Fassung 1')), isTrue);
  });
}
