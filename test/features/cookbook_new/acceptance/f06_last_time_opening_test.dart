// F6: the page opens with the Fassung of the last cooking, one test per row
// of the table; the last cookings are stored as the household keeps them.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  final earlier = DateTime.utc(2026, 12, 20, 12);

  Future<void> expectOpens(
    WidgetTester tester,
    String name, {
    List<RecipeLastCook> lastCooks = const [],
    List<RecipeVersion> versions = const [],
    List<CookRun> runs = const [],
  }) async {
    await openLastTimePage(
      tester,
      lastCooks: lastCooks,
      versions: versions,
      runs: runs,
    );
    expect(txtHas(name, within: button), findsOneWidget);
  }

  testWidgets('F6: never cooked: "Original"', (tester) async {
    await expectOpens(tester, 'Original');
  });

  testWidgets('F6: the last cooking started with the Original: "Original"', (
    tester,
  ) async {
    await expectOpens(
      tester,
      'Original',
      lastCooks: [lastCook()],
      versions: [haehnchen()],
    );
  });

  testWidgets('F6: the last cooking started with "Mit Hähnchenhack" (also '
      'when another member cooked it): "Mit Hähnchenhack"', (tester) async {
    await expectOpens(
      tester,
      'Mit Hähnchenhack',
      lastCooks: [
        lastCook(at: earlier),
        lastCook(versionId: 'v-haehnchen'),
      ],
      versions: [haehnchen()],
    );
  });

  testWidgets('F6: the last cooking started with "Wie letztes Mal": '
      '"Wie letztes Mal · 22. Dez."', (tester) async {
    await expectOpens(
      tester,
      'Wie letztes Mal · 22. Dez.',
      lastCooks: [
        lastCook(at: earlier),
        sixCook(),
      ],
      versions: [haehnchen()],
    );
  });

  testWidgets('F6: the Original was cooked, "Mit Hähnchenhack" chosen but not '
      'cooked, the page left: "Original"', (tester) async {
    final page = await openLastTimePage(
      tester,
      lastCooks: [lastCook()],
      versions: [haehnchen()],
      choose: 'v-haehnchen',
      keepDraft: false,
    );
    expect(txtHas('Mit Hähnchenhack', within: button), findsOneWidget);

    await reopen(tester, page);

    expect(txtHas('Original', within: button), findsOneWidget);
    expect(txtHas('Mit Hähnchenhack', within: button), findsNothing);
  });

  testWidgets('F6: the Original cooked and kept as "Fassung 2": the page '
      'opens with "Original", the Fassung that cooking started with', (
    tester,
  ) async {
    await expectOpens(
      tester,
      'Original',
      lastCooks: [lastCook()],
      versions: [haehnchen(name: 'Fassung 2')],
    );
  });

  testWidgets('F6: the last cooking started with a Fassung that is deleted '
      'now: "Original", and "Wie letztes Mal" is in the menu (F13)', (
    tester,
  ) async {
    await openLastTimePage(tester, lastCooks: [lastCook(versionId: 'v-gone')]);

    expect(txtHas('Original', within: button), findsOneWidget);
    await openMenu(tester);
    expect(lastEntry, findsOneWidget);
    expect(
      txtHas('Wie letztes Mal · 22. Dez.', within: lastEntry),
      findsOneWidget,
    );
  });

  testWidgets("F6: a cooking runs: the page shows the cooking's Fassung, "
      'whatever was cooked last', (tester) async {
    await expectOpens(
      tester,
      'Mit Hähnchenhack',
      lastCooks: [lastCook()],
      versions: [haehnchen()],
      runs: [runOf(haehnchenLines, versionId: 'v-haehnchen')],
    );
  });

  testWidgets('F6: a cooking in app 3.11.1 records nothing: the page opens as '
      'before that cooking', (tester) async {
    await expectOpens(
      tester,
      'Mit Hähnchenhack',
      lastCooks: [lastCook(versionId: 'v-haehnchen', at: earlier)],
      versions: [haehnchen()],
    );
  });
}
