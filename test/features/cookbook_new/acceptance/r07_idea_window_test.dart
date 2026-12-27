// R7: the Rezeptidee window shows no check by name.
//
// Red for the right reason: today the window puts a check before each
// ingredient line whose food the Vorrat holds by name ("Nudeln", "Mais").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_idea_sheet.dart';

import 'acceptance_harness.dart';
import 'picture_fakes.dart' show fakeImageGeneratorOverride;

void main() {
  testWidgets('R7: no ingredient row shows a check, "da", or "fehlt"', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      stock: [stockNamed('n', 'Nudeln'), stockNamed('m', 'Mais')],
    );
    app.extraOverrides = [...app.extraOverrides, fakeImageGeneratorOverride()];
    await app.start(tester);
    final idea = (
      recipe: savedRecipe(id: 'idea'),
      imagePrompt: 'Ein Nudelsalat',
    );
    RecipeIdeaSheet.show(
      tester.element(find.byType(CookbookPage)),
      idea: idea,
      onSaving: (_) {},
    ).ignore();
    await app.settle(tester);

    final sheet = find.byType(RecipeIdeaSheet);
    expect(sheet, findsOneWidget);
    expect(find.textContaining('Nudeln', findRichText: true), findsOneWidget);
    expect(find.textContaining('Mais', findRichText: true), findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.byIcon(Icons.check_rounded)),
      findsNothing,
    );
    for (final text in textsIn(tester, sheet)) {
      expect(
        RegExp(r'\b(da|fehlt)\b').hasMatch(text),
        isFalse,
        reason: 'The window claims "da" or "fehlt": "$text".',
      );
    }
  });
}
