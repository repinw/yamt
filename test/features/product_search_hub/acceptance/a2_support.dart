// Support of the acceptance tests of round 4, part A2 (#940, K50, K41, K18,
// K60): no row says "ml", "je 100 g" or "je 100 ml" without a typed amount,
// and a known package size stands behind the name in the title of the row,
// "Vergro · 1 kg", in Vorrat, Beleg, Kombinieren and "Produkt ersetzen".
//
// What the builder produces (the contract of these tests): the title of a row
// is ONE `Text` (or `Text.rich`) whose plain text is "<name> · <size>"; the
// size part may be a `TextSpan`, so that it wraps with the name
// (K41). A space inside the size may be a no-break space; the tests read
// no-break spaces as plain spaces. A row without a size, or in Essen, has the
// name alone in that `Text`. Nothing of the size stands in another `Text` of
// the row. The plus, the check mark and the pencil keep naming the row by its
// name alone ("Vergro dazunehmen", never "Vergro · 1 kg dazunehmen", K40).
// Round 5, A5: the dot and the size have the same text size, weight and
// colour as the name (`expectSameLookAsTheName`); they were small and grey
// before.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show InlineSpan, RichText, Text, TextSpan, TextStyle;
import 'package:flutter_test/flutter_test.dart';

import 'search_hub_scenario.dart';

/// [text] with no-break spaces read as plain spaces.
String plainSpaces(String text) =>
    text.replaceAll(RegExp('[\u00A0\u202F]'), ' ');

String _plainOf(Text widget) =>
    plainSpaces(widget.data ?? widget.textSpan?.toPlainText() ?? '');

typedef _Part = ({String text, double y, double x});

List<_Part> _partsOf(WidgetTester tester, Finder row) {
  expect(row, findsOneWidget, reason: 'the row exists');
  final texts = find.descendant(of: row, matching: find.byType(Text));
  final parts = <_Part>[];
  for (var i = 0; i < texts.evaluate().length; i++) {
    final at = tester.getTopLeft(texts.at(i));
    parts.add((
      text: _plainOf(tester.widget<Text>(texts.at(i))),
      y: (at.dy / 6).roundToDouble(),
      x: at.dx,
    ));
  }
  parts.sort((a, b) {
    final line = a.y.compareTo(b.y);
    return line != 0 ? line : a.x.compareTo(b.x);
  });
  return parts;
}

_Part _titlePart(WidgetTester tester, Finder row, List<String> names) {
  for (final part in _partsOf(tester, row)) {
    if (part.text.contains('kcal')) continue;
    if (names.any(part.text.contains)) return part;
  }
  fail('no Text of the row holds one of $names');
}

/// The title of [row]: the first `Text` that holds one of [names], read with
/// plain spaces. With a size it is "Vergro · 1 kg".
String titleOf(WidgetTester tester, Finder row, List<String> names) =>
    _titlePart(tester, row, names).text;

