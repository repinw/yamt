// F13: a Fassung is deleted from the menu after a question and comes back
// with "Rückgängig". F19: a Fassung that someone else deleted while I edit it
// is saved only as a new one. The data layer has its own tests; these drive
// the page.
import 'package:flutter_test/flutter_test.dart';

import 'edit_harness.dart';

void main() {
  final button = find.byKey(key('recipe-version'));
  final deleteEntry = find.byKey(key('recipe-version-delete-v-haehnchen'));

  Future<PageApp> menuOf(WidgetTester tester, {String? choose}) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen(), reis()],
      choose: choose,
    );
    await tester.tap(button);
    await settlePage(tester);
    await tester.tap(deleteEntry);
    await settlePage(tester);
    return page;
  }

  testWidgets('F13: "Fassung löschen" asks with the title, the sentence, '
      '"Fassung löschen" and "Behalten"', (tester) async {
    await menuOf(tester);

    expect(txt('„Mit Hähnchenhack“ löschen?'), findsOneWidget);
    expect(
      txt('Wir löschen diese Fassung. Das Original bleibt.'),
      findsOneWidget,
    );
    expect(find.text('Behalten'), findsOneWidget);
    expect(find.text('Fassung löschen'), findsWidgets);
  });

  testWidgets('F13: "Behalten" changes nothing and leaves the menu open', (
    tester,
  ) async {
    final page = await menuOf(tester);

    await tester.tap(find.text('Behalten'));
    await settlePage(tester);

    expect(txt('Fassung'), findsOneWidget);
    expect(deleteEntry, findsOneWidget);
    expect(await tester.runAsync(page.app.versions.readAll), hasLength(2));
  });

  testWidgets('F13: deleted while not shown: dialog and menu close, the '
      'message with "Rückgängig" shows, the shown Fassung stays', (
    tester,
  ) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen(), reis()],
      choose: 'v-reis',
    );
    await tester.tap(button);
    await settlePage(tester);
    await tester.tap(deleteEntry);
    await settlePage(tester);

    await tester.tap(find.text('Fassung löschen').last);
    await settlePage(tester);

    expect(txt('„Mit Hähnchenhack“ löschen?'), findsNothing);
    expect(txt('Fassung'), findsNothing);
    expect(txt('„Mit Hähnchenhack“ gelöscht'), findsOneWidget);
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(txt('Mit Reis', within: button), findsOneWidget);
    final stored = await tester.runAsync(page.app.versions.readAll);
    expect(stored!.map((v) => v.id), ['v-reis']);
  });

  testWidgets('F13: deleted while shown: the page shows the Original; '
      '"Rückgängig" brings it back with its lines and shows it again', (
    tester,
  ) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );
    await tester.tap(button);
    await settlePage(tester);
    await tester.tap(deleteEntry);
    await settlePage(tester);
    await tester.tap(find.text('Fassung löschen').last);
    await settlePage(tester);

    expect(txt('Original', within: button), findsOneWidget);

    await tester.tap(find.text('Rückgängig'));
    await settlePage(tester);

    final stored = await tester.runAsync(page.app.versions.readAll);
    expect(stored!.single.id, 'v-haehnchen');
    expect(stored.single.ingredients, haehnchenLines);
    expect(txt('Mit Hähnchenhack', within: button), findsOneWidget);
  });

  testWidgets('F19: I edit "Mit Hähnchenhack", another member deletes it: my '
      'changes stay and the sheet offers only "Als neue Fassung"', (
    tester,
  ) async {
    final edit = await openEditor(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );
    await edit.setAmount(0, '300');

    await tester.runAsync(() => edit.app.versions.delete(['v-haehnchen']));
    await edit.pump();
    expect(edit.rowText(0), contains('300 g'));
    await edit.next();

    expect(edit.saveSheet, findsOneWidget);
    expect(find.text('Als neue Fassung'), findsOneWidget);
    expect(find.textContaining('ändern'), findsNothing);
    await edit.tapLabel('Als neue Fassung');
    final stored = await edit.stored();
    expect(stored, hasLength(1));
    expect(stored.single.id, isNot('v-haehnchen'));
    expect(stored.single.ingredients.first, startsWith('300 g'));
  });
}
