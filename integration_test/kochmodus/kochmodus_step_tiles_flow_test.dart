import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../../test/features/kochmodus/acceptance/recipe_step_acceptance_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a step of the guide shows a tile per assigned line, and a tap '
      'on a tile opens "Wiegen" of that line', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    await openGuide(tester, harness, assignedRecipe(), 1);

    // The step names four lines of the recipe.
    expect(allTiles, findsNWidgets(4));
    final onion = find.byKey(KochmodusStepTiles.tileKey('line-1'));
    expect(onion, findsOneWidget);

    await tester.tap(onion);
    await harness.idle(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
