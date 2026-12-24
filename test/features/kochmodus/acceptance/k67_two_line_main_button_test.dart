// K67 (Look): at text 1.5 and 2.0 a main button of the cooking page that
// wraps to two lines keeps a margin above and below its words.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  void expectMargin(WidgetTester tester, String words) {
    final paragraph = paragraphOf(words);
    expect(paragraph, findsOneWidget);
    final render = tester.renderObject<RenderParagraph>(paragraph);
    final boxes = render.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: words.length),
    );
    expect(
      {for (final box in boxes) box.top.round()}.length,
      greaterThanOrEqualTo(2),
      reason: '"$words" wraps',
    );
    final button = tester.getRect(
      find
          .ancestor(of: paragraph, matching: find.bySubtype<FilledButton>())
          .first,
    );
    final text = tester.getRect(paragraph);
    expect(text.top - button.top, greaterThanOrEqualTo(AppSpacing.xs));
    expect(button.bottom - text.bottom, greaterThanOrEqualTo(AppSpacing.xs));
  }

  for (final scale in [1.5, 2.0]) {
    testWidgets('K67: "Fertig · Portionieren" has a margin at text $scale', (
      tester,
    ) async {
      await openLook(tester, harness, at: 6, width: 360, textScale: scale);

      await tester.ensureVisible(paragraphOf('Fertig · Portionieren'));
      expectMargin(tester, 'Fertig · Portionieren');
    });

    testWidgets('K67: "In den Vorrat legen" has a margin at text $scale', (
      tester,
    ) async {
      harness.utensils.utensils = [];
      final run = buildCookRun(
        step: CookRunStep.portion,
        pots: CookPotsChosen(pots: const [pan], inCans: false),
        steps: const [],
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: kochenName,
            count: 4,
            inPieces: false,
            grossWeight: 1077 + 1892,
          ),
        ],
        lines: [
          textLine(
            'l-mix',
            '1000 g Mischung',
            settlement: assigned({'mix': 1000}),
          ),
        ],
      );
      await harness.stock(tester, [stockItem('mix', 5000)]);
      await harness.store(tester, run);
      await harness.pumpRun(
        tester,
        run.id,
        locale: const Locale('de'),
        width: 360,
        textScale: scale,
        theme: AppTheme.light(),
      );

      await tester.ensureVisible(paragraphOf('In den Vorrat legen'));
      expectMargin(tester, 'In den Vorrat legen');
    });
  }
}