/// What stands in [row] besides its title, the kcal, F, KH and E and the
/// letter of a picture: the right end of the second line (K50). [names] are
/// taken away from it too ("Nährwerte fehlen" is passed as a name when the
/// test means it to be taken away). Empty when nothing stands there.
String endOf(WidgetTester tester, Finder row, List<String> names) {
  final title = _titlePart(tester, row, names);
  var text = [
    for (final part in _partsOf(tester, row))
      if (part != title) part.text,
  ].join(' ');
  for (final name in names) {
    text = text.replaceAll(name, '');
  }
  text = text
      .replaceAll(RegExp(r'[\d.,]+ kcal'), '')
      .replaceAll(RegExp(r'(?<![A-Za-z])(F|KH|E) [\d,]+'), '')
      .replaceAll(RegExp(r'(?<![\wÄÖÜäöüß])[A-ZÄÖÜ](?![\wÄÖÜäöüß])'), '');
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Expects the title of [row]: with a [size] it ends with `" · <size>"`, and
/// the part before it is not empty; without one no " · " stands in it. With
/// [exact] the whole title is that text.
void expectTitle(
  WidgetTester tester,
  Finder row,
  List<String> names, {
  String? size,
  String? exact,
}) {
  final title = titleOf(tester, row, names);
  if (exact != null) {
    expect(title, exact, reason: 'the title of the row');
  }
  if (size != null) {
    expect(
      title,
      endsWith(' · $size'),
      reason: 'the size stands behind the name, in the title: "$title"',
    );
    expect(title.length, greaterThan(' · $size'.length));
  } else if (exact == null) {
    expect(title, isNot(contains('·')), reason: 'no size in "$title"');
  }
}

/// Expects that no row of the page says its basis: no `Text` that reads "ml"
/// or starts with "je 100" (A2, K50; the lines above the groups are not in a
/// row).
void expectNoBasisInRows(WidgetTester tester) {
  expect(searchRows, findsWidgets, reason: 'rows stand there');
  final texts = find.descendant(of: searchRows, matching: find.byType(Text));
  for (var i = 0; i < texts.evaluate().length; i++) {
    final text = _plainOf(tester.widget<Text>(texts.at(i)));
    expect(text, isNot('ml'), reason: 'a single "ml" in a row');
    expect(text, isNot(startsWith('je 100')), reason: 'a basis in a row');
  }
}

/// Whether [part] of the title of [row] stands on one line, so that the size
/// "1 kg" is not split over two lines (K41).
bool titlePartOnOneLine(
  WidgetTester tester,
  Finder row,
  List<String> names,
  String part,
) {
  final paragraphs = find.descendant(of: row, matching: find.byType(RichText));
  for (var i = 0; i < paragraphs.evaluate().length; i++) {
    final paragraph = tester.renderObject<RenderParagraph>(paragraphs.at(i));
    final plain = plainSpaces(paragraph.text.toPlainText());
    if (plain.contains('kcal') || !names.any(plain.contains)) continue;
    final at = plain.lastIndexOf(part);
    expect(at, greaterThanOrEqualTo(0), reason: '"$part" in the title');
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + part.length),
    );
    expect(boxes, isNotEmpty, reason: 'the place of "$part"');
    return {for (final box in boxes) box.top.round()}.length == 1;
  }
  fail('no title paragraph with one of $names');
}

/// The style of one stretch of the title of a row.
typedef TitleLook = ({double? size, FontWeight? weight, Color? color});

TitleLook _lookAt(InlineSpan root, int index) {
  var offset = 0;
  TitleLook? found;
  void walk(InlineSpan span, TextStyle? inherited) {
    if (span is! TextSpan || found != null) return;
    final style = inherited == null ? span.style : inherited.merge(span.style);
    final text = span.text;
    if (text != null) {
      if (index < offset + text.length) {
        found = (
          size: style?.fontSize,
          weight: style?.fontWeight,
          color: style?.color,
        );
        return;
      }
      offset += text.length;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      walk(child, style);
    }
  }

  walk(root, null);
  return found ?? (size: null, weight: null, color: null);
}

/// The look of the first character of the title of [row] (the name) and of
/// the first character of the last [part] in it (the size, "500 g").
({TitleLook name, TitleLook size}) titleLooks(
  WidgetTester tester,
  Finder row,
  List<String> names,
  String part,
) {
  final paragraphs = find.descendant(of: row, matching: find.byType(RichText));
  for (var i = 0; i < paragraphs.evaluate().length; i++) {
    final paragraph = tester.renderObject<RenderParagraph>(paragraphs.at(i));
    final plain = plainSpaces(paragraph.text.toPlainText());
    if (plain.contains('kcal') || !names.any(plain.contains)) continue;
    final at = plain.lastIndexOf(part);
    expect(at, greaterThanOrEqualTo(0), reason: '"$part" in the title');
    return (
      name: _lookAt(paragraph.text, 0),
      size: _lookAt(paragraph.text, at),
    );
  }
  fail('no title paragraph with one of $names');
}

/// Expects that the size [part] and the dot before it look like the name:
/// the same text size, weight and colour (round 5, A5).
void expectSameLookAsTheName(
  WidgetTester tester,
  Finder row,
  List<String> names,
  String part,
) {
  final looks = titleLooks(tester, row, names, part);
  expect(looks.size.size, looks.name.size, reason: 'the text size');
  expect(looks.size.weight, looks.name.weight, reason: 'the weight');
  expect(looks.size.color, looks.name.color, reason: 'the colour');
  final dot = titleLooks(tester, row, names, '·');
  expect(dot.size.size, looks.name.size, reason: 'the dot: text size');
  expect(dot.size.weight, looks.name.weight, reason: 'the dot: weight');
  expect(dot.size.color, looks.name.color, reason: 'the dot: colour');
}
