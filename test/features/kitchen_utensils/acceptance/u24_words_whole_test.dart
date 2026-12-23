// U24: a tile name breaks only between words.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

const _longName = 'Großer Plastikbehälter mit Deckel';

void main() {
  testWidgets('U24: at text size 2.0 no word of a name is broken', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: _longName, grams: 89);
    await seedTile(tester, setup, id: 'b', name: 'Sieb', grams: 300);
    await openPage(tester, setup, textScale: 2);

    final long = find.text(_longName);
    expect(long, findsOneWidget, reason: 'the whole name');
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: long, matching: find.byType(RichText)),
    );
    for (final word in _longName.split(' ')) {
      final start = _longName.indexOf(word);
      final lines = {
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + word.length),
        ))
          box.top.round(),
      };
      expect(lines, hasLength(1), reason: '"$word" stays on one line');
    }
    expect(isCutOff(tester, long), isFalse, reason: 'no "…"');
    expect(
      tester.getRect(long).right,
      lessThanOrEqualTo(photoRect(tester, 'a').right + 0.5),
      reason: 'the name stays on its tile',
    );
    final short = find.text('Sieb');
    expect(
      tester.getRect(short).size,
      tester.getSize(short),
      reason: 'a name whose words fit keeps its size',
    );
    expect(tester.takeException(), isNull);
  });
}
