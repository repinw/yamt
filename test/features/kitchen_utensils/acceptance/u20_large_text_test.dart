// U20: three columns; two when a word would not fit whole.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart' show loadRealFonts;
import 'acceptance_harness.dart';
import 'tile_harness.dart';

/// The six utensils of mock 10, with "Großer Plastikbehälter".
const _six = [
  ('Großer Topf', 1586),
  ('Große Pfanne', 1077),
  ('Kleiner Topf', 742),
  ('Großer Plastikbehälter', 89),
  ('Sieb', 300),
  ('Pfanne', 640),
];

Future<void> _seedSix(WidgetTester tester, Setup setup) async {
  for (final (index, (name, grams)) in _six.indexed) {
    await seedTile(tester, setup, id: 'u$index', name: name, grams: grams);
  }
}

void _expectWhole(WidgetTester tester) {
  expect(find.textContaining('…'), findsNothing, reason: 'no "…"');
  for (final (name, grams) in _six) {
    if (find.text(name).evaluate().isEmpty) continue;
    expect(isCutOff(tester, find.text(name)), isFalse, reason: '"$name" whole');
    final number = grams >= 1000
        ? '1.${(grams % 1000).toString().padLeft(3, '0')}'
        : '$grams';
    expect(weightText(number), findsOneWidget, reason: 'weight of "$name"');
    expect(
      linesOf(tester, weightText(number)),
      1,
      reason: 'the weight of "$name" on one line',
    );
  }
  expect(tester.takeException(), isNull, reason: 'no overflow');
}

void main() {
  // The test font is one em per glyph; the columns and the whole words of
  // U20 need the real glyph widths.
  setUpAll(loadRealFonts);

  testWidgets('U20: at text size 1.0 the six utensils stand in three columns', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await _seedSix(tester, setup);
    await openPage(tester, setup);

    expect(columnsOf(tester), 3);
    _expectWhole(tester);
  });

  testWidgets('U20: at text size 2.0 the six utensils stand in two columns, '
      'whole and larger than at 1.0', (tester) async {
    final setup = await createSetup(tester);
    await _seedSix(tester, setup);
    await openPage(tester, setup);
    final nameAt1 = lineHeightOf(tester, find.text('Großer Topf'));
    final weightAt1 = lineHeightOf(tester, weightText('1.586'));

    await openPage(tester, setup, textScale: 2);

    expect(columnsOf(tester), 2);
    _expectWhole(tester);
    expect(
      lineHeightOf(tester, find.text('Großer Topf')),
      greaterThan(nameAt1),
      reason: 'names at 2.0 are larger than at 1.0',
    );
    expect(
      lineHeightOf(tester, weightText('1.586')),
      greaterThan(weightAt1),
      reason: 'weights at 2.0 are larger than at 1.0',
    );
  });

  testWidgets('U20: at text size 2.0 "Topf" and "Pfanne" only stay in three '
      'columns', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Topf', grams: 850);
    await seedTile(tester, setup, id: 'b', name: 'Pfanne', grams: 640);
    await openPage(tester, setup, textScale: 2);

    // Two tiles show no column count; a tile of three columns is about a
    // third of the screen wide, one of two columns about half.
    for (final name in ['Topf', 'Pfanne']) {
      expect(
        tester.getRect(tileOf(name)).width,
        lessThan(411 * 0.4),
        reason: '"$name" stands in a column of three',
      );
    }
    expect(find.textContaining('…'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
