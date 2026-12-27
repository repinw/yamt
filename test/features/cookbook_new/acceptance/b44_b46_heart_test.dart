// B44, B45, B46: the heart. A favourite shows a filled heart in its row and
// stays in its place; a tap marks and unmarks at once in the row (the heart
// on the recipe page waits for the new head of that page); a favourite
// holds for the whole household. The mark is the stored `pinned` of the
// recipe, so a recipe "pinned before this change" is seeded with
// `pinned: true`.
//
// Red for the right reason today: no row has a heart, the page has no heart
// in the top bar, "⋮" still offers "Anpinnen", and pinned recipes still stand
// on top of the list.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

DateTime _day(int month, int day) => DateTime.utc(2026, month, day, 12);

const _names = {
  'ofe': 'Ofengemüse',
  'lin': 'Linsensuppe',
  'oat': 'Overnight Oats',
  'han': 'Hähnchen-Spaghetti',
  'sha': 'Shakshuka',
};

Future<CookbookAcceptance> _household(
  WidgetTester tester, {
  Set<String> favourites = const {},
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe(
        'ofe',
        'Ofengemüse',
        kcal: 290,
        added: _day(10, 1),
        pinned: favourites.contains('ofe'),
      ),
      listRecipe(
        'lin',
        'Linsensuppe',
        kcal: 466,
        added: _day(12, 1),
        pinned: favourites.contains('lin'),
      ),
      listRecipe(
        'oat',
        'Overnight Oats',
        kcal: 403,
        added: _day(11, 15),
        pinned: favourites.contains('oat'),
      ),
      listRecipe(
        'han',
        'Hähnchen-Spaghetti',
        kcal: 520,
        added: _day(12, 5),
        pinned: favourites.contains('han'),
      ),
      listRecipe(
        'sha',
        'Shakshuka',
        kcal: 324,
        added: _day(11, 1),
        pinned: favourites.contains('sha'),
      ),
    ],
  );
  app.listOptions();
  await app.seedLastCooks(tester, [
    lastCookOf('sha', cookedAt: _day(12, 22), kcal: 351),
    lastCookOf('lin', cookedAt: _day(12, 10), kcal: 466),
    lastCookOf('ofe', cookedAt: _day(12, 15), kcal: 290),
  ]);
  return app;
}

Future<void> _openFavourites(WidgetTester tester, CookbookAcceptance app) =>
    app.chooseRow(tester, CardRow.favourites);

