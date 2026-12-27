// BI4: every way a photo comes to the recipe makes it the recipe picture and
// counts as the own photo (so the AI is never asked for that recipe).
//
// Driven here: "Foto" on the guided page of a new recipe (T1), "Foto" on the
// edit page (E1), and a recipe photo saved before this package. Not driven
// (see the report): a link import with a picture, the photo question and the
// photo offer (FF3, RF1 test their own), a photo given in the Vorrat to a
// cooked meal, and the Rezeptidee rows (they need the AI recipe template).
//
// Red for the right reason today: for the edit page the AI picture is made
// and shown instead of the photo; for a new recipe the AI is asked although
// a photo was given.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_name_step.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_photo_button.dart';

import 'acceptance_harness.dart';
import 'ki_harness.dart';

Future<void> _addPhoto(
  WidgetTester tester,
  PictureStage stage,
  Key button,
) async {
  await tester.tap(find.byKey(button));
  await stage.app.settle(tester);
  await stage.app.tapText(tester, 'Bild hinzufügen');
}

void main() {
  testWidgets('BI4: a photo given on the guided page of a new recipe is its '
      'picture; the AI is not asked', (tester) async {
    final stage = await PictureStage.open();
    await stage.start(tester);
    await stage.app.startTyping(tester);
    await stage.app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
    await _addPhoto(tester, stage, RecipeGuidedNameStep.photoKey);
    await stage.app.tapText(tester, 'Weiter zu den Zutaten');
    await stage.app.typeInto(tester, 'z. B. 1 Zwiebel', '200 g Nudeln');
    await stage.app.tapLabel(tester, 'Zutat hinzufügen');
    await stage.app.tapText(tester, 'Weiter zur Zubereitung');
    await stage.app.tapText(tester, 'Ohne Anleitung speichern');
    await stage.pumpWork(tester);

    final saved = stage.app.saved('Nudelsalat')!;
    expect(hasOwnPhoto(saved), isTrue, reason: 'the photo is the picture');
    expect(stage.ai.calls, 0, reason: 'it counts as an own photo');
    await stage.finish(tester);
  });

  testWidgets('BI4: a photo given on the edit page replaces the AI picture '
      'and the AI is not asked again', (tester) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'precondition: the AI picture exists');

    await openEditPage(tester, stage.app, 'r1');
    await _addPhoto(tester, stage, RecipePhotoButton.photoKey);
    // "Weiter" saves name and photo at once (E1).
    await stage.app.tapText(tester, 'Weiter');
    await stage.pumpWork(tester);
    expect(hasOwnPhoto(stage.stored('r1')), isTrue);

    await stage.showKochbuch(tester);
    stage.wait(const Duration(days: 3));
    await stage.start(tester);
    await stage.showKochbuch(tester);

    expect(stage.ai.calls, 1, reason: 'no new AI picture for it');
    await stage.finish(tester);
  });
}
