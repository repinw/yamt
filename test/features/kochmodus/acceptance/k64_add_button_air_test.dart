// K64 (Look): at a large text "Topf oder Pfanne hinzufügen" has air above and
// below its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pots_step.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final scale in [1.5, 2.0]) {
    testWidgets('K64: the add button has air around its words at text scale '
        '$scale', (tester) async {
      await openLook(
        tester,
        harness,
        step: CookRunStep.pots,
        pots: KochenPots.none,
        width: 360,
        textScale: scale,
      );
      await tapPlace(tester, harness, 'Utensilien');

      final add = find.byKey(KochmodusPotsStep.addKey);
      final button = tester.getRect(
        find.descendant(of: add, matching: find.byType(Material)),
      );
      final words = tester.getRect(
        paragraphOf('Topf oder Pfanne hinzufügen', within: add),
      );
      expect(words.top - button.top, greaterThanOrEqualTo(AppSpacing.xs));
      expect(button.bottom - words.bottom, greaterThanOrEqualTo(AppSpacing.xs));
    });
  }
}
