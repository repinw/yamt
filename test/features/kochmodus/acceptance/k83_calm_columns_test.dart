// K83 (Look): at 411 wide, text size 1.0, "Bereitlegen" with the six lines of
// the example shows three calm columns: the pictures of a column in line to
// the pixel, every name whole, no "…", the "›" not pushing the text out.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'line_menu_harness.dart';
import 'prep_tiles_harness.dart';
import 'recipe_step_acceptance_harness.dart' show textOf;

void main() {
  late KochmodusCookingHarness harness;

  // The real font: the glyph widths of the test font hide a name that is too
  // wide for its column.
  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(WidgetTester tester) => openPrep(
    tester,
    harness,
    lines: lookLines,
    foods: const [
      'Rinderhackfleisch',
      'Hörnchennudeln',
      'Lauch',
      'Paprikaschote',
      'Salz',
      'Crème fraîche',
    ],
  );

  testWidgets('K83: three columns, the pictures of a column in line to the '
      'pixel', (tester) async {
    await open(tester);

    expect(tester.takeException(), isNull);
    final lefts = [
      for (var i = 0; i < lookLines.length; i++)
        tester.getTopLeft(prepPicture(i)).dx,
    ];
    // Three columns, two rows: line i and line i + 3 stand in one column.
    for (var i = 0; i < 3; i++) {
      expect(lefts[i], lefts[i + 3], reason: 'the pictures of column $i');
    }
    expect({for (final left in lefts) left.toStringAsFixed(2)}, hasLength(3));
  });

  testWidgets('K83: no name is cut, none ends in "…", every text stays inside '
      'its tile', (tester) async {
    await open(tester);

    for (var i = 0; i < lookLines.length; i++) {
      final tile = tester.getRect(prepTile(i));
      for (final text in tester.widgetList<Text>(
        find.descendant(of: prepTile(i), matching: find.byType(Text)),
      )) {
        expect(textOf(text), isNot(contains('…')));
        expect(text.overflow, isNot(TextOverflow.ellipsis));
        final each = find.byWidget(text);
        expect(
          tester.renderObject<RenderParagraph>(each).didExceedMaxLines,
          isFalse,
          reason: '"${textOf(text)}" of line $i is cut',
        );
        final rect = tester.getRect(each);
        expect(rect.left, greaterThanOrEqualTo(tile.left - 0.5));
        expect(rect.right, lessThanOrEqualTo(tile.right + 0.5));
      }
    }
  });

  testWidgets('K83: "Rinderhackfleisch" and "Hörnchennudeln" each on one line '
      'inside their column', (tester) async {
    await open(tester);

    for (final (line, word) in [
      (0, 'Rinderhackfleisch'),
      (1, 'Hörnchennudeln'),
    ]) {
      final name = find.descendant(
        of: prepTile(line),
        matching: find.text(word),
      );
      expect(name, findsOneWidget, reason: word);
      expect(
        linesOf(tester.renderObject<RenderParagraph>(name)),
        1,
        reason: '"$word" never breaks',
      );
      final tile = tester.getRect(prepTile(line));
      final box = tester.getRect(name);
      expect(box.left, greaterThanOrEqualTo(tile.left - 0.5), reason: word);
      expect(box.right, lessThanOrEqualTo(tile.right + 0.5), reason: word);
    }
  });

  testWidgets('K83: the "›" stands after the text and keeps the text in its '
      'column; no circle reaches the next column', (tester) async {
    await open(tester);

    for (var i = 0; i < lookLines.length; i++) {
      final tile = tester.getRect(prepTile(i));
      final text = tester.getRect(prepText(i));
      expect(text.left, greaterThanOrEqualTo(tile.left - 0.5));
      expect(text.right, lessThanOrEqualTo(tile.right + 0.5));
      final picture = tester.getRect(prepPicture(i));
      expect(picture.right, lessThanOrEqualTo(tile.right + 0.5));
      expect(picture.left, greaterThanOrEqualTo(tile.left - 0.5));
    }
  });
}
