// F8: on "Bearbeiten" name and photo change without a copy and hold for every
// Fassung. The Original document is written for nothing else. A new photo
// needs a seam of the page that the tests cannot invent (see the report), so
// the photo is not driven here.
import 'package:flutter_test/flutter_test.dart';

import 'edit_harness.dart';

void main() {
  const newName = 'Hack-Kohl-Pfanne';

  testWidgets('F8: only the name changed: "Weiter" closes the page, no sheet, '
      'no Fassung, the title reads the new name', (tester) async {
    final edit = await openEditor(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );
    final before = edit.original;

    await edit.setName(newName);
    await edit.next();

    expect(edit.saveSheet, findsNothing);
    expect(edit.open, findsNothing, reason: 'Back on the recipe page.');
    expect(txt(newName), findsWidgets);
    final stored = await edit.stored();
    expect(stored, hasLength(1));
    expect(stored.single.name, 'Mit Hähnchenhack');
    expect(edit.original.name, newName);
    expect(edit.original.recipeIngredients, before.recipeIngredients);
    expect(edit.original.recipeInstructions, before.recipeInstructions);
    expect(edit.original.totalPortions, before.totalPortions);
    expect(edit.original.recipeEstimate, before.recipeEstimate);
    expect(edit.app.estimates.calls, 0);
    expect(edit.app.assignments.calls, 0);
  });

  testWidgets('F8: the new name shows for the Original and for the own '
      'Fassung, whose own name stays', (tester) async {
    final edit = await openEditor(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );
    await edit.setName(newName);
    await edit.next();

    final button = find.byKey(key('recipe-version'));
    expect(txt('Mit Hähnchenhack', within: button), findsOneWidget);
    await tester.tap(button);
    await edit.pump();
    await tester.tap(find.byKey(key('recipe-version-original')));
    await edit.pump();

    expect(txt(newName), findsWidgets);
    expect(txt('Original', within: button), findsOneWidget);
  });

  for (final (button, onto) in [
    ('Als neue Fassung', false),
    ('„Mit Hähnchenhack“ ändern', true),
  ]) {
    testWidgets('F8: the name and one amount: the sheet opens for the amount, '
        'and the new name holds for every Fassung after "$button"', (
      tester,
    ) async {
      final edit = await openEditor(
        tester,
        versions: [haehnchen()],
        choose: 'v-haehnchen',
      );
      await edit.setName(newName);
      await edit.setAmount(0, '400');

      await edit.next();
      expect(edit.saveSheet, findsOneWidget);
      await edit.tapLabel(button);

      expect(edit.original.name, newName);
      final stored = await edit.stored();
      expect(stored, hasLength(onto ? 1 : 2));
      for (final version in stored) {
        expect(
          version.applyTo(edit.original).name,
          newName,
          reason: 'Fassung "${version.name}".',
        );
      }
      expect(stored.map((v) => v.name), contains('Mit Hähnchenhack'));
    });
  }

  testWidgets('F8: an amount change alone writes no name and no photo to the '
      'Original document', (tester) async {
    final edit = await openEditor(tester);
    final before = edit.original;
    final writes = edit.app.templates.writeCount;

    await edit.setAmount(0, '400');
    await edit.next();
    await edit.tapLabel('Als neue Fassung');

    expect(edit.app.templates.writeCount, writes);
    expect(edit.original, before);
  });
}
