// KI5: an own photo always wins and is never overwritten, also when it comes
// while the picture is being made. KI6: without network nothing is tried.
// (Own photos arrive here through the household's recipe, as the partner's
// phone or an import writes them; BI4 drives the editor.)
//
// Red for the right reason today: the AI is never asked (KI6 and the rows
// that need a picture made), or the picture that arrives later replaces the
// photo.
import 'package:flutter_test/flutter_test.dart';

import 'ki_harness.dart';

void main() {
  testWidgets('KI5: a photo that comes while the picture is made stays; the '
      'late picture is not shown and does not replace it', (tester) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    stage.ai.holdNext();
    await stage.start(tester);
    expect(stage.ai.calls, 1);

    // The partner adds a photo on their phone.
    await stage.app.templates.update(
      'r1',
      (latest) => latest.copyWith(imageUrl: ownPhotoUrl),
    );
    await stage.pumpWork(tester);
    stage.ai.release();
    await stage.pumpWork(tester);
    await stage.showKochbuch(tester);

    expect(rowPhotoUrl('r1'), ownPhotoUrl);
    expect(stage.stored('r1').imageUrl, ownPhotoUrl, reason: 'not replaced');
    await stage.finish(tester);
  });

  testWidgets('KI5: a photo given to a recipe that has an AI picture wins, '
      'and the AI is never asked for a new one', (tester) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    await stage.start(tester);
    await stage.showKochbuch(tester);
    expect(rowPhotoUrl('r1'), isNotNull);
    expect(rowPhotoUrl('r1'), isNot(ownPhotoUrl));

    await stage.app.templates.update(
      'r1',
      (latest) => latest.copyWith(imageUrl: ownPhotoUrl),
    );
    await stage.pumpWork(tester);
    stage.wait(const Duration(days: 3));
    await stage.start(tester);
    await stage.showKochbuch(tester);

    expect(rowPhotoUrl('r1'), ownPhotoUrl);
    expect(stage.ai.calls, 1, reason: 'no new AI picture for it');
    await stage.finish(tester);
  });

  testWidgets('KI6: without network the four ingredients show, nothing is '
      'asked; when the network comes back the picture is asked for', (
    tester,
  ) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    stage.fakes.connectivity.goOffline();
    await stage.start(tester);
    await stage.showKochbuch(tester);

    expect(stage.ai.calls, 0);
    expect(rowPhotoUrl('r1'), isNull);

    stage.fakes.connectivity.goOnline();
    await tester.pump(const Duration(seconds: 3));
    await stage.pumpWork(tester);

    expect(stage.ai.calls, 1, reason: 'asked as soon as the network is back');
    expect(rowPhotoUrl('r1'), isNotNull);
    await stage.finish(tester);
  });

  testWidgets('KI5: when the own photo is gone again the AI picture shows '
      'again, without a new call', (tester) async {
    final recipe = pictureRecipe('r1');
    final stage = await PictureStage.open(recipes: [recipe]);
    await stage.start(tester);
    expect(stage.ai.calls, 1);
    await stage.app.templates.update(
      'r1',
      (latest) => latest.copyWith(imageUrl: ownPhotoUrl),
    );
    await stage.pumpWork(tester);

    // The photo is removed: the recipe is as it was before any picture.
    await stage.app.templates.save(recipe);
    await stage.pumpWork(tester);
    stage.wait(const Duration(days: 3));
    await stage.start(tester);
    await stage.showKochbuch(tester);

    expect(rowPhotoUrl('r1'), aiPictureUrl('r1'));
    expect(stage.ai.calls, 1, reason: 'the picture made is found again');
    await stage.finish(tester);
  });
}