void main() {
  testWidgets('B44: every row has a heart, filled for the favourites; they '
      'stand in their place of every order; no pin, no heading', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _household(tester, favourites: {'han', 'oat'});
    await app.start(tester);

    // Favourites do not stand on top; the orders of B41 and B42 hold.
    final expected = {
      SortOrder.recentCook: ['sha', 'ofe', 'lin', 'han', 'oat'],
      SortOrder.newest: ['han', 'lin', 'oat', 'sha', 'ofe'],
      SortOrder.name: ['han', 'lin', 'ofe', 'oat', 'sha'],
      SortOrder.kcal: ['ofe', 'sha', 'oat', 'lin', 'han'],
    };
    for (final order in SortOrder.values) {
      await app.chooseOrder(tester, order);
      expect(
        app.rowIds(tester, _names.keys),
        expected[order],
        reason: 'order "${order.label}"',
      );
      for (final id in _names.keys) {
        expect(
          app.heartIsOn(tester, ListKeys.rowHeart(id)),
          id == 'han' || id == 'oat',
          reason: 'the heart of "${_names[id]}" in "${order.label}"',
        );
        final heart = find.byKey(ListKeys.rowHeart(id));
        expect(
          tester.getCenter(heart).dx,
          greaterThan(tester.getCenter(find.byKey(ListKeys.row(id))).dx),
          reason: 'the heart stands at the right end of its row',
        );
        expect(
          find.byKey(ValueKey<String>('cookbook-recipe-pin-$id')),
          findsNothing,
          reason: 'no pin',
        );
      }
      expect(find.text('Angepinnt'), findsNothing, reason: 'no heading');
    }
    expect(
      find.text('Favoriten'),
      findsOneWidget,
      reason: 'only the switch button; no heading "Favoriten" in the list',
    );
    handle.dispose();
  });

  testWidgets('B44: a recipe pinned before this change is a favourite with a '
      'card under "Favoriten"', (tester) async {
    final app = await _household(tester, favourites: {'lin'});
    await app.start(tester);

    await _openFavourites(tester, app);

    expect(await app.cardIds(tester), ['lin']);
  });

  group('B45 the heart marks and unmarks at once', () {
    testWidgets('B45: the heart of a row marks and unmarks; the card joins '
        'and leaves "Favoriten"; nothing else shows or moves', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _household(tester);
      await app.start(tester);
      final inPlace = app.rowNames(tester, _names);
      final before = app.saved('Overnight Oats')!;

      await app.tapRowHeart(tester, 'oat');

      expect(app.heartIsOn(tester, ListKeys.rowHeart('oat')), isTrue);
      expect(app.rowNames(tester, _names), inPlace, reason: 'row stays');
      expect(find.byType(SnackBar), findsNothing, reason: 'no message');
      expect(find.byType(BottomSheet), findsNothing, reason: 'no sheet');
      expect(find.byType(Dialog), findsNothing, reason: 'no question');
      expect(find.byKey(ListKeys.row('oat')), findsOneWidget, reason: 'list');
      await _openFavourites(tester, app);
      expect(await app.cardIds(tester), ['oat']);
      final after = app.saved('Overnight Oats')!;
      expect(after.name, before.name);
      expect(after.recipeIngredients, before.recipeIngredients);
      expect(after.imageUrl, before.imageUrl);
      expect(after.recipeEstimate, before.recipeEstimate);

      await app.tapRowHeart(tester, 'oat');

      expect(app.heartIsOn(tester, ListKeys.rowHeart('oat')), isFalse);
      expect(await app.cardIds(tester), isEmpty);
      expect(app.rowNames(tester, _names), inPlace);
      handle.dispose();
    });

    testWidgets('B45: the tap on the heart does not open the recipe page', (
      tester,
    ) async {
      final app = await _household(tester);
      await app.start(tester);

      await app.tapRowHeart(tester, 'oat');

      expect(find.byTooltip('Mehr'), findsNothing, reason: 'still the list');
    });

    testWidgets('B45: the heart marks the recipe and nothing else of it', (
      tester,
    ) async {
      final app = await _household(tester);
      await app.start(tester);
      final before = app.saved('Overnight Oats')!;

      await app.tapRowHeart(tester, 'oat');

      final after = app.saved('Overnight Oats')!;
      expect(after.isPinned, isTrue);
      expect(after.name, before.name);
      expect(after.recipeIngredients, before.recipeIngredients);
      expect(after.imageUrl, before.imageUrl);
      expect(after.recipeEstimate, before.recipeEstimate);
      expect(after.totalPortions, before.totalPortions);
    });

    // B45 "editing the recipe, saving a version" keep the mark: proven by
    // application/recipe_draft_service_pin_test.dart (edit) and
    // acceptance/f10_save_as_version_test.dart (the recipe is written
    // unchanged when a version is saved).
    testWidgets('B45: removing the recipe and "Rückgängig" keep the mark', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final app = await _household(tester, favourites: {'lin'});
      await app.start(tester);

      await tester.longPress(find.byKey(ListKeys.row('lin')));
      await app.settle(tester);
      await app.tapText(tester, 'Entfernen');
      await app.tapText(tester, 'Entfernen');
      expect(find.byKey(ListKeys.row('lin')), findsNothing);
      await app.tapText(tester, 'Rückgängig');

      expect(app.heartIsOn(tester, ListKeys.rowHeart('lin')), isTrue);
      await _openFavourites(tester, app);
      expect(await app.cardIds(tester), ['lin']);
      handle.dispose();
    });

    testWidgets('B45: cooking the recipe keeps the mark', (tester) async {
      final handle = tester.ensureSemantics();
      final world = await PlanWorld.open(
        tester,
        recipes: [
          listRecipe('shakshuka', 'Shakshuka', kcal: 324, pinned: true),
        ],
      );
      await world.start(tester);

      await world.cook(tester);
      await world.start(tester);

      expect(
        world.app.heartIsOn(tester, ListKeys.rowHeart('shakshuka')),
        isTrue,
      );
      await _openFavourites(tester, world.app);
      expect(await world.app.cardIds(tester), ['shakshuka']);
      handle.dispose();
    });

    testWidgets('B45: a mark the server refuses goes back, with the message '
        '"Wir konnten den Favoriten nicht speichern. Versuch es noch '
        'einmal."', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _household(tester);
      await app.start(tester);
      app.templates.failWrites = true;

      await app.tapRowHeart(tester, 'oat');

      expect(app.heartIsOn(tester, ListKeys.rowHeart('oat')), isFalse);
      expect(
        find.text(
          'Wir konnten den Favoriten nicht speichern. Versuch es noch einmal.',
        ),
        findsOneWidget,
      );
      expect(app.saved('Overnight Oats')!.isPinned, isFalse);
      handle.dispose();
    });
  });

  testWidgets('B46: a favourite holds for the whole household, and so does '
      'unmarking it', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _household(tester);
    await app.start(tester);
    await app.tapRowHeart(tester, 'lin');

    await app.startOnPhone(tester, MemoryAppPreferences());

    expect(app.heartIsOn(tester, ListKeys.rowHeart('lin')), isTrue);
    await _openFavourites(tester, app);
    expect(await app.cardIds(tester), ['lin']);
    await app.tapRowHeart(tester, 'lin');

    await app.startOnPhone(tester, MemoryAppPreferences());

    expect(app.heartIsOn(tester, ListKeys.rowHeart('lin')), isFalse);
    await _openFavourites(tester, app);
    expect(await app.cardIds(tester), isEmpty);
    handle.dispose();
  });
}
