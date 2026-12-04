// B6: recipe cards claim nothing about the Vorrat.
//
// Red for the right reason: today a recipe card without a cook run reads
// "Alles da", and one whose cook run assigned some lines reads "N fehlen".
import 'package:flutter_test/flutter_test.dart';

import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

void main() {
  final recipe = savedRecipe(name: 'Nudelsalat');

  Future<void> expectNoClaim(CookbookAcceptance app) async {
    // The page has loaded: the card of the recipe stands there.
    expect(find.text('Nudelsalat'), findsOneWidget);
    expect(find.text('Alles da'), findsNothing);
    expect(find.textContaining('fehl'), findsNothing);
  }

  testWidgets('B6: the Vorrat holds a food of the same name for every line', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('s1', 'Nudeln'), stockNamed('s2', 'Mais')],
    );
    await app.start(tester);

    await expectNoClaim(app);
  });

  testWidgets('B6: the Vorrat holds none of the recipe foods', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('s1', 'Butter')],
    );
    await app.start(tester);

    await expectNoClaim(app);
  });

  testWidgets('B6: the Vorrat is empty', (tester) async {
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    await app.start(tester);

    await expectNoClaim(app);
  });

  testWidgets('B6: the cook chose a Vorrat item for some lines', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('s1', 'Nudeln')],
    );
    await tester.runAsync(
      () => app.kitchen.start(
        withoutPicture(
          buildCookRun(
            recipeId: 'recipe-1',
            lines: [
              textLine(
                'line-0',
                '200 g Nudeln',
                settlement: assigned({'s1': 200}),
              ),
              textLine('line-1', '1 Dose Mais'),
            ],
          ),
        ),
      ),
    );
    await app.start(tester);

    await expectNoClaim(app);
  });
}
