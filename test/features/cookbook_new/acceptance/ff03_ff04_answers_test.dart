// FF3 and FF4: "Ja" takes a photo and makes it the recipe picture; "Später"
// changes nothing at the recipe.
//
// Not testable here: that "Jetzt essen" and the other buttons of the page
// keep working while the photo uploads (they belong to Paket 2's page), and
// that the offer comes again when the meal is logged (diary RF1 tests it).
//
// Red for the right reason today: the card does not exist (the file does not
// compile until the builder adds it).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ff_card_harness.dart';
import 'ki_harness.dart';

Future<PictureStage> _openCard(WidgetTester tester) async {
  final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
  stage.ai.fails = true;
  await stage.start(tester);
  await pumpCardAlone(tester, stage, 'r1');
  expect(photoCard, findsOneWidget, reason: 'precondition: the card shows');
  return stage;
}

void main() {
  testWidgets('FF3: "Ja" with a photo: it becomes the recipe picture and the '
      'card goes away', (tester) async {
    final stage = await _openCard(tester);

    await tapJa(tester, stage);

    expect(photoCard, findsNothing);
    expect(hasOwnPhoto(stage.stored('r1')), isTrue);
    expect(stage.fakes.storage.uploads, isNotEmpty, reason: 'uploaded');
    await stage.finish(tester);
  });

  testWidgets('FF3: the upload fails: the card stays, says it in itself and '
      'offers to try again; no snackbar, no window', (tester) async {
    final stage = await _openCard(tester);
    stage.fakes.storage.uploadError = Exception('no network');

    await tapJa(tester, stage);

    expect(photoCard, findsOneWidget);
    expect(
      find.descendant(of: photoCard, matching: saveFailedLine),
      findsOneWidget,
    );
    expect(retryButton, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(hasOwnPhoto(stage.stored('r1')), isFalse);

    stage.fakes.storage.uploadError = null;
    await tester.tap(retryButton);
    await stage.pumpWork(tester);
    expect(photoCard, findsNothing, reason: 'the retry saved the photo');
    expect(hasOwnPhoto(stage.stored('r1')), isTrue);
    await stage.finish(tester);
  });

  testWidgets('FF3: the gallery is closed without a photo: the card stays '
      'as it was and nothing changes', (tester) async {
    final stage = await _openCard(tester);
    stage.fakes.picker.bytes = null;

    await tapJa(tester, stage);

    expect(photoCard, findsOneWidget);
    expect(saveFailedLine, findsNothing);
    expect(stage.fakes.storage.uploads, isEmpty);
    expect(hasOwnPhoto(stage.stored('r1')), isFalse);
    await stage.finish(tester);
  });

  testWidgets('FF4: "Später" takes the card away; the recipe keeps its '
      'picture and nothing is uploaded', (tester) async {
    final stage = await _openCard(tester);
    final before = stage.stored('r1');

    await tester.tap(laterButton);
    await stage.pumpWork(tester);

    expect(photoCard, findsNothing);
    expect(stage.stored('r1'), before);
    expect(stage.fakes.storage.uploads, isEmpty);
    await stage.finish(tester);
  });
}
