import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../test/features/kochmodus/acceptance/p13_pick_fixtures.dart';
import '../../test/features/kochmodus/kochmodus_fixtures.dart';
import '../../test/features/kochmodus/pick_window_keys.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_page_harness.dart';

// Smoke test of "Welches nimmst du?" (P13 to P18): "Hab ich" opens the
// window, a typed word searches, the tap on a food of the Vorrat answers the
// line, and the cook is back on the page with the line answered.

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('"Hab ich" opens the window, a search and a pick answer the '
      'line, and the page shows it answered', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    harness.extraOverrides = pickSearchOverrides(const PickSeams());
    addRecipe(
      harness,
      kochmodusRecipe(ingredients: ['500 g Hackfleisch', '1 Liter Milch']),
    );
    await harness.stock(tester, [
      stockItem('mince', 800).copyWith(name: 'Hackfleisch'),
      stockItem('rice', 500).copyWith(name: 'Reis'),
    ]);
    await openPage(tester, harness, const KochmodusAssignPage(recipeId: 't1'));

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    expect(find.byKey(pickWindowKey), findsOneWidget);
    await tester.enterText(find.byKey(pickSearchFieldKey), 'Hack');
    await harness.idle(tester);
    expect(find.byKey(pickRowKey('mince')), findsOneWidget);
    expect(find.byKey(pickRowKey('rice')), findsNothing);

    await tester.tap(find.byKey(pickRowKey('mince')));
    await harness.idle(tester);
    // The food holds more than the line needs: the cook is asked how much.
    if (find.byType(KochmodusTakeSheet).evaluate().isNotEmpty) {
      await tester.tap(
        find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe)),
      );
      await harness.idle(tester);
    }

    expect(find.byKey(pickWindowKey), findsNothing);
    final line = (await harness.storedRun(tester, 'recipe-t1')).lines.first;
    expect(line.settlement, isA<LineAssigned>());
    expect((line.settlement as LineAssigned).takes.single.itemId, 'mince');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
