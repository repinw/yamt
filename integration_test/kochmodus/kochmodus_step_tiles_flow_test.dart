import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../../test/features/kochmodus/acceptance/line_menu_harness.dart';
import '../../test/features/kochmodus/acceptance/recipe_step_acceptance_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_page_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a step of the guide shows a tile per assigned line, and a tap '
      'on a tile opens "Wiegen" of that line', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    await openGuide(tester, harness, assignedRecipe(), 1);

    // The sentence reads as in the recipe (K11); the amounts stand on the
    // tiles.
    final sentenceText = find.descendant(
      of: find.byKey(KochmodusGuideStep.sentenceKey),
      matching: find.byType(RichText),
    );
    expect(sentenceText, findsOneWidget);
    expect(
      plain(tester.widget<RichText>(sentenceText).text.toPlainText()),
      mixStep,
    );
    // The step names four lines of the recipe.
    expect(allTiles, findsNWidgets(4));
    final onion = find.byKey(KochmodusStepTiles.tileKey('line-1'));
    expect(onion, findsOneWidget);

    await tester.tap(onion);
    await harness.idle(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('cooking for other portions keeps the sentence, shows the hint '
      'and scales the amounts on the tiles', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    final recipe = assignedRecipe();
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final base = guideRun(recipe, 1);
    final run = base.copyWith(portions: base.basePortions * 2);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));

    expect(find.byKey(KochmodusGuideStep.portionsHintKey), findsOneWidget);
    final sentenceText = find.descendant(
      of: find.byKey(KochmodusGuideStep.sentenceKey),
      matching: find.byType(RichText),
    );
    expect(
      plain(tester.widget<RichText>(sentenceText).text.toPlainText()),
      mixStep,
    );
    // "1 Zwiebel" of the recipe is "2 Zwiebel" for twice the portions.
    expectTitle(tester, find.byKey(tileKey('line-1')), '2 Zwiebel');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a tile: "Optionen", "Nicht wiegen", then "Doch wiegen" and the '
      'tile reads as before', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    await openGuide(tester, harness, assignedRecipe(), 1);
    final onion = find.byKey(KochmodusStepTiles.tileKey('line-1'));
    final before = joined(tester, onion);

    await tester.tap(onion);
    await harness.idle(tester);
    await tapLineEntry(tester, harness, 'Nicht wiegen');
    expect(joined(tester, onion), contains('nicht gewogen'));

    await tester.tap(onion);
    await harness.idle(tester);
    await tapLineEntry(tester, harness, 'Doch wiegen');

    expect(joined(tester, onion), before);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
