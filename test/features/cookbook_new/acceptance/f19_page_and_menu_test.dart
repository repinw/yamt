// F19: a Fassung deleted or changed by someone else while I look at the
// recipe page or its menu. The rows with "Bearbeiten" and a running cooking
// are not built here (see the report).
import 'package:flutter_test/flutter_test.dart';

import 'recipe_page_harness.dart';

void main() {
  final button = find.byKey(key('recipe-version'));
  const gone = '„Mit Hähnchenhack“ gibt es nicht mehr.';

  Future<void> deleteElsewhere(
    WidgetTester tester,
    PageApp page,
    String id,
  ) async {
    await tester.runAsync(() => page.app.versions.delete([id]));
    await settlePage(tester);
  }

  testWidgets('F19: the shown Fassung is deleted: the Original shows, the '
      'message stands once', (tester) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen(), reis()],
      choose: 'v-haehnchen',
    );
    expect(txt('Mit Hähnchenhack', within: button), findsOneWidget);

    await deleteElsewhere(tester, page, 'v-haehnchen');

    expect(txt('Original', within: button), findsOneWidget);
    expect(
      textOf(find.byKey(key('recipe-values'))),
      '≈ 400 kcal F 10 g KH 20 g E 40 g',
    );
    expect(txt(gone), findsOneWidget);

    // Another change in the household does not say it again.
    await tester.runAsync(() => page.app.versions.delete(['v-reis']));
    await settlePage(tester);
    expect(txt(gone), findsOneWidget);
  });

  testWidgets('F19: a Fassung deleted while the page is closed: opening the '
      'page shows the Original and no message', (tester) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );
    page.router.go('/away');
    await settlePage(tester);
    await tester.runAsync(() => page.app.versions.delete(['v-haehnchen']));
    await settlePage(tester);

    page.router.go('/home/recipe/$recipeId');
    await settlePage(tester);

    expect(txt('Original', within: button), findsOneWidget);
    expect(txtHas('gibt es nicht mehr'), findsNothing);
  });

  testWidgets('F19: the menu is open and the Fassung is deleted: its entry '
      'leaves', (tester) async {
    final page = await openRecipePage(tester, versions: [haehnchen(), reis()]);
    await tester.tap(button);
    await settlePage(tester);
    expect(find.byKey(key('recipe-version-v-haehnchen')), findsOneWidget);

    await deleteElsewhere(tester, page, 'v-haehnchen');

    expect(find.byKey(key('recipe-version-v-haehnchen')), findsNothing);
    expect(find.byKey(key('recipe-version-v-reis')), findsOneWidget);
  });

  testWidgets('F19: another member saves a Fassung: it appears in the menu, '
      'the shown Fassung stays', (tester) async {
    final page = await openRecipePage(tester, versions: [haehnchen()]);
    await tester.runAsync(() => page.app.versions.save(reis()));
    await settlePage(tester);

    expect(txt('Original', within: button), findsOneWidget);
    await tester.tap(button);
    await settlePage(tester);
    expect(find.byKey(key('recipe-version-v-reis')), findsOneWidget);
  });

  testWidgets('F19: another member changes the shown Fassung: the page shows '
      'its new lines', (tester) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );
    expect(
      txtHas('Hähnchenhack', within: find.byKey(key('recipe-ingredient-0'))),
      findsOneWidget,
    );

    final changed = haehnchen(
      lines: const [
        '300 g Tofu',
        '800 g Spitzkohl',
        '200 g Möhren',
        '1 Zwiebel',
      ],
    );
    await tester.runAsync(() => page.app.versions.save(changed));
    await settlePage(tester);

    expect(
      txtHas('Tofu', within: find.byKey(key('recipe-ingredient-0'))),
      findsOneWidget,
    );
    expect(
      txtHas('Hähnchenhack', within: find.byKey(key('recipe-ingredient-0'))),
      findsNothing,
    );
  });
}
