// KI2: two phones of one household make only one picture.
//
// The fake Firestore runs a transaction without isolation, so a truly
// simultaneous start cannot be tested; the test starts the second phone
// while the call of the first one is still running, which is what the
// reservation of the recipe must hold against.
//
// Red for the right reason today: no phone asks the AI, `ai.calls` is 0.
import 'package:flutter_test/flutter_test.dart';

import 'ki_harness.dart';

void main() {
  testWidgets('KI2: the second phone asks nothing while the first one makes '
      'the picture; both show it afterwards', (tester) async {
    final stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    stage.ai.holdNext();

    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'the first phone asks');

    // The partner's phone: the same recipe appears, the call still runs.
    await stage.start(tester, another: true);
    expect(stage.ai.calls, 1, reason: 'the second phone asks nothing');

    stage.ai.release();
    await stage.pumpWork(tester);
    await stage.showKochbuch(tester);

    expect(stage.ai.calls, 1, reason: 'the AI was asked once in all');
    expect(rowPhotoUrl('r1'), isNotNull, reason: 'the second phone shows it');
    await stage.finish(tester);
  });
}
