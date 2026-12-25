// F10: "Weiter" opens the sheet "Als Fassung speichern" with the difference
// line, the field "Name der Fassung", its buttons, and "Das Original bleibt,
// wie es ist."; a button saves a new Fassung or changes the own one.
import 'package:flutter_test/flutter_test.dart';

import 'edit_harness.dart';

void main() {
  const ownButton = '„Mit Hähnchenhack“ ändern';

  Future<EditApp> changed(
    WidgetTester tester, {
    String? choose,
    bool withOwn = true,
  }) async {
    final edit = await openEditor(
      tester,
      versions: withOwn ? [haehnchen()] : const [],
      choose: choose,
    );
    await edit.setAmount(0, choose == null ? '400' : '300');
    await edit.next();
    return edit;
  }

  testWidgets('F10: from the Original the sheet has the title, the '
      'difference line, the field, only "Als neue Fassung", and the promise', (
    tester,
  ) async {
    final edit = await changed(tester);

    expect(edit.saveSheet, findsOneWidget);
    expect(txt('Als Fassung speichern'), findsOneWidget);
    expect(
      txtHas(
        'Rinderhack 400 statt 500 g',
        within: find.byKey(key('recipe-save-difference')),
      ),
      findsOneWidget,
    );
    expect(find.text('Name der Fassung'), findsWidgets);
    expect(find.text('Als neue Fassung'), findsOneWidget);
    expect(find.textContaining('ändern'), findsNothing);
    expect(txt('Das Original bleibt, wie es ist.'), findsOneWidget);
  });

  testWidgets('F10: from an own Fassung the sheet also has "„Mit '
      'Hähnchenhack“ ändern"', (tester) async {
    await changed(tester, choose: 'v-haehnchen');

    expect(find.text('Als neue Fassung'), findsOneWidget);
    expect(find.text(ownButton), findsOneWidget);
  });

  testWidgets('F10: "Als neue Fassung" with "Fassung 2": the Fassung is in the '
      'menu, the page shows it, the message says the Original stays', (
    tester,
  ) async {
    final edit = await changed(tester);
    expect(edit.saveName, 'Fassung 2');
    final before = await edit.stored();

    await edit.tapLabel('Als neue Fassung');

    final stored = await edit.stored();
    expect(stored, hasLength(2));
    final added = stored.firstWhere((v) => v.name == 'Fassung 2');
    expect(added.ingredients.first, startsWith('400 g'));
    expect(added.ingredients.first, contains('Rinderhack'));
    expect(stored.firstWhere((v) => v.id == 'v-haehnchen'), before.single);
    expect(edit.original.recipeIngredients, originalLines);
    expect(edit.open, findsNothing);
    expect(
      txt('Fassung 2', within: find.byKey(key('recipe-version'))),
      findsOneWidget,
    );
    expect(
      txt('„Fassung 2“ gespeichert. Das Original bleibt.'),
      findsOneWidget,
    );
  });

  testWidgets('F10: "„Mit Hähnchenhack“ ändern" holds the changes, keeps '
      'the id and the place, and keeps the name', (tester) async {
    final edit = await changed(tester, choose: 'v-haehnchen');

    await edit.tapLabel(ownButton);

    final stored = await edit.stored();
    expect(stored, hasLength(1));
    expect(stored.single.id, 'v-haehnchen');
    expect(stored.single.name, 'Mit Hähnchenhack');
    expect(stored.single.ingredients.first, startsWith('300 g'));
    expect(edit.original.recipeIngredients, originalLines);
    expect(
      txt('Mit Hähnchenhack', within: find.byKey(key('recipe-version'))),
      findsOneWidget,
    );
    expect(txt('„Mit Hähnchenhack“ gespeichert'), findsOneWidget);
  });

  testWidgets('F10: the other Fassung stays as it was, byte for byte', (
    tester,
  ) async {
    final edit = await changed(tester);
    final raw = await tester.runAsync(edit.app.store.raw);

    await edit.tapLabel('Als neue Fassung');

    final after = await tester.runAsync(edit.app.store.raw);
    expectSameRaw(after!, raw!);
    expect(after, hasLength(2));
  });

  for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
    ('the scrim', (tester) => tester.tapAt(const Offset(200, 20))),
    (
      'back',
      (tester) async {
        await tester.binding.handlePopRoute();
      },
    ),
  ]) {
    testWidgets('F10: leaving the sheet by $how saves nothing and leaves '
        '"Bearbeiten" open with the changes', (tester) async {
      final edit = await changed(tester);

      await close(tester);
      await edit.pump();

      expect(edit.saveSheet, findsNothing);
      expect(edit.open, findsOneWidget);
      expect(edit.rowText(0), contains('400 g'));
      expect(edit.rowText(0), contains('statt 500 g'));
      expect(await edit.stored(), hasLength(1));
      expect(
        edit.app.templates.templates.single.recipeIngredients,
        originalLines,
      );
    });
  }

  testWidgets('F10: the household sees the new Fassung in its menu', (
    tester,
  ) async {
    final edit = await changed(tester);

    await edit.tapLabel('Als neue Fassung');
    await tester.runAsync(edit.app.settle);

    final other = await tester.runAsync(edit.app.versions.readAll);
    expect(other!.map((v) => v.name), containsAll(['Fassung 2']));
  });
}
