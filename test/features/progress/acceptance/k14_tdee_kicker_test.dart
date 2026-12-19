import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';

const _kicker = 'Berechneter Verbrauch ·\u00a0täglich';

/// The lines of the kicker as the paragraph set them.
List<String> _lines(WidgetTester tester) {
  final finder = find.text(_kicker);
  expect(finder, findsOneWidget);
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final text = paragraph.text.toPlainText();
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
    maxLines: paragraph.maxLines,
  )..layout(maxWidth: paragraph.constraints.maxWidth);
  final metrics = painter.getLineBoundary;
  final lines = <String>[];
  var offset = 0;
  while (offset < text.length) {
    final range = metrics(TextPosition(offset: offset));
    if (range.end <= offset) break;
    lines.add(text.substring(range.start, range.end).trimRight());
    offset = range.end;
  }
  return lines;
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 411.0]) {
    testWidgets('K14: the consumption kicker is one line at text size 1.0 on '
        '${width.round()} dp', (tester) async {
      await pumpProgressPage(tester, width: width);

      expect(_lines(tester), [_kicker]);
    });
  }

  for (final width in [360.0, 411.0]) {
    testWidgets('K14: at text size 1.3 on ${width.round()} dp no kicker line '
        'ends with "·"', (tester) async {
      await pumpProgressPage(tester, width: width, scale: 1.3);

      for (final line in _lines(tester)) {
        expect(line.endsWith('·'), isFalse, reason: 'line "$line"');
      }
    });
  }

  testWidgets('K14: at text size 2.0 on 360 dp no wrapped kicker line ends '
      'with "·"', (tester) async {
    await pumpProgressPage(tester, scale: 2);

    final lines = _lines(tester);
    expect(lines.length, greaterThan(1), reason: 'the kicker wraps at 2.0');
    for (final line in lines) {
      expect(line.endsWith('·'), isFalse, reason: 'line "$line"');
    }
  });
}
