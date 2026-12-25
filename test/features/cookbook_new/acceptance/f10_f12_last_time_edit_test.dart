// F10, F11, F12 at "Wie letztes Mal": it is never edited in place; a change
// saves a new Fassung, its name cannot be "Wie letztes Mal", and nothing to
// save means no sheet and no copy.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

import 'edit_harness.dart';
import 'f_last_time_harness.dart';

void main() {
  Future<EditApp> open(WidgetTester tester) async {
    final store = (await tester.runAsync<VersionStore>(VersionStore.open))!;
    final repository = RecipeLastCookRepository(scope: store.scope);
    await tester.runAsync<void>(() => repository.save(sixCook()));
    return await openEditor(
      tester,
      store: store,
      choose: lastCookId,
      extraOverrides: [
        recipeLastCookRepositoryProvider.overrideWithValue(repository),
      ],
    );
  }

  testWidgets('F12: nothing changed: "Weiter" closes the page, no sheet, no '
      'new Fassung', (tester) async {
    final edit = await open(tester);

    await edit.next();

    expect(edit.saveSheet, findsNothing);
    expect(edit.open, findsNothing);
    expect(await edit.stored(), isEmpty);
  });

  testWidgets('F10: one amount changed: the sheet offers only "Als neue '
      'Fassung", never to change "Wie letztes Mal"', (tester) async {
    final edit = await open(tester);

    await edit.setAmount(0, '900');
    await edit.next();

    expect(edit.saveSheet, findsOneWidget);
    expect(txt('Als neue Fassung', within: edit.saveSheet), findsOneWidget);
    expect(find.textContaining('“ ändern', skipOffstage: false), findsNothing);
    expect(txt('Das Original bleibt, wie es ist.'), findsOneWidget);
  });

  testWidgets('F10: "Als neue Fassung" saves "Fassung 1", "Wie letztes Mal" '
      'stays as it was', (tester) async {
    final edit = await open(tester);
    await edit.setAmount(0, '900');
    await edit.next();
    expect(edit.saveName, 'Fassung 1');

    await edit.tapLabel('Als neue Fassung', within: edit.saveSheet);

    final stored = await edit.stored();
    expect(stored.map((version) => version.name), ['Fassung 1']);
    expect(stored.single.ingredients, contains('900 g Rinderhack'));
    expect(find.byKey(key('recipe-version-last-cook')), findsNothing);
    expect(await rawLastCooks(edit.tester, edit.app), hasLength(1));
  });

  for (final name in ['Wie letztes Mal', 'wie letztes mal ']) {
    testWidgets('F11: the name "$name" is taken: nothing is saved', (
      tester,
    ) async {
      final edit = await open(tester);
      await edit.setAmount(0, '900');
      await edit.next();

      await edit.typeSaveName(name);
      await edit.tapLabel('Als neue Fassung', within: edit.saveSheet);

      expect(txt('Diesen Namen hat schon eine Fassung.'), findsOneWidget);
      expect(edit.saveSheet, findsOneWidget);
      expect(await edit.stored(), isEmpty);
    });
  }
}
