// BI4 (rows that need no other package): a Rezeptidee saved with its picture
// gives an AI picture and no further call; a link import with a picture gives
// an own photo and no call. KI3: a Rezeptidee whose picture failed counts one
// try and gets its picture on a later day.
//
// Red for the right reason today: the saved idea's picture is written blindly
// to `imageUrl` and no later day retries it; a link import is asked for an AI
// picture.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/ai_chef/presentation/widgets/'
    'ai_chef_sheet/ai_chef_setup_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_idea_sheet.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

import '../../../helpers/fake_ai_chef.dart' show recipeIdeaAnswer;
import 'ki_harness.dart';

/// Saves the idea "Tomatenpasta" from the menu "Rezept" > "Rezeptidee".
Future<String> _saveIdea(WidgetTester tester, PictureStage stage) async {
  stage.fakes.ideaAnswer = recipeIdeaAnswer();
  await stage.start(tester);
  await stage.app.openNewRecipeMenu(tester);
  await stage.app.tapText(tester, 'Rezeptidee');
  await tester.tap(find.byKey(AiChefSetupView.generateKey));
  await stage.app.settle(tester);
  await tester.tap(find.byKey(RecipeIdeaSheet.saveKey));
  await stage.pumpWork(tester);
  return stage.app.saved('Tomatenpasta')!.id;
}

class _Importer extends PreparedMealRecipeImporter {
  new();

  @override
  Future<PreparedMealRecipeImport?> importRecipe(
    String recipeUrl, {
    String? localeName,
  }) async => PreparedMealRecipeImport(
    recipeUrl: recipeUrl,
    title: 'Omas Suppe',
    servings: 2,
    ingredients: const ['200 g Mehl', '1 Zwiebel'],
    instructions: const ['Kochen.'],
    instructionsPreview: const ['Kochen.'],
    imageUrl: 'https://example.test/import.jpg',
  );
}

void main() {
  testWidgets('BI4: a Rezeptidee saved with its picture has an AI picture '
      'and the AI is not asked again', (tester) async {
    final stage = await PictureStage.open();
    final id = await _saveIdea(tester, stage);

    expect(stage.ai.calls, 1, reason: 'the idea made its own picture');
    expect(stage.stored(id).imageUrl, isNotNull);
    expect(hasOwnPhoto(stage.stored(id)), isFalse, reason: 'an AI picture');

    stage.wait(const Duration(days: 3));
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'no further call');
    await stage.showKochbuch(tester);
    expect(rowPhotoUrl(id), aiPictureUrl(id));
    await stage.finish(tester);
  });

  testWidgets('KI3: a Rezeptidee whose picture failed counts one try, is not '
      'asked on the same day, and gets its picture on a later day', (
    tester,
  ) async {
    final stage = await PictureStage.open();
    stage.ai.fails = true;
    final id = await _saveIdea(tester, stage);
    expect(stage.ai.calls, 1, reason: 'the idea tried once');
    expect(stage.stored(id).imageUrl, isNull);

    stage.wait(const Duration(hours: 1));
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'one try a day');

    stage.ai.fails = false;
    stage.wait(const Duration(hours: 30));
    await stage.start(tester);
    await stage.showKochbuch(tester);

    expect(stage.ai.calls, 2, reason: 'the second try, on a later day');
    expect(rowPhotoUrl(id), aiPictureUrl(id));
    await stage.finish(tester);
  });

  testWidgets('BI4: a link import with a picture gives an own photo and the '
      'AI is not asked', (tester) async {
    final stage = await PictureStage.open();
    stage.extra = [
      preparedMealRecipeImporterProvider.overrideWithValue(_Importer()),
    ];
    await stage.start(tester);
    final de = AppLocalizationsDe();

    await stage.app.openNewRecipeMenu(tester);
    await stage.app.tapText(tester, 'Aus Link');
    await tester.enterText(
      find
          .widgetWithText(TextField, de.preparedMealTemplateRecipeUrlLabel)
          .first,
      'https://example.com/rezepte/suppe',
    );
    final send = find.widgetWithText(
      FilledButton,
      de.preparedMealTemplateCreateFromRecipeAction,
    );
    await tester.ensureVisible(send);
    await tester.tap(send);
    await stage.pumpWork(tester);
    // The link flow ends in the review of the read recipe; its button saves.
    await stage.app.tapText(tester, 'Als Rezept speichern');
    await stage.pumpWork(tester);

    final saved = stage.app.saved('Omas Suppe')!;
    expect(hasOwnPhoto(saved), isTrue, reason: 'the import photo is own');
    stage.wait(const Duration(days: 3));
    await stage.start(tester);
    expect(stage.ai.calls, 0);
    await stage.finish(tester);
  });
}
