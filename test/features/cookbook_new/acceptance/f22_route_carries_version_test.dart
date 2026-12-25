// F22: "Vorbereiten" and a tap on a row open the cooking with the Fassung the
// page shows: the route carries its id. The Original carries none.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';

import 'recipe_page_harness.dart';

void main() {
  Map<String, String> query(PageApp page) =>
      Uri.parse(page.location).queryParameters;

  testWidgets('F22: "Vorbereiten" at "Mit Hähnchenhack" sends its id', (
    tester,
  ) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    await tester.tap(find.byKey(key('recipe-cook')));
    await settlePage(tester);

    expect(Uri.parse(page.location).path, '/home/cook/$recipeId');
    expect(query(page)[AppRoutes.homeCookVersionParam], 'v-haehnchen');
  });

  testWidgets('F22: "Vorbereiten" at the Original sends no Fassung', (
    tester,
  ) async {
    final page = await openRecipePage(tester, versions: [haehnchen()]);

    await tester.tap(find.byKey(key('recipe-cook')));
    await settlePage(tester);

    expect(Uri.parse(page.location).path, '/home/cook/$recipeId');
    expect(query(page), isNot(contains(AppRoutes.homeCookVersionParam)));
  });

  testWidgets('F22: a tap on a row while a cooking of the Fassung runs sends '
      'the id of the shown Fassung and the line', (tester) async {
    final page = await openRecipePage(
      tester,
      versions: [haehnchen()],
      runs: [runOf(haehnchenLines, versionId: 'v-haehnchen')],
      choose: 'v-haehnchen',
    );

    await tester.tap(find.byKey(key('recipe-ingredient-1')));
    await settlePage(tester);

    expect(Uri.parse(page.location).path, '/home/cook/$recipeId');
    expect(query(page)[AppRoutes.homeCookVersionParam], 'v-haehnchen');
    expect(query(page)[AppRoutes.homeCookLineParam], '1');
  });
}
