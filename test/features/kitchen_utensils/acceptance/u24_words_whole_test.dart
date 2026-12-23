// U24: a tile name breaks only between words and keeps one size.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

const _longName = 'Großer Plastikbehälter mit Deckel';

void main() {
  testWidgets('U24: at text size 2.0 no word of a name is broken, every name '
      'shows in full and all names have the same size', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: _longName, grams: 89);
    await seedTile(tester, setup, id: 'b', name: 'Großer Topf', grams: 1586);
    await seedTile(tester, setup, id: 'c', name: 'Große Pfanne', grams: 1077);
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
    for (final name in [_longName, 'Großer Topf', 'Große Pfanne']) {
      expect(
        isCutOff(tester, find.text(name)),
        isFalse,
        reason: '"$name" whole',
      );
      for (final word in name.split(' ')) {
        final box = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(name), matching: find.byType(RichText)),
        );
        final start = name.indexOf(word);
        final lines = {
          for (final b in box.getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + word.length),
          ))
            b.top.round(),
        };
        expect(lines, hasLength(1), reason: '"$word" of "$name" in one piece');
      }
    }
    expect(find.textContaining('…'), findsNothing);
    expect(
      tester.getRect(long).right,
      lessThanOrEqualTo(photoRect(tester, 'a').right + 0.5),
      reason: 'the name stays on its tile',
    );
    final sizes = [
      for (final name in [_longName, 'Großer Topf', 'Große Pfanne'])
        lineHeightOf(tester, find.text(name)),
    ];
    expect(sizes[1], closeTo(sizes[0], 0.6), reason: 'the same size');
    expect(sizes[2], closeTo(sizes[0], 0.6), reason: 'the same size');
    expect(tester.takeException(), isNull);
  });
}
