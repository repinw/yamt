// F3: the version button opens the menu "Fassung"; F5: choosing a Fassung
// shows it and changes nothing. "Wie letztes Mal" is not built yet.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

void main() {
  // The test font is one em wide per glyph; these rows need the real one.
  setUpAll(loadRealFonts);

  final button = find.byKey(key('recipe-version'));
  final values = find.byKey(key('recipe-values'));
  final original = find.byKey(key('recipe-version-original'));
  final haehnchenEntry = find.byKey(key('recipe-version-v-haehnchen'));
  final reisEntry = find.byKey(key('recipe-version-v-reis'));
  final firstDay = DateTime.utc(2026, 12, 20);
  final secondDay = DateTime.utc(2026, 12, 21);

  Future<PageApp> open(WidgetTester tester, {List<RecipeVersion>? versions}) =>
      openRecipePage(
        tester,
        versions:
            versions ??
            [haehnchen(createdAt: firstDay), reis(createdAt: secondDay)],
      );

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(button);
    await settlePage(tester);
  }

  testWidgets('F3: the sheet "Fassung" lists the Original, then the own '
      'Fassungen, the oldest first, each with name, line, and values', (
    tester,
  ) async {
    await open(tester);
    await openMenu(tester);

    expect(txt('Fassung'), findsOneWidget);
    expect(original, findsOneWidget);
    expect(haehnchenEntry, findsOneWidget);
    expect(reisEntry, findsOneWidget);
    expect(topOf(tester, original), lessThan(topOf(tester, haehnchenEntry)));
    expect(topOf(tester, haehnchenEntry), lessThan(topOf(tester, reisEntry)));

    expect(txt('Original', within: original), findsOneWidget);
    expect(txt('Für 4 Portionen', within: original), findsOneWidget);
    expect(textOf(original), contains('≈ 400 kcal F 10 g KH 20 g E 40 g'));
    expect(txt('Mit Hähnchenhack', within: haehnchenEntry), findsOneWidget);
    expect(
      txt(
        'Hähnchenhack statt Rinderhack · ohne Kümmel',
        within: haehnchenEntry,
      ),
      findsOneWidget,
    );
    expect(textOf(haehnchenEntry), contains('≈ 200 kcal F 5 g KH 10 g E 20 g'));
    expect(txt('Mit Reis', within: reisEntry), findsOneWidget);
    expect(txtHas('≈ 283 kcal', within: reisEntry), findsOneWidget);
  });

  testWidgets('F3: the order is by creation, not by name or id', (
    tester,
  ) async {
    await open(
      tester,
      versions: [
        haehnchen(createdAt: secondDay),
        reis(createdAt: firstDay),
      ],
    );
    await openMenu(tester);

    expect(topOf(tester, reisEntry), lessThan(topOf(tester, haehnchenEntry)));
  });

  testWidgets('F3: "Fassung löschen" stands at own Fassungen only', (
    tester,
  ) async {
    await open(tester);
    await openMenu(tester);

    expect(
      find.byKey(key('recipe-version-delete-v-haehnchen')),
      findsOneWidget,
    );
    expect(find.byKey(key('recipe-version-delete-v-reis')), findsOneWidget);
    expect(txt('Fassung löschen', within: original), findsNothing);
    expect(find.text('Fassung löschen'), findsNWidgets(2));
  });

  testWidgets('F3: with only the Original the menu still opens and lists '
      'only "Original"', (tester) async {
    await open(tester, versions: const []);
    await openMenu(tester);

    expect(txt('Fassung'), findsOneWidget);
    expect(original, findsOneWidget);
    expect(find.byKey(key('recipe-version-delete-v-haehnchen')), findsNothing);
    expect(find.text('Fassung löschen'), findsNothing);
  });

  testWidgets('F5: a tap on "Mit Hähnchenhack" closes the menu and shows it: '
      'button, difference line, rows, values, note, table', (tester) async {
    await open(tester);
    await openMenu(tester);

    await tester.tap(haehnchenEntry);
    await settlePage(tester);

    expect(txt('Fassung'), findsNothing);
    expect(txt('Mit Hähnchenhack', within: button), findsOneWidget);
    expect(
      txt(
        'Hähnchenhack statt Rinderhack · ohne Kümmel',
        within: find.byKey(key('recipe-difference')),
      ),
      findsOneWidget,
    );
    expect(
      txtHas('Hähnchenhack', within: find.byKey(key('recipe-ingredient-0'))),
      findsOneWidget,
    );
    expect(find.byKey(key('recipe-ingredient-4')), findsNothing);
    expect(textOf(values), '≈ 200 kcal F 5 g KH 10 g E 20 g');
    expect(txt('Brennwert', within: nutritionTable), findsOneWidget);
    expect(tableRows(tester)['Brennwert'], '≈ 200 kcal');
  });

  testWidgets('F5: choosing changes no stored thing: no write, no AI call', (
    tester,
  ) async {
    final page = await open(tester);
    final before = await tester.runAsync(page.app.store.raw);
    final original = page.app.templates.templates.single;
    await openMenu(tester);
    await tester.tap(haehnchenEntry);
    await settlePage(tester);

    expect(page.app.templates.templates.single, original);
    expect(page.app.templates.writeCount, 0);
    expectSameRaw((await tester.runAsync(page.app.store.raw))!, before!);
    expect(page.app.estimates.calls, 0);
    expect(page.app.assignments.calls, 0);
  });

  testWidgets('F5: choosing "Original" again shows the Original', (
    tester,
  ) async {
    await open(tester);
    await openMenu(tester);
    await tester.tap(haehnchenEntry);
    await settlePage(tester);
    await openMenu(tester);
    await tester.tap(original);
    await settlePage(tester);

    expect(txt('Original', within: button), findsOneWidget);
    expect(find.byKey(key('recipe-difference')), findsNothing);
    expect(textOf(values), '≈ 400 kcal F 10 g KH 20 g E 40 g');
  });

  testWidgets('F5: closing the menu without a tap keeps the shown Fassung', (
    tester,
  ) async {
    await open(tester);
    await openMenu(tester);
    await tester.tap(haehnchenEntry);
    await settlePage(tester);
    await openMenu(tester);

    await tester.tapAt(const Offset(200, 20));
    await settlePage(tester);

    expect(txt('Fassung'), findsNothing);
    expect(txt('Mit Hähnchenhack', within: button), findsOneWidget);
  });
}
