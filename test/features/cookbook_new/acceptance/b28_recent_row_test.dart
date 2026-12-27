// B28: "Zuletzt gekocht" holds the ten recipes cooked last. The first table
// is driven through seeded last cookings; the second through the real chain
// of "Fertig" (PlanWorld.cook) where the harness can drive it.
//
// What each cooking path writes ("Frei kochen" with "Ins Kochbuch", the
// "Gekocht" page, a discarded run, "Anders teilen", the discarded meal LK8,
// "Fertig" without network, the refused write LK5, the unreadable record LK7)
// is proven by the LK tests in test/features/recipes/last_cook, and the row
// built from those records by domain/cookbook_recipe_order_test.dart. Not
// covered: a screen test that drives the Kochmodus pages themselves.
//
// Red for the right reason today: the page has no row of cards.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

DateTime _at(int day, [int hour = 12, int minute = 0]) =>
    DateTime.utc(2026, 12, day, hour, minute);

void main() {
  group('B28 which recipes the row holds', () {
    testWidgets('B28: 12 cooked recipes: the 10 cooked last, newest first; '
        'the other 2 only in the list', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          for (var i = 1; i <= 12; i++)
            listRecipe(
              'r$i',
              'Rezept ${i.toString().padLeft(2, '0')}',
              kcal: 300,
            ),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        for (var i = 1; i <= 12; i++)
          lastCookOf('r$i', cookedAt: _at(i), cookingId: 'c$i', kcal: 300),
      ]);
      await app.start(tester);

      expect(await app.cardIds(tester), [for (var i = 12; i >= 3; i--) 'r$i']);
      for (final id in ['r1', 'r2']) {
        expect(find.byKey(ListKeys.row(id)), findsOneWidget, reason: 'list');
      }
    });

    testWidgets('B28: the example of B41: Shakshuka, Ofengemüse (its version '
        'counts), Linsensuppe; not Koshari and not Overnight Oats', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('sha', 'Shakshuka', kcal: 324),
          listRecipe('lin', 'Linsensuppe', kcal: 466),
          listRecipe('kos', 'Koshari', kcal: 733),
          listRecipe('oat', 'Overnight Oats', kcal: 403),
          listRecipe('ofe', 'Ofengemüse', kcal: 290),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18, 40), kcal: 351),
        lastCookOf('lin', cookedAt: _at(10), kcal: 466),
        lastCookOf(
          'ofe',
          cookedAt: _at(22, 12, 15),
          versionId: 'scharf',
          kcal: 410,
        ),
      ]);
      await app.start(tester);

      expect(await app.cardIds(tester), ['sha', 'ofe', 'lin']);
    });

    testWidgets('B28: a version cooked last gives the card its values, one '
        'card for the recipe', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('lin', 'Linsensuppe', kcal: 466)],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('lin', cookedAt: _at(12), versionId: 'scharf', kcal: 410),
      ]);
      await app.start(tester);

      expect(await app.cardIds(tester), ['lin']);
      final values = valuesIn(
        tester,
        find.byKey(ListKeys.card('lin')),
        'the card of "Linsensuppe"',
      );
      expect(values.kcalText, '410 kcal', reason: 'the version, no "≈"');
    });

    testWidgets('B28: two recipes cooked at the same minute: both, A–Z '
        'among themselves', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('b', 'Brot', kcal: 300),
          listRecipe('a', 'Auflauf', kcal: 300),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('b', cookedAt: _at(22, 18, 40), kcal: 300),
        lastCookOf('a', cookedAt: _at(22, 18, 40), cookingId: 'c2', kcal: 300),
      ]);
      await app.start(tester);

      expect(await app.cardIds(tester), ['a', 'b']);
    });

    testWidgets('B28: a Vorlage never stands here', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('lin', 'Linsensuppe', kcal: 466),
          listVorlage('por', 'Porridge'),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('lin', cookedAt: _at(12), kcal: 466),
        lastCookOf('por', cookedAt: _at(13), kcal: 412),
      ]);
      await app.start(tester);

      expect(await app.cardIds(tester), ['lin']);
    });

    testWidgets('B28: nothing cooked: the empty line, no card', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('lin', 'Linsensuppe', kcal: 466)],
      );
      app.listOptions();
      await app.start(tester);

      expect(await app.cardIds(tester), isEmpty);
      expect(find.byKey(ListKeys.emptyLine), findsOneWidget);
    });
  });

  group('B28 what comes to exist while I use the app', () {
    Future<PlanWorld> world(WidgetTester tester) => PlanWorld.open(
      tester,
      recipes: [
        shakshuka(),
        listRecipe('linsen', 'Linsensuppe', kcal: 466),
        listRecipe('koshari', 'Koshari', kcal: 733),
      ],
    );

    testWidgets('B28: I cook a recipe to "Fertig": it comes first; I cook '
        'another: that one comes first', (tester) async {
      final w = await world(tester);
      await w.start(tester);
      expect(await w.app.cardIds(tester), isEmpty);

      await w.cook(tester);
      await w.start(tester);
      expect(await w.app.cardIds(tester), ['shakshuka']);

      await w.cook(tester, recipeId: 'linsen', name: 'Linsensuppe');
      await w.start(tester);
      expect(await w.app.cardIds(tester), ['linsen', 'shakshuka']);

      // Cooking the first again puts it first once, never twice.
      await w.cook(tester);
      await w.start(tester);
      expect(await w.app.cardIds(tester), ['shakshuka', 'linsen']);
    });

    testWidgets('B28: when a recipe comes first while I look at the end of '
        'the row, its card is in view at the start', (tester) async {
      final w = await PlanWorld.open(
        tester,
        recipes: [
          shakshuka(),
          for (var i = 1; i <= 6; i++)
            listRecipe('r$i', 'Rezept $i', kcal: 300),
        ],
        lastCooks: [
          for (var i = 1; i <= 6; i++)
            lastCookOf('r$i', cookedAt: _at(i), cookingId: 'c$i', kcal: 300),
        ],
      );
      await w.start(tester);
      // Look at the end of the row.
      await tester.drag(find.byKey(ListKeys.cards), const Offset(-3000, 0));
      await w.app.settle(tester);
      expect(
        tester.getRect(find.byKey(ListKeys.card('r6'))).left,
        lessThan(0),
        reason: 'the start of the row is out of view',
      );

      await w.cook(tester);

      final card = tester.getRect(find.byKey(ListKeys.card('shakshuka')));
      final screen =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(card.left, greaterThanOrEqualTo(0), reason: 'in view');
      expect(card.right, lessThanOrEqualTo(screen), reason: 'in view');
    });

    testWidgets('B28: a cooking of the household (another phone) shows on '
        'this one', (tester) async {
      final w = await world(tester);
      await w.start(tester);

      await w.cook(tester, recipeId: 'koshari', name: 'Koshari');
      await w.start(tester);

      expect(await w.app.cardIds(tester), ['koshari']);
    });

    testWidgets('B28: the cooked meal shared anew ("Anders teilen") or '
        'discarded from the Vorrat (LK8): no change of place', (tester) async {
      final w = await world(tester);
      final first = await w.cook(tester);
      await w.cook(tester, recipeId: 'linsen', name: 'Linsensuppe');
      await w.start(tester);
      expect(await w.app.cardIds(tester), ['linsen', 'shakshuka']);

      await w.reshare(tester, first.single, 2);
      expect(await w.app.cardIds(tester), ['linsen', 'shakshuka']);

      await w.discard(tester, first.single);
      expect(await w.app.cardIds(tester), ['linsen', 'shakshuka']);
    });

    testWidgets('B28: "Frei kochen" without "Ins Kochbuch": no change', (
      tester,
    ) async {
      final w = await world(tester);
      await w.cook(tester);
      await w.start(tester);

      await w.cook(tester, recipeId: null, name: 'Reispfanne');
      await w.start(tester);

      expect(await w.app.cardIds(tester), ['shakshuka']);
    });

    testWidgets('B28: a removed recipe: its card leaves, the next cooked one '
        'moves up; "Rückgängig" brings it back in its place', (tester) async {
      final w = await world(tester);
      await w.cook(tester);
      await w.cook(tester, recipeId: 'linsen', name: 'Linsensuppe');
      await w.start(tester);
      expect(await w.app.cardIds(tester), ['linsen', 'shakshuka']);

      await tester.longPress(find.byKey(ListKeys.card('linsen')));
      await w.app.settle(tester);
      await tester.tap(find.byKey(CookbookEntryInkWell.removeKey));
      await w.app.settle(tester);
      await w.app.tapText(tester, 'Entfernen');

      expect(await w.app.cardIds(tester), ['shakshuka']);

      await w.app.tapText(tester, 'Rückgängig');

      expect(await w.app.cardIds(tester), ['linsen', 'shakshuka']);
    });
  });
}
