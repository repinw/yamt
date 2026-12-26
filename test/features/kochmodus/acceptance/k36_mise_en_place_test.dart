import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'line_menu_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> openMise(
    WidgetTester tester, {
    PreparedMeal? recipe,
    bool withGuide = true,
    Set<int> ignored = const {},
  }) {
    final used = recipe ?? kochenRecipe();
    return openKochen(
      tester,
      harness,
      used,
      kochenRun(
        used,
        step: CookRunStep.pots,
        pots: KochenPots.none,
        withGuide: withGuide,
        ignored: ignored,
      ),
    );
  }

  group('K36: "Mise en place"', () {
    testWidgets('K36: it reads "Mise en place" and its lead, and Bereitlegen '
        'is marked', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openMise(tester);

        expect(onMise, findsOneWidget);
        expect(
          find.text(
            'Mach es wie die Profis: Leg alles bereit und lies einmal durch, '
            'was kommt.',
          ),
          findsOneWidget,
        );
        expect(isMarked(tester, 'Bereitlegen'), isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K36: one tile per ingredient line, each once, in the order '
        'of the list', (tester) async {
      await openMise(tester, ignored: {kuemmel});

      // "1 Zwiebel" has one tile, although two steps use it.
      expect(allPrepTiles, findsNWidgets(kochenLines.length));
      // Reading order: top to bottom, and left to right in a row.
      var last = const Offset(-1, -1);
      for (var i = 0; i < kochenLines.length; i++) {
        final tile = prepTile(i);
        expect(tile, findsOneWidget, reason: kochenLines[i]);
        final at = tester.getTopLeft(tile);
        final after =
            at.dy > last.dy + 1 ||
            ((at.dy - last.dy).abs() <= 1 && at.dx > last.dx);
        expect(after, isTrue, reason: kochenLines[i]);
        last = at;
      }
    });

    testWidgets('K36: under "So geht’s" stand all seven steps, as in the '
        'recipe', (tester) async {
      await openMise(tester);

      expect(find.text('So geht’s'), findsOneWidget);
      var lastTop = tester.getTopLeft(find.text('So geht’s')).dy;
      for (final step in kochenSteps) {
        final text = find.textContaining(step, findRichText: true);
        expect(text, findsOneWidget, reason: step);
        final top = tester.getTopLeft(text).dy;
        expect(top, greaterThan(lastTop), reason: step);
        lastTop = top;
      }
    });

    testWidgets('K36, K80: a tap on the text of a tile opens the menu of '
        'that line, and "Menge ändern" opens "Wiegen" for it', (tester) async {
      await openMise(tester);
      expect(find.text('Wiegen'), findsNothing);

      await openLineMenuOnMise(tester, harness, 'line-2');
      expect(find.text('Wiegen'), findsNothing);
      await tapLineEntry(tester, harness, 'Menge ändern');

      expect(find.text('Wiegen'), findsOneWidget);
    });

    testWidgets('K79: a tap on the picture of a tile opens no sheet and no '
        'menu', (tester) async {
      await openMise(tester);

      await tester.tap(prepPicture(2));
      await harness.idle(tester);

      expect(find.byType(BottomSheet), findsNothing);
      expect(lineMenu, findsNothing);
    });

    testWidgets('K36: the tip line "Tipp auf eine Zutat …" does not stand on '
        '"Mise en place"', (tester) async {
      await openMise(tester);
      expect(onMise, findsOneWidget);
      expect(find.textContaining('Tipp auf eine Zutat'), findsNothing);
    });

    testWidgets('K36: the tip line stands on no step either (K85)', (
      tester,
    ) async {
      final recipe = kochenRecipe();
      await openKochen(tester, harness, recipe, kochenRun(recipe, at: 3));

      expect(find.textContaining('Tipp auf eine Zutat'), findsNothing);
    });

    testWidgets('K36: one main button "Alles liegt bereit" leads to '
        '"Worin kochst du?"', (tester) async {
      await openMise(tester);

      await tapText(tester, harness, 'Alles liegt bereit');

      expect(onUtensils, findsOneWidget);
    });

    testWidgets('K36: a recipe without instructions shows the tiles and no '
        '"So geht’s"', (tester) async {
      await openMise(tester, recipe: noStepsRecipe());

      expect(onMise, findsOneWidget);
      expect(allPrepTiles, findsNWidgets(kochenLines.length));
      expect(find.text('So geht’s'), findsNothing);
    });

    testWidgets('K36: with "Mit Anleitung" off it shows, with "So geht’s"', (
      tester,
    ) async {
      await openMise(tester, withGuide: false);

      expect(onMise, findsOneWidget);
      expect(allPrepTiles, findsNWidgets(kochenLines.length));
      expect(find.text('So geht’s'), findsOneWidget);
    });
  });
}
