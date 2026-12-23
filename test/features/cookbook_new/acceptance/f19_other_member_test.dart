// F19: a Fassung deleted or changed by someone else in the household. The data
// side: what a watching member sees, and that a delete of another member is
// never undone by a save, a change, or an estimate that was on its way.
import 'package:flutter_test/flutter_test.dart';

import 'version_harness.dart';

void main() {
  final recipe = originalRecipe();

  test(
    'F19: a member sees what another member saves, changes, and deletes',
    () async {
      final me = await VersionApp.open(recipes: [recipe]);
      final other = await VersionApp.open(recipes: [recipe], store: me.store);
      final seen = <List<String>>[];
      final subscription = me.versions.watchAll().listen(
        (versions) => seen.add([for (final v in versions) v.name]),
      );
      addTearDown(subscription.cancel);
      await me.settle();

      final own = await other.service.saveNew(
        recipe: recipe,
        content: contentOf(recipe, keepAll(recipe)),
        name: 'Fassung 2',
      );
      await me.settle();
      expect(seen.last, ['Fassung 2']);

      await other.service.saveOnto(
        own,
        content: contentOf(
          recipe,
          editLines(recipe, amount: {0: ('400 g Rinderhack', 0.8)}),
        ),
        name: 'Fassung 2',
      );
      await me.settle();
      expect((await me.stored()).single.ingredients.first, '400 g Rinderhack');

      await other.service.delete(own);
      await me.settle();
      expect(seen.last, isEmpty);
    },
  );

  test('F19: a version that another member deletes while its estimate and '
      'assignment run stays deleted', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    app.estimates.hold();
    app.assignments.hold();
    final saved = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, swap: {1: '800 g Chinakohl'}),
      ),
      name: 'Mit Chinakohl',
    );
    await app.settle();
    expect(await app.store.raw(), hasLength(1));

    await app.store.collection.doc(saved.id).delete();
    app.estimates.release();
    app.assignments.release();
    await app.settle();

    expect(app.estimates.calls, 1);
    expect(await app.store.raw(), isEmpty);
    expect(await app.stored(), isEmpty);
  });

  test('F19: a save onto a version that another member deleted does not bring '
      'it back', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final own = await app.service.saveNew(
      recipe: recipe,
      content: contentOf(recipe, keepAll(recipe)),
      name: 'Mit Hähnchenhack',
    );
    await app.settle();
    await app.store.collection.doc(own.id).delete();

    await app.service
        .saveOnto(
          own,
          content: contentOf(
            recipe,
            editLines(recipe, amount: {0: ('400 g Rinderhack', 0.8)}),
          ),
          name: 'Mit Hähnchenhack',
        )
        .then<void>((_) {}, onError: (Object _) {});
    await app.settle();

    expect(await app.store.raw(), isEmpty);
  });
}
