// K82 (picture of the built search, 2026-12-24). K81 ("Ersetzen" in the
// middle of the values page's button) is retired: the page is gone, "Ersetzen"
// stands in the short question of K72 (user 2026-12-24, "ich nehme c").
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'a2_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// The tops of the lines that [part] of the title of the row of [name] takes.
Set<int> _linesOf(WidgetTester tester, String name, String part) {
  final paragraphs = find.descendant(
    of: rowWith(name),
    matching: find.byType(RichText),
  );
  for (var i = 0; i < paragraphs.evaluate().length; i++) {
    final paragraph = tester.renderObject<RenderParagraph>(paragraphs.at(i));
    final plain = plainSpaces(paragraph.text.toPlainText());
    final at = plain.indexOf(part);
    if (at < 0) continue;
    return {
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: at, extentOffset: at + part.length),
        // The size is set smaller; its line has one top all the same.
        boxHeightStyle: BoxHeightStyle.max,
      ))
        box.top.round(),
    };
  }
  fail('no title with "$part"');
}

Future<void> _openHit(
  WidgetTester tester, {
  required String name,
  required String brand,
  required double width,
  double textScale = 1,
}) async {
  await openSearch(
    tester,
    ways['Vorrat']!,
    width: width,
    textScale: textScale,
    theme: AppTheme.light(),
    hits: [hit(name, brand: brand, size: '750 g', nutrition: fullLabel(54))],
  );
  await typeSearch(tester, 'apfel');
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 372.0, 384.0, 396.0, 411.0]) {
    searchTest('K82: ${width.round()} dp: the dot and the size stand on the '
        'line of the last word of the name', (tester) async {
      await _openHit(
        tester,
        name: 'Apfel Gala Bio',
        brand: 'Milprima',
        width: width,
      );

      expect(_linesOf(tester, 'Gala', 'Milprima · 750 g'), hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }

  searchTest('K82/K41: a last word too long to share a line with the size: '
      'the size is still not split', (tester) async {
    await _openHit(
      tester,
      name: 'Apfelschorle',
      brand: 'Erfrischungsgetränke',
      width: 360,
      textScale: 2,
    );

    expect(_linesOf(tester, 'Apfelschorle', '750 g'), hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
