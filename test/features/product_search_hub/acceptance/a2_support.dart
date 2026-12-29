// Support of the acceptance tests that read a hit row as the user sees it
// since Zeile K2 (#940, K85, K50): the kcal in the bar below the picture, the
// stock text at the right end of the first line, and what the plus takes at
// the right end of the second line. No size stands behind the name any more.
//
// What the builder produces (the contract of these tests): the bar has the
// key `AppKcalPicture.barKey` ('app_kcal_picture_bar') and holds the kcal as
// a `Text`. The second line stands at the height of the bar, the first line
// above its top edge. A space inside an amount may be a no-break space; the
// tests read no-break spaces as plain spaces. The plus, the check mark and the
// pencil keep naming the row by its name alone ("Vergro dazunehmen", K40).
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show Key, RichText, Text;
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/kcal_bar_handles.dart';
import 'search_hub_scenario.dart';

/// [text] with no-break spaces read as plain spaces.
String plainSpaces(String text) =>
    text.replaceAll(RegExp('[\u00A0\u202F]'), ' ');

String _plainOf(Text widget) =>
    plainSpaces(widget.data ?? widget.textSpan?.toPlainText() ?? '');

typedef _Part = ({String text, Rect rect});

/// The key of the kcal bar below the picture (`AppKcalPicture.barKey`, L1).
const kcalBarKey = Key('app_kcal_picture_bar');

List<_Part> _partsOf(WidgetTester tester, Finder row) {
  expect(row, findsOneWidget, reason: 'the row exists');
  final texts = find.descendant(of: row, matching: find.byType(Text));
  final parts = <_Part>[];
  for (var i = 0; i < texts.evaluate().length; i++) {
    parts.add((
      text: _plainOf(tester.widget<Text>(texts.at(i))),
      rect: tester.getRect(texts.at(i)),
    ));
  }
  parts.sort((a, b) {
    final line = (a.rect.top / 6).round().compareTo((b.rect.top / 6).round());
    return line != 0 ? line : a.rect.left.compareTo(b.rect.left);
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
/// plain spaces. Since Zeile K2 it is the name alone (K85).
String titleOf(WidgetTester tester, Finder row, List<String> names) =>
    _titlePart(tester, row, names).text;

List<String> _barLines(WidgetTester tester, Finder row) {
  expect(row, findsOneWidget, reason: 'the row exists');
  final bar = find.descendant(of: row, matching: find.byKey(kcalBarKey));
  final texts = find.descendant(of: bar, matching: find.byType(Text));
  return [
    for (var i = 0; i < texts.evaluate().length; i++)
      _plainOf(tester.widget<Text>(texts.at(i))),
  ];
}

/// The kcal text in the bar below the picture of [row], "58 kcal"; empty
/// when the row has no bar (L2).
String kcalOf(WidgetTester tester, Finder row) =>
    _barLines(tester, row).firstOrNull ?? '';

/// What the kcal of [row] hold for, as the screen reader reads it right after
/// them: "je 100 g" or "für 200 g" (K88); empty when the row has no bar. The
/// bar itself shows only the kcal, and its colour tells the two apart.
String referenceOf(WidgetTester tester, Finder row) {
  final lines = _barLines(tester, row);
  if (lines.isEmpty) return '';
  expect(lines, hasLength(1), reason: 'a bar has one line (L16)');
  return spokenKcalReference(tester, row)!;
}

final RegExp _macro = RegExp(r'(?<![A-Za-z])(F|KH|E) [\d,]+');

/// The texts of [row] outside the bar, cleaned from [names], the kcal, F, KH,
/// E and the letter of a picture, split at the top of the bar (the second
/// line stands at its height, K85); without a bar at the first F, KH, E or
/// "Nährwerte fehlen".
({String stock, String end}) _linesOf(
  WidgetTester tester,
  Finder row,
  List<String> names,
) {
  final parts = _partsOf(tester, row);
  final bar = find.descendant(of: row, matching: find.byKey(kcalBarKey));
  final barRect = bar.evaluate().isEmpty ? null : tester.getRect(bar.first);
  bool inBar(_Part p) => barRect != null && barRect.contains(p.rect.center);
  // The title (the name, in one `Text`) is neither stock text nor amount.
  _Part? title;
  for (final part in parts) {
    if (!part.text.contains('kcal') && names.any(part.text.contains)) {
      title = part;
      break;
    }
  }
  final outside = [
    for (final part in parts)
      if (!inBar(part) && part != title) part,
  ];
  var border = barRect?.top;
  if (border == null) {
    for (final part in outside) {
      if (_macro.hasMatch(part.text) ||
          part.text.contains('Nährwerte fehlen')) {
        border = border == null || part.rect.top < border
            ? part.rect.top
            : border;
      }
    }
  }
  String clean(Iterable<_Part> texts) {
    var text = texts.map((part) => part.text).join(' ');
    for (final name in names) {
      text = text.replaceAll(name, '');
    }
    text = text
        .replaceAll(RegExp(r'[\d.,]+ kcal'), '')
        .replaceAll(_macro, '')
        .replaceAll(RegExp(r'(?<![\wÄÖÜäöüß])[A-ZÄÖÜ](?![\wÄÖÜäöüß])'), '');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  final cut = border ?? double.infinity;
  return (
    stock: clean(outside.where((p) => p.rect.center.dy < cut)),
    end: clean(outside.where((p) => p.rect.center.dy >= cut)),
  );
}

/// The stock text at the right end of the first line of [row], "1,5 kg da"
/// (K50, K85); empty when nothing stands there.
String stockOf(WidgetTester tester, Finder row, List<String> names) =>
    _linesOf(tester, row, names).stock;

/// What stands at the right end of the second line of [row]: what the plus
/// takes, the typed amount or "je 100 ml" (K50). [names] are taken away from
/// it ("Nährwerte fehlen" is passed as a name when the test means it to be
/// taken away). Empty when nothing stands there.
String endOf(WidgetTester tester, Finder row, List<String> names) =>
    _linesOf(tester, row, names).end;

/// Expects the title of [row] to be the name alone: no size behind it (K85).
/// With [exact] the whole title is that text.
void expectTitle(
  WidgetTester tester,
  Finder row,
  List<String> names, {
  String? exact,
}) {
  final title = titleOf(tester, row, names);
  if (exact != null) {
    expect(title, exact, reason: 'the title of the row');
  }
  expect(title, isNot(contains('·')), reason: 'no size behind "$title"');
}

/// Expects that no row of the page says its basis outside its bar: no `Text`
/// that reads "ml" or starts with "je 100" (A2, K50, K88).
void expectNoBasisInRows(WidgetTester tester) {
  expect(searchRows, findsWidgets, reason: 'rows stand there');
  final inBar = find
      .descendant(of: find.byKey(kcalBarKey), matching: find.byType(Text))
      .evaluate()
      .toSet();
  final texts = find.descendant(of: searchRows, matching: find.byType(Text));
  for (final element in texts.evaluate()) {
    if (inBar.contains(element)) continue;
    final text = _plainOf(element.widget as Text);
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
