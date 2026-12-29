// Support of the acceptance tests of the hit row "Zeile K2" (#940, K85 to
// K87): where the picture, the kcal bar, the name, the stock text, F, KH, E,
// the amount and the plus stand. Everything is read from what the user sees:
// the places of the texts on the screen. The only key is the one that lies on
// the kcal bar (`lib/core/widgets/app_kcal_picture.dart`, `barKey`).
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'r3_rows_helpers.dart';

/// The key on the kcal bar of `AppKcalPicture`.
const kcalBarKey = Key('app_kcal_picture_bar');

/// The kcal bar inside [row].
Finder kcalBar(Finder row) =>
    find.descendant(of: row, matching: find.byKey(kcalBarKey));

/// The place of the kcal bar of [row]; fails when it has none.
Rect barRect(WidgetTester tester, Finder row) {
  expect(kcalBar(row), findsOneWidget, reason: 'the row has a kcal bar (K85)');
  return tester.getRect(kcalBar(row));
}

/// A piece of text on the screen.
typedef Placed = ({String text, Rect rect, RenderParagraph paragraph});

/// Every paragraph inside [row], with its place on the screen.
List<Placed> placed(WidgetTester tester, Finder row) {
  expect(row, findsOneWidget, reason: 'the row exists');
  final all = find.descendant(of: row, matching: find.byType(RichText));
  return [
    for (final element in all.evaluate())
      (
        text: (element.renderObject! as RenderParagraph).text.toPlainText(),
        rect:
            (element.renderObject! as RenderParagraph).localToGlobal(
              Offset.zero,
            ) &
            (element.renderObject! as RenderParagraph).size,
        paragraph: element.renderObject! as RenderParagraph,
      ),
  ];
}

/// The place of the first stretch of text in [row] that matches [token]
/// (the stretch only, not its whole paragraph); fails when none does.
Rect tokenRect(WidgetTester tester, Finder row, Pattern token) {
  for (final part in placed(tester, row)) {
    final match = token.allMatches(part.text).firstOrNull;
    if (match == null) continue;
    final boxes = part.paragraph.getBoxesForSelection(
      TextSelection(baseOffset: match.start, extentOffset: match.end),
    );
    expect(boxes, isNotEmpty, reason: 'the place of "$token"');
    final origin = part.paragraph.localToGlobal(Offset.zero);
    return boxes
        .map((box) => box.toRect().shift(origin))
        .reduce((a, b) => a.expandToInclude(b));
  }
  fail('no "$token" in the row: ${placed(tester, row).map((p) => p.text)}');
}

/// The pattern of a value of the second line: "F 0,5", "KH 11,7", "E 0,4".
RegExp value(String letters, String number) =>
    RegExp('(?<![A-Za-z])$letters ${RegExp.escape(number)}(?![\\d,])');

/// The three places F, KH and E of [row] (K85 point 3).
({Rect f, Rect kh, Rect e}) macros(
  WidgetTester tester,
  Finder row,
  (String, String, String) numbers,
) => (
  f: tokenRect(tester, row, value('F', numbers.$1)),
  kh: tokenRect(tester, row, value('KH', numbers.$2)),
  e: tokenRect(tester, row, value('E', numbers.$3)),
);

/// The text of the row's amount (K50): the paragraph that stands in the band
/// of the kcal bar, right of the bar, and is neither the kcal, a value F, KH
/// or E, nor "Nährwerte fehlen", nor an icon. Null when none stands there.
Placed? amountIn(WidgetTester tester, Finder row) {
  final bar = barRect(tester, row);
  final candidates = [
    for (final part in placed(tester, row))
      if (part.rect.left >= bar.right &&
          part.rect.center.dy > bar.top - 2 &&
          part.rect.center.dy < bar.bottom + 2 &&
          !part.text.contains('kcal') &&
          !RegExp(r'(?<![A-Za-z])(F|KH|E) \d').hasMatch(part.text) &&
          !part.text.contains('fehlen') &&
          part.text.runes.any((rune) => rune < 0xE000))
        part,
  ]..sort((a, b) => a.rect.right.compareTo(b.rect.right));
  return candidates.lastOrNull;
}

/// The left edge of the first text of [row] that holds [nameFragment],
/// relative to the left edge of the row: the distance of the name from the
/// start of the row (K85: it is the same in every row of the page).
double nameStart(WidgetTester tester, Finder row, String nameFragment) {
  final name = find.descendant(
    of: row,
    matching: find.textContaining(nameFragment),
  );
  expect(name, findsWidgets, reason: 'the name "$nameFragment" shows');
  return tester.getTopLeft(name.first).dx - tester.getTopLeft(row).dx;
}

/// Expects that no text of [row] is cut or shortened with "…", and that its
/// paragraphs lie on the screen of [width] dp.
void expectRowWhole(WidgetTester tester, Finder row, double width) {
  for (final part in placed(tester, row)) {
    expect(part.text, isNot(contains('…')), reason: 'shortened: ${part.text}');
    expect(
      part.paragraph.didExceedMaxLines,
      isFalse,
      reason: 'cut off: ${part.text}',
    );
    expect(part.rect.left, greaterThanOrEqualTo(-0.01));
    expect(part.rect.right, lessThanOrEqualTo(width + 0.01), reason: part.text);
  }
  expect(tester.takeException(), isNull, reason: 'no overflow');
}

/// How many lines the text [finder] finds takes.
int linesOf(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder.first);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  return {for (final box in boxes) box.top.round()}.length;
}

/// The width of every kcal bar on the page, top to bottom.
List<double> barWidths(WidgetTester tester) {
  final bars = find.byKey(kcalBarKey);
  return [
    for (var i = 0; i < bars.evaluate().length; i++)
      tester.getSize(bars.at(i)).width,
  ];
}

/// The bar text [kcal] of [row] stands whole on one line inside the bar.
void expectBarText(WidgetTester tester, Finder row, String kcal) {
  final bar = barRect(tester, row);
  final text = find.descendant(of: row, matching: find.text(kcal));
  expect(text, findsOneWidget, reason: 'the bar says "$kcal"');
  expect(onOneLine(tester, text), isTrue, reason: '"$kcal" on one line');
  final rect = tester.getRect(text);
  expect(rect.left, greaterThanOrEqualTo(bar.left - 0.01));
  expect(rect.right, lessThanOrEqualTo(bar.right + 0.01));
  expect(
    rect.center.dy,
    closeTo(bar.center.dy, 1),
    reason: 'the only line of the bar (L16)',
  );
}
