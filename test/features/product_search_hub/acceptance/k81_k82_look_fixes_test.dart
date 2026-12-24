// K81, K82 (pictures of the built screens, 2026-12-24).
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'a2_support.dart';
import 'generic_scenario.dart';
import 'r3_rows_helpers.dart';
import 'replace_sheet_support.dart';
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

  searchTest('K81: "Ersetzen" stands in the middle of its wide button', (
    tester,
  ) async {
    await openReplace(tester, foods: [serverBanane]);
    await typeSearch(tester, 'Banane');
    await tapRowName(tester, 'Banane');

    final label = find.text('Ersetzen');
    final button = find.ancestor(
      of: label,
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(tester.getCenter(label).dx, closeTo(tester.getCenter(button).dx, 1));
    expect(
      tester.getSize(button).width,
      greaterThan(tester.getSize(find.byKey(genericValuesPageKey)).width * 0.8),
      reason: 'the button stays wide',
    );
  });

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
