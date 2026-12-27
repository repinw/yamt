// FF1 and FF2: the card asks for a photo of the recipe, and when it shows.
// KI8: an AI picture is no photo for the question. The card is pumped alone.
//
// Not testable here: "Frei kochen" without "Ins Kochbuch" (no recipe, Paket
// 2 shows no card), the place on "Guten Appetit", and "Ja" and "Später"
// looking weaker than "Jetzt essen" (phone only). A recipe saved from
// "Frei kochen" or "Gekocht" with "Ins Kochbuch", and a version "Scharf",
// reach the card as a recipe id of a recipe without an own photo: the first
// test.
//
// Red for the right reason today: the card does not exist, the file does not
// compile (named in ff_card_harness.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ff_card_harness.dart';
import 'ki_harness.dart';

void main() {
  testWidgets('FF1: the card reads the two sentences with "Ja" and "Später", '
      'in the page and not in a window', (tester) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    await stage.start(tester);
    await pumpCardAlone(tester, stage, 'r1');

    expect(photoCard, findsOneWidget);
    expect(find.textContaining(cardFirstSentence), findsOneWidget);
    expect(find.textContaining(cardSecondSentence), findsOneWidget);
    expect(
      find.descendant(of: photoCard, matching: find.text('Ja')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: photoCard, matching: find.text('Später')),
      findsOneWidget,
    );
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      find.descendant(of: find.byType(Scaffold), matching: photoCard),
      findsOneWidget,
      reason: 'a card in the page',
    );
    await stage.finish(tester);
  });

  testWidgets('FF2: a recipe with an own photo gets no card', (tester) async {
    final stage = await PictureStage.open(
      recipes: [pictureRecipe('r1', imageUrl: ownPhotoUrl)],
    );
    await stage.start(tester);
    await pumpCardAlone(tester, stage, 'r1');

    expect(photoCard, findsNothing);
    await stage.finish(tester);
  });

  testWidgets('FF2: "Später" takes the card away on this page; the next '
      'cooking (a new page) shows it again', (tester) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    await stage.start(tester);
    await pumpCardAlone(tester, stage, 'r1');

    await tester.tap(laterButton);
    await stage.pumpWork(tester);
    expect(photoCard, findsNothing);

    await pumpCardAlone(tester, stage, 'r1');
    expect(photoCard, findsOneWidget, reason: 'again at the next cooking');
    await stage.finish(tester);
  });

  group('KI8: an AI picture counts as no photo', () {
    testWidgets('only an AI picture: the card shows', (tester) async {
      final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
      await stage.start(tester);
      expect(stage.ai.calls, 1, reason: 'precondition: the AI picture exists');
      await pumpCardAlone(tester, stage, 'r1');

      expect(photoCard, findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('only the four ingredients: the card shows', (tester) async {
      final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
      stage.ai.fails = true;
      await stage.start(tester);
      await pumpCardAlone(tester, stage, 'r1');

      expect(photoCard, findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('a recipe whose picture is the AI picture address: the card '
        'shows', (tester) async {
      final stage = await PictureStage.open(
        recipes: [pictureRecipe('r1', imageUrl: aiPictureUrl('r1'))],
      );
      stage.ai.fails = true;
      await stage.start(tester);
      await pumpCardAlone(tester, stage, 'r1');

      expect(photoCard, findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('an own photo and an AI picture: no card', (tester) async {
      final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
      await stage.start(tester);
      await stage.app.templates.update(
        'r1',
        (latest) => latest.copyWith(imageUrl: ownPhotoUrl),
      );
      await pumpCardAlone(tester, stage, 'r1');

      expect(photoCard, findsNothing);
      await stage.finish(tester);
    });
  });
}
