// R3 (strip under the photo), R8 (the head: photo, strip, note, then version
// and portions in one row; the menu "⋯" with "Bearbeiten" and "Entfernen") and
// R9 and R10 (the heart and "Planen" beside "⋯", since #1043 joined the page
// on 2026-12-26; B17 is retired). Board 6 column A, user 2026-12-25.
//
// Keys the builder must give (named here, nothing else is assumed):
// - `recipe-hero`: the photo with the back button, the heart, "Planen", the
//   menu, and the title;
// - `recipe-favorite`, `recipe-plan`, `recipe-menu`;
// - the existing `recipe-values` (the strip), `recipe-values-note`,
//   `recipe-version`.
// What the heart and "Planen" do: r08_r10_head_buttons_test.dart.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart' show boldSpanIn;
import 'recipe_page_harness.dart';

const _name = 'Hack-Spitzkohl-Pfanne mit Reis';

void main() {
  // The test font is one em wide per glyph; the criteria are about the real
  // font.
  setUpAll(loadRealFonts);
  final hero = find.byKey(key('recipe-hero'));
  final strip = find.byKey(key('recipe-values'));
  final note = find.byKey(key('recipe-values-note'));
  final version = find.byKey(key('recipe-version'));
  final back = find.byTooltip('Zurück');

  group('R8 the head', () {
    testWidgets('R8: "Zurück" at the left and the menu "⋯" at the right of '
        'the photo, the title on it', (tester) async {
      await openRecipePage(tester);

      expect(hero, findsOneWidget);
      expect(back, findsOneWidget);
      expect(recipeMenu(), findsOneWidget);
      final photo = tester.getRect(hero);
      expect(photo.contains(tester.getCenter(back)), isTrue);
      expect(photo.contains(tester.getCenter(recipeMenu())), isTrue);
      expect(photo.contains(tester.getCenter(txt(_name))), isTrue);
      expect(
        tester.getCenter(back).dx,
        lessThan(tester.getCenter(recipeMenu()).dx),
      );
      expect(tester.getCenter(recipeMenu()).dx, greaterThan(200));
      expect(tester.getCenter(back).dx, lessThan(200));
    });

    testWidgets('R8: the menu holds "Bearbeiten" and "Entfernen", in this '
        'order', (tester) async {
      await openRecipePage(tester);
      expect(find.text('Bearbeiten'), findsNothing);
      expect(find.text('Entfernen'), findsNothing);

      await tester.tap(recipeMenu());
      await settlePage(tester);

      expect(find.text('Bearbeiten'), findsOneWidget);
      expect(find.text('Entfernen'), findsOneWidget);
      expect(
        topOf(tester, find.text('Bearbeiten')),
        lessThan(topOf(tester, find.text('Entfernen'))),
      );
    });

    testWidgets('R8: no pencil, no trash, no pale calendar on the photo', (
      tester,
    ) async {
      await openRecipePage(tester);

      expect(find.byIcon(Icons.edit_rounded), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      expect(find.byTooltip('Bearbeiten'), findsNothing);
      expect(find.byTooltip('Entfernen'), findsNothing);
    });

    testWidgets('R8: the top row from the left: "Zurück", then the heart, '
        '"Planen" and "⋯" at the right', (tester) async {
      await openRecipePage(tester);

      final heart = find.byKey(key('recipe-favorite'));
      final plan = find.byKey(key('recipe-plan'));
      for (final part in [heart, plan]) {
        expect(
          find.descendant(of: hero, matching: part),
          findsOneWidget,
          reason: 'on the photo',
        );
      }
      final xs = [
        for (final part in [back, heart, plan, recipeMenu()])
          tester.getCenter(part).dx,
      ];
      expect(xs, [...xs]..sort(), reason: 'left to right');
      expect(txt('Planen', within: plan), findsOneWidget, reason: 'its word');
      expect(tester.getCenter(heart).dx, greaterThan(200));
      expect(tester.getCenter(back).dx, lessThan(200));
    });

    testWidgets('R8: while a cooking runs the menu still holds "Bearbeiten", '
        'and "Entfernen" does nothing', (tester) async {
      await openRecipePage(tester, runs: [runOf(originalLines)]);

      await tester.tap(recipeMenu());
      await settlePage(tester);
      expect(find.text('Bearbeiten'), findsOneWidget);
      // D1: "Entfernen" stays off while the recipe is being cooked.
      if (find.text('Entfernen').evaluate().isNotEmpty) {
        await tester.tap(find.text('Entfernen'), warnIfMissed: false);
        await settlePage(tester);
      }
      expect(txtHas('entfernen?'), findsNothing);
    });
  });

  group('R3/R8 the strip', () {
    testWidgets('R3: the strip joins the bottom of the photo as one shape, '
        'the title stays on the photo, the note stands right under it', (
      tester,
    ) async {
      const url = 'https://example.test/foto.jpg';
      await openRecipePage(
        tester,
        recipes: [pageOriginal().copyWith(imageUrl: url)],
      );

      final photo = tester.getRect(hero);
      final bar = tester.getRect(strip);
      expect(bar.top, closeTo(photo.bottom, 1), reason: 'joined to the photo');
      expect(bar.left, closeTo(photo.left, 1));
      expect(bar.right, closeTo(photo.right, 1));
      expect(photo.contains(tester.getCenter(txt(_name))), isTrue);
      final shown = tester.getRect(note);
      expect(shown.top, greaterThanOrEqualTo(bar.bottom - 1));
      expect(shown.top - bar.bottom, lessThan(24));
      expect(textOf(strip), '≈ 400 kcal F 10 g KH 20 g E 40 g');
      expect(boldSpanIn(tester, strip), contains('400 kcal'));
    });

    testWidgets('R8: the head from the top: bar, title, strip, note, then '
        'the row of version and portions', (tester) async {
      // The example recipe has no photo: the strip stands at the top under
      // the bar, the title above it.
      await openRecipePage(tester);

      final order = [
        topOf(tester, back, what: 'back'),
        topOf(tester, txt(_name), what: 'title'),
        topOf(tester, strip, what: 'strip'),
        topOf(tester, note, what: 'note'),
        topOf(tester, version, what: 'version button'),
      ];
      expect(order, orderedEquals([...order]..sort()));
      expect(order.toSet(), hasLength(order.length));
      expect(
        tester.getBottomLeft(txt(_name)).dy,
        lessThanOrEqualTo(tester.getTopLeft(strip).dy + 1),
      );
    });

    testWidgets('R8: values still being estimated: the strip holds "Nährwerte '
        'werden geschätzt …", the head and what is below do not move when '
        'the values come', (tester) async {
      final app = await openHousehold(
        tester,
        recipes: [pageOriginal(hasEstimate: false)],
      );
      app.estimates.hold();
      await showPage(tester, app);
      final waiting = txt('Nährwerte werden geschätzt …');
      expect(waiting, findsOneWidget);
      expect(
        topOf(tester, waiting, what: 'waiting text'),
        lessThan(topOf(tester, version, what: 'version button')),
      );
      expect(
        topOf(tester, waiting, what: 'waiting text'),
        greaterThan(topOf(tester, txt(_name), what: 'title')),
      );
      final before = [
        tester.getTopLeft(version),
        tester.getTopLeft(find.byKey(key('recipe-ingredient-0'))),
      ];

      app.estimates.release();
      await settlePage(tester);

      expect(strip, findsOneWidget);
      expect(tester.getTopLeft(version), before[0]);
      expect(
        tester.getTopLeft(find.byKey(key('recipe-ingredient-0'))),
        before[1],
      );
    });

    testWidgets('R8: a long version name: the version button above, the '
        'stepper below it at the right, the name whole', (tester) async {
      await openRecipePage(
        tester,
        versions: [haehnchen(name: 'Mit Hähnchenhack und Chinakohl')],
        choose: 'v-haehnchen',
        width: 320,
      );

      final button = tester.getRect(version);
      final more = tester.getRect(find.byTooltip('Eine Portion mehr'));
      expect(
        txtHas('Mit Hähnchenhack und Chinakohl', within: version),
        findsOneWidget,
      );
      expectNothingCut(version);
      expect(button.bottom, lessThanOrEqualTo(more.top + 1));
      expect(more.right, greaterThan(160));
      expect(tester.takeException(), isNull);
    });

    testWidgets('R8: short version name: button and stepper share one row', (
      tester,
    ) async {
      await openRecipePage(tester);

      expect(
        (tester.getCenter(version).dy -
                tester.getCenter(find.byTooltip('Eine Portion mehr')).dy)
            .abs(),
        lessThan(24),
      );
    });
  });

  group('R8 large text at 320 wide', () {
    double lineTop(WidgetTester tester, String group) {
      final pattern = RegExp(
        RegExp.escape(group).replaceAll(' ', r'[ \u00a0\u202f]'),
      );
      for (final element
          in find
              .descendant(of: strip, matching: find.byType(RichText))
              .evaluate()) {
        final render = element.renderObject;
        if (render is! RenderParagraph) continue;
        final match = pattern.firstMatch(render.text.toPlainText());
        if (match == null) continue;
        final boxes = render.getBoxesForSelection(
          TextSelection(baseOffset: match.start, extentOffset: match.end),
        );
        expect(
          boxes.map((box) => box.top.round()).toSet(),
          hasLength(1),
          reason: '"$group" breaks over lines.',
        );
        return boxes.first.top;
      }
      fail('No "$group" in the strip.');
    }

    for (final scale in [1.3, 2.0]) {
      testWidgets('R8: at $scale the strip wraps: kcal first, then F, KH, '
          'E; no value cut, no number apart from its unit', (tester) async {
        await openRecipePage(tester, width: 320, textScale: scale);

        final kcal = lineTop(tester, '≈ 400 kcal');
        final fat = lineTop(tester, 'F 10 g');
        final carbs = lineTop(tester, 'KH 20 g');
        final protein = lineTop(tester, 'E 40 g');
        expect(kcal, lessThan(fat));
        expect(fat, lessThanOrEqualTo(carbs));
        expect(carbs, lessThanOrEqualTo(protein));
        if (scale == 1.3) {
          // Two lines: F, KH, E share the second.
          expect({fat.round(), carbs.round(), protein.round()}, hasLength(1));
        }
        expectNothingCut(strip);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
