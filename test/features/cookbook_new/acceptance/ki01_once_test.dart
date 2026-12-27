// KI1: a recipe without an own photo gets one AI picture by itself, once per
// recipe; the money rule is that the AI is never asked a second time.
//
// Red for the right reason today: nothing asks the AI, so `ai.calls` stays 0
// and no row shows a picture.
import 'package:flutter_test/flutter_test.dart';

import 'ki_harness.dart';

void main() {
  testWidgets('KI1: a typed recipe without a photo is sent to the AI once, '
      'the four ingredients show until the picture arrives, then every place '
      'shows it', (tester) async {
    final stage = await PictureStage.open();
    await stage.start(tester);
    stage.ai.holdNext();
    await stage.app.typeWholeRecipe(tester);

    await stage.app.tapText(tester, 'Ohne Anleitung speichern');
    await stage.pumpWork(tester);

    final id = stage.app.saved('Nudelsalat')!.id;
    await stage.showKochbuch(tester);
    expect(stage.ai.calls, 1, reason: 'the AI is asked without my doing');
    expect(rowPhotoUrl(id), isNull, reason: 'until it arrives: ingredients');

    stage.ai.release();
    await stage.pumpWork(tester);

    await stage.showKochbuch(tester);
    expect(stage.ai.calls, 1);
    final inRow = rowPhotoUrl(id);
    expect(inRow, isNotNull, reason: 'the row shows the picture');
    await stage.app.openRecipe(tester, id);
    expect(headPhotoUrl(), inRow, reason: 'same picture on the page');
    await stage.finish(tester);
  });

  testWidgets('KI1: once the picture is there the AI is not asked again, not '
      'for an edit, a second start, or a start on a later day', (tester) async {
    final recipe = pictureRecipe('r1', name: 'Linsensuppe');
    final stage = await PictureStage.open(recipes: [recipe]);
    await stage.start(tester);
    expect(stage.ai.calls, 1);
    expect(rowPhotoUrl('r1'), aiPictureUrl('r1'));
    expect(hasOwnPhoto(stage.stored('r1')), isFalse, reason: 'an AI picture');

    // The name, the lines and the steps change.
    await stage.app.templates.update(
      'r1',
      (latest) => latest.copyWith(
        name: 'Linsensuppe scharf',
        recipeIngredients: ['2 Zwiebeln', ...latest.recipeIngredients],
        recipeInstructions: ['Alles kochen'],
      ),
    );
    await stage.pumpWork(tester);
    await stage.start(tester);
    stage.wait(const Duration(days: 3));
    await stage.start(tester);

    expect(stage.ai.calls, 1, reason: 'one paid picture per recipe');
    expect(rowPhotoUrl('r1'), isNotNull);
    await stage.finish(tester);
  });

  testWidgets('KI1: a recipe with an own photo is never sent to the AI', (
    tester,
  ) async {
    final stage = await PictureStage.open(
      recipes: [pictureRecipe('r1', imageUrl: ownPhotoUrl)],
    );
    await stage.start(tester);
    stage.wait(const Duration(days: 3));
    await stage.start(tester);

    expect(stage.ai.calls, 0);
    expect(rowPhotoUrl('r1'), ownPhotoUrl);
    await stage.finish(tester);
  });

  testWidgets('KI1: a phone with an older app version saves the recipe again: '
      'no second picture is made, the picture made is shown again', (
    tester,
  ) async {
    final recipe = pictureRecipe('r1');
    final stage = await PictureStage.open(recipes: [recipe]);
    await stage.start(tester);
    expect(stage.ai.calls, 1);
    final made = rowPhotoUrl('r1');
    expect(made, isNotNull);

    // The older app writes the recipe as it knew it: nothing of this package.
    await stage.app.templates.save(recipe);
    await stage.pumpWork(tester);
    stage.wait(const Duration(days: 3));
    await stage.start(tester);

    expect(stage.ai.calls, 1, reason: 'still no second paid picture');
    expect(rowPhotoUrl('r1'), made, reason: 'the picture is found again');
    await stage.finish(tester);
  });
}
