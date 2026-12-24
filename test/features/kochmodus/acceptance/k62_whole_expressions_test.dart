// K62 (Look): "zählt nicht mit" and "≈ 160 g" never break in the middle, and
// the locked button wraps before "Ohne Topf" and is not cut. The real font
// (Geist) is loaded, as the lines of a phone depend on it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pots_step.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final width in [360.0, 411.0]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('K62: "zählt nicht mit" stands on one line of a tile at '
          'width $width, text scale $scale', (tester) async {
        await openTextStep(
          tester,
          harness,
          lines: ['200 ml Wasser'],
          steps: ['Wasser zugeben.'],
          stepLines: [
            [(0, 'Wasser')],
          ],
          ignored: const {0},
          width: width,
          textScale: scale,
          theme: AppTheme.light(),
        );

        final paragraph = paragraphOf(
          'zählt nicht mit',
          within: find.byKey(tileKey('line-0')),
        );
        expect(expectPartsOnOneLine(tester, paragraph, ['zählt nicht mit']), 1);
        await closePage(tester);
      });
    }
  }

  testWidgets('K62: "≈ 160 g" stands on one line on "Wiegen" at every width', (
    tester,
  ) async {
    final recipe = assignedRecipe(
      ingredients: const ['2 Zwiebel'],
      steps: const ['Zwiebel zugeben.'],
      stepLines: const [
        [(0, 'Zwiebel')],
      ],
      lineWeights: const {},
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final base = guideRun(recipe, 0);
    final run = base.copyWith(
      lines: [
        for (final each in base.lines)
          each.copyWith(settlement: assigned({'noodles': 160})),
      ],
    );
    await harness.store(tester, run);
    await harness.pumpRun(
      tester,
      run.id,
      locale: const Locale('de'),
      width: 360,
      theme: AppTheme.light(),
    );
    await tester.tap(find.byKey(tileKey('line-0')));
    await harness.idle(tester);

    for (var width = 300.0; width <= 460; width += 4) {
      tester.view.physicalSize = Size(width, 3000);
      await tester.pumpAndSettle();
      final hint = paragraphWhere(
        (words) => words.startsWith('Wiegen ist freiwillig'),
      );
      expect(
        expectPartsOnOneLine(tester, hint, ['≈ 160 g']),
        1,
        reason: 'width $width',
      );
    }
    await closePage(tester);
  });

  for (final width in [360.0, 411.0]) {
    for (final scale in [1.0, 1.3, 1.5]) {
      testWidgets('K62: the locked button keeps "Ohne Topf" together and '
          'whole at width $width, text scale $scale', (tester) async {
        await openLook(
          tester,
          harness,
          step: CookRunStep.pots,
          pots: KochenPots.none,
          width: width,
          textScale: scale,
        );
        await tapPlace(tester, harness, 'Utensilien');

        final button = find.byKey(KochmodusPotsStep.nextKey);
        final paragraph = paragraphOf(
          'Wähl einen Topf oder „Ohne Topf“',
          within: button,
        );
        expect(expectPartsOnOneLine(tester, paragraph, ['„Ohne Topf“']), 1);
        expectShownInFull(tester, paragraph);
        expectNotClipped(tester, paragraph, 'the locked button');
        final outer = tester.getRect(button);
        final inner = tester.getRect(paragraph);
        expect(inner.top, greaterThan(outer.top));
        expect(inner.bottom, lessThan(outer.bottom));
      });
    }
  }
}
