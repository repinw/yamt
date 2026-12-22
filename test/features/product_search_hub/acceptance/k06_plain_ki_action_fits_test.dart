import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'search_hub_harness.dart';

// Changed by #940 (K13, K11): the two actions at the bottom are "Mit KI
// schätzen" and "Selbst eintragen"; the barcode action is the scan button
// beside the search field.
const _actionKeys = [
  Key('product_search_hub_search_ai_action'),
  Key('product_search_hub_search_create_own_action'),
];

Future<void> _open(WidgetTester tester, double scale) async {
  usePhone360(tester, scale);
  await openSearchHub(
    tester,
    const ProductSearchHubRouteArgs.diary(),
    theme: AppTheme.light(),
  );
  usePhone360(tester, scale);
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _label(Key key) =>
    find.descendant(of: find.byKey(key), matching: find.byType(Text));

int _lines(WidgetTester tester, Key key) {
  final paragraph = tester.renderObject(_label(key)) as RenderParagraph;
  final length = paragraph.text.toPlainText().length;
  return paragraph
      .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: length))
      .length;
}

void main() {
  setUpAll(loadAppFonts);

  for (final scale in plainWordsTextScales) {
    testWidgets('K6: "Mit KI schätzen" fits its action on a 360 dp phone at '
        'text size $scale', (tester) async {
      usePhone360(tester, scale);
      await openSearchHub(
        tester,
        const ProductSearchHubRouteArgs.diary(),
        theme: AppTheme.light(),
      );
      usePhone360(tester, scale);
      await tester.pump(const Duration(milliseconds: 300));

      expectTextWhole(tester, find.text('Mit KI schätzen'));
      expectTextWhole(tester, find.text('Selbst eintragen'));
    });
  }

  testWidgets('K6: the two actions have equal height at text size 1.3', (
    tester,
  ) async {
    await _open(tester, 1.3);

    final heights = [
      for (final key in _actionKeys) tester.getSize(find.byKey(key)).height,
    ];
    expect(
      heights[1],
      heights[0],
      reason: 'Selbst eintragen as tall as Mit KI',
    );
  });

  testWidgets('K6: at text size 1.0 one-line labels do not make the actions '
      'taller than on a wide screen', (tester) async {
    await _open(tester, 1);

    for (final key in _actionKeys) {
      expect(
        _lines(tester, key),
        1,
        reason: 'precondition: every label fits on one line at 1.0',
      );
    }
    final heights = [
      for (final key in _actionKeys) tester.getSize(find.byKey(key)).height,
    ];
    expect(heights[1], heights[0]);

    tester.view.physicalSize = const Size(900 * 3, 800 * 3);
    await tester.pump(const Duration(milliseconds: 300));
    final wideHeights = [
      for (final key in _actionKeys) tester.getSize(find.byKey(key)).height,
    ];
    expect(wideHeights, [heights[0], heights[0]]);
  });
}
