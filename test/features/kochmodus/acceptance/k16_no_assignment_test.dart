import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// A recipe the AI gave no answer for: no symbols, no step assignment.
final PreparedMeal _unassigned = assignedRecipe(symbols: null);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('K16: every row and the card show the general symbol', (
    tester,
  ) async {
    await openPrepare(
      tester,
      harness,
      _unassigned,
      page: const KochmodusAssignPage(recipeId: 't1'),
    );

    for (var i = 0; i < noodleLines.length; i++) {
      expect(
        iconsIn(tester, find.byKey(KochmodusIngredientRow.rowKey('line-$i'))),
        [ShoppingItemIcon.other],
        reason: 'row line-$i',
      );
    }
    expect(iconsIn(tester, find.byKey(KochmodusAssignStep.cardKey)), [
      ShoppingItemIcon.other,
    ]);
  });

  for (var index = 0; index < noodleSteps.length; index++) {
    testWidgets('K16: step ${index + 1} shows its sentence unchanged and '
        'no tile', (tester) async {
      await openGuide(tester, harness, _unassigned, index);

      expect(sentence(noodleSteps[index]), findsOneWidget);
      expect(allTiles, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('K16: cooking works to the last step', (tester) async {
    await openGuide(tester, harness, _unassigned, 0);

    for (var i = 1; i < noodleSteps.length; i++) {
      await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
      await harness.idle(tester);
      expect(sentence(noodleSteps[i]), findsOneWidget);
    }
    expect(find.byKey(KochmodusGuideStep.portionKey), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
