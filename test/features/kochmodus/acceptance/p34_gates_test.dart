// P34, P41: more cases without a card, one card for two pots, a run of app
// version 3.11.1, and a name that someone took while the sheet was open.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'p33_harness.dart';
import 'version_cooking_harness.dart' show cookVersion;

/// "Großer Topf" as a cooking pot.
const _bigPot = CookPot(
  id: 'topf',
  name: 'Großer Topf',
  emptyWeight: 1586,
  imageStoragePath: null,
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> cooked(
    WidgetTester tester,
    CookRun run, {
    bool recipeDeleted = false,
  }) async {
    await openEnd(tester, harness, run, recipeDeleted: recipeDeleted);
    await finishCooking(tester, harness);
  }

  testWidgets('P34: the recipe was deleted while the cooking ran: never a '
      'card', (tester) async {
    await cooked(tester, changedRun(), recipeDeleted: true);

    expect(cardTitle, findsNothing);
    expect(find.byKey(versionCardKey), findsNothing);
  });

  testWidgets('P34: started with "Wie letztes Mal", and no last cooking is '
      'there any more: no card', (tester) async {
    await cooked(
      tester,
      endRun(
        versionId: lastCookVersionId,
        change: (run) => run.weigh(lineId(hack), 400),
      ),
    );

    expect(cardTitle, findsNothing);
  });

  testWidgets('P34: a run of app version 3.11.1 (no Fassung, no new fields) '
      'finished here: the card says "ohne Kümmel"', (tester) async {
    final run = CookRun.fromJson(changedRun().toJson());
    expect(run.versionId, isNull);

    await cooked(tester, run);

    expect(inCard('Hack 400 statt 500 g · ohne Kümmel'), findsOneWidget);
  });

  testWidgets('P34: two pots, two meals: one card for the whole cooking', (
    tester,
  ) async {
    final run = changedRun().copyWith(
      pots: CookPotsChosen(pots: const [pan, _bigPot], inCans: false),
    );
    final twoPots = run
        .setPot(lineId(reis), 'topf')
        .setPot(lineId(soja), 'topf')
        .copyWith(
          meals: [
            ...run.meals,
            const CookMealDraft(
              potId: 'topf',
              name: 'Beilage',
              count: 2,
              inPieces: false,
              grossWeight: 1586 + 500,
            ),
          ],
        );

    await cooked(tester, twoPots);

    expect(cardTitle, findsOneWidget);
    expect(inCard('Hack 400 statt 500 g · ohne Kümmel'), findsOneWidget);
  });

  testWidgets('P41: another member took "Fassung 1" while the sheet was '
      'open: "Als neue Fassung" saves nothing and says so', (tester) async {
    await cooked(tester, changedRun());
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    await tester.runAsync(
      () =>
          versionsOf(harness)
              .save(cookVersion(id: 'v-other', name: 'Fassung 1')),
    );

    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));

    expect(
      find.descendant(
        of: find.byKey(saveSheetKey),
        matching: find.text('Diesen Namen hat schon eine Fassung.'),
      ),
      findsOneWidget,
    );
    expect(await storedVersions(tester, harness), hasLength(1));
  });
}
