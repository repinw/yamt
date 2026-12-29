// K78: the tiles stand in equal-width columns, the pictures of one column
// exactly below each other whatever the length of the names; the state table
// of "Bereitlegen" and of a step; the tiles of a step carry no circle, no tick
// and no "›".
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ClipOval, Icons;
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_lines.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'line_menu_harness.dart';
import 'prep_tiles_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // Text size and the number of columns it gives (K78).
  final columns = {1.0: 3, 1.3: 3, 1.5: 2, 2.0: 2};

  for (final width in [360.0, 411.0]) {
    for (final MapEntry(key: scale, value: count) in columns.entries) {
      testWidgets('K78: at $width wide and text size $scale: $count columns, '
          'the pictures of a column in line, equal tiles, no overflow', (
        tester,
      ) async {
        await openPrep(tester, harness, width: width, textScale: scale);

        expect(tester.takeException(), isNull);
        expect(allPrepTiles, findsNWidgets(prepLines.length));
        final lefts = {
          for (var i = 0; i < prepLines.length; i++)
            tester.getTopLeft(prepPicture(i)).dx.toStringAsFixed(1),
        };
        expect(
          lefts,
          hasLength(count),
          reason:
              'every picture of a column has the same left edge: $lefts '
              'for $count columns',
        );
        final widths = {
          for (var i = 0; i < prepLines.length; i++)
            tester.getSize(prepTile(i)).width.toStringAsFixed(1),
        };
        expect(widths, hasLength(1), reason: 'equal columns: $widths');
        for (var i = 0; i < prepLines.length; i++) {
          expect(
            tester.getRect(prepTile(i)).right,
            lessThanOrEqualTo(width),
            reason: 'tile $i stays on the screen',
          );
        }
      });
    }
  }

  // Real long names of recipes (K78, K83).
  const longLines = [
    '300 g Hähnchenbrustfilet',
    '2 Frühlingszwiebeln (in Ringen)',
    '1 Paprikaschote(n)',
    '1 Stange/n Lauch',
    '500 g Rinderhackfleisch',
    '250 g Hörnchennudeln',
  ];
  const longFoods = [
    'Hähnchenbrustfilet',
    'Frühlingszwiebeln',
    'Paprikaschote',
    'Lauch',
    'Rinderhackfleisch',
    'Hörnchennudeln',
  ];
  for (final width in [360.0, 411.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('K78: long names at $width wide, text size $scale: no '
          'overflow, pictures of a column in line, every word on one line '
          'inside its tile', (tester) async {
        await openPrep(
          tester,
          harness,
          lines: longLines,
          foods: longFoods,
          width: width,
          textScale: scale,
        );

        expect(tester.takeException(), isNull);
        final lefts = {
          for (var i = 0; i < longLines.length; i++)
            tester.getTopLeft(prepPicture(i)).dx.toStringAsFixed(1),
        };
        expect(lefts, hasLength(columns[scale]));
        for (final (i, word) in [
          (0, 'Hähnchenbrustfilet'),
          (1, 'Frühlingszwiebeln'),
          (4, 'Rinderhackfleisch'),
          (5, 'Hörnchennudeln'),
        ]) {
          final name = find.descendant(
            of: prepTile(i),
            matching: find.text(word),
          );
          expect(name, findsOneWidget, reason: word);
          expect(linesOf(tester.renderObject<RenderParagraph>(name)), 1);
          final tile = tester.getRect(prepTile(i));
          final box = tester.getRect(name);
          expect(box.left, greaterThanOrEqualTo(tile.left - 0.5));
          expect(box.right, lessThanOrEqualTo(tile.right + 0.5));
        }
      });
    }
  }

  testWidgets('K78: "Rinderhackfleisch" at text size 2.0 stays one word on '
      'one line inside its column; the pictures stay in line', (tester) async {
    await openPrep(tester, harness, width: 360, textScale: 2);

    final name = find.descendant(
      of: prepTile(0),
      matching: find.text('Rinderhackfleisch'),
    );
    expect(name, findsOneWidget, reason: 'the word is whole');
    final box = tester.renderObject<RenderParagraph>(name);
    expect(linesOf(box), 1, reason: 'never broken');
    final tile = tester.getRect(prepTile(0));
    final word = tester.getRect(name);
    expect(word.left, greaterThanOrEqualTo(tile.left - 0.5));
    expect(word.right, lessThanOrEqualTo(tile.right + 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('K78: top to bottom: amount, name, the bracket, then the state', (
    tester,
  ) async {
    await openPrep(tester, harness);

    double top(Finder finder) => tester.getTopLeft(finder).dy;
    Finder in_(int i, String text) =>
        find.descendant(of: prepTile(i), matching: textExactly(text));
    Finder amountIn(int i, String text) =>
        find.descendant(of: prepTile(i), matching: textExactly(text));
    expect(
      top(amountIn(0, '400 g')),
      lessThan(top(in_(0, 'Rinderhackfleisch'))),
    );
    expect(
      top(in_(0, 'Rinderhackfleisch')),
      lessThan(top(in_(0, 'statt 500 g'))),
    );
    expect(
      top(amountIn(4, '300 g')),
      lessThan(top(in_(4, 'Paprikaschote(n), rote'))),
    );
    expect(
      top(in_(4, 'Paprikaschote(n), rote')),
      lessThan(top(in_(4, 'klein gewürfelt'))),
    );
  });

  // The state table: (line, text on "Bereitlegen", text at a step). `null`:
  // no state under the name. Changed 2026-12-26 (P43): "nicht gewogen" stands
  // on "Bereitlegen" too, and no line starts answered.
  final table = <(int, String, String?, String?)>[
    (0, 'a changed amount', 'statt 500 g', 'statt 500 g'),
    (6, 'an estimate', '≈ 20 ml', '≈ 20 ml'),
    (10, 'no estimate', 'Gewicht fehlt', 'Gewicht fehlt'),
    (9, 'a line left out', 'weggelassen', 'weggelassen'),
    (
      8,
      '"Salz und Pfeffer" on "Nicht wiegen"',
      'nicht gewogen',
      'nicht gewogen',
    ),
    (7, '"Nicht wiegen" (P43)', 'nicht gewogen', 'nicht gewogen'),
  ];
  for (final (line, what, prep, step) in table) {
    testWidgets('K78: $what: "${prep ?? 'nothing'}" on "Bereitlegen"', (
      tester,
    ) async {
      await openPrep(tester, harness);

      final text = joined(tester, prepTile(line));
      if (prep != null) {
        expect(text, contains(prep));
      } else {
        // An open line says no state: nothing that was answered.
        expect(text, isNot(contains('zählt nicht mit')));
        expect(text, isNot(contains('nicht gewogen')));
        expect(text, isNot(contains('weggelassen')));
      }
      if (line == 6) expect(text, contains('wiegen'));
    });

    testWidgets('K78: $what: "${step ?? 'nothing'}" at a step', (tester) async {
      await openPrep(tester, harness, mise: false);

      final tile = find.byKey(KochmodusStepTiles.tileKey('line-$line'));
      final text = joined(tester, tile);
      if (step != null) {
        expect(text, contains(step));
      } else {
        expect(text, isNot(contains('zählt nicht mit')));
        expect(text, isNot(contains('nicht gewogen')));
        expect(text, isNot(contains('weggelassen')));
      }
      if (line == 6) expect(text, contains('wiegen'));
    });
  }

  testWidgets('K78: the picture on "Bereitlegen" is round, without the '
      'square frame of the item picture inside the ring', (tester) async {
    await openPrep(tester, harness);

    for (var i = 0; i < prepLines.length; i++) {
      final framed = find.descendant(
        of: prepPicture(i),
        matching: find.byWidgetPredicate(
          (widget) => widget is AppImageSurface && !widget.fillsFrame,
          description: 'a framed AppImageSurface',
        ),
      );
      expect(framed, findsNothing, reason: 'line $i has no frame in its ring');
      expect(
        find.descendant(of: prepPicture(i), matching: find.byType(ClipOval)),
        findsWidgets,
        reason: 'the picture of line $i is cut round',
      );
    }
  });

  testWidgets('K78: a row under "Zutaten" keeps the frame of its picture', (
    tester,
  ) async {
    await openPrep(tester, harness, mise: false);
    await tapText(tester, harness, 'Zutaten');

    expect(
      find.descendant(
        of: find.byType(KochmodusStepLines),
        matching: find.byWidgetPredicate(
          (widget) => widget is AppImageSurface && !widget.fillsFrame,
          description: 'a framed AppImageSurface',
        ),
      ),
      findsWidgets,
    );
  });

  testWidgets('K78: a tile at a step has no circle, no tick and no "›", and a '
      'tap anywhere on it opens "Wiegen" at once', (tester) async {
    await openPrep(tester, harness, mise: false);

    for (var i = 0; i < prepLines.length; i++) {
      expect(prepPicture(i), findsNothing, reason: 'no circle at line $i');
    }
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    await tester.tap(find.byKey(KochmodusStepTiles.tileKey('line-1')));
    await harness.idle(tester);

    expect(find.text('Wiegen'), findsOneWidget);
  });

  for (final mise in [true, false]) {
    testWidgets('P47: the tiles ${mise ? 'on "Bereitlegen"' : 'of a step'} '
        'have no kcal bar', (tester) async {
      await openPrep(tester, harness, mise: mise);

      expect(
        mise ? prepTile(0) : find.byKey(KochmodusStepTiles.tileKey('line-0')),
        findsOneWidget,
      );
      expect(kcalBarsIn(), findsNothing);
    });
  }
}
