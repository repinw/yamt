// KI3: a failed picture is not tried again and again: three tries at most,
// one per day; a try that never ends counts after 10 minutes. One test per
// row of the table.
//
// Red for the right reason today: the first try is never made, so the first
// expectation `ai.calls == 1` fails.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ki_harness.dart';
import 'picture_fakes.dart';

const _later = Duration(hours: 30);

void main() {
  late PictureStage stage;

  Future<void> open(WidgetTester tester) async {
    stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    stage.ai.fails = true;
    await stage.start(tester);
  }

  testWidgets('KI3: a failed try is not repeated on the same day, but once on '
      'a later day; no error interrupts me', (tester) async {
    await open(tester);
    expect(stage.ai.calls, 1);
    await stage.showKochbuch(tester);
    expect(rowPhotoUrl('r1'), isNull, reason: 'the four ingredients show');
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);

    stage.wait(const Duration(hours: 1));
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'same day: not again');

    stage.wait(_later);
    await stage.start(tester);
    expect(stage.ai.calls, 2, reason: 'a later day: once more');
    stage.wait(const Duration(hours: 1));
    await stage.start(tester);
    expect(stage.ai.calls, 2, reason: 'the same later day: not again');
    await stage.finish(tester);
  });

  testWidgets('KI3: three tries failed: never again', (tester) async {
    await open(tester);
    for (var day = 0; day < 2; day++) {
      stage.wait(_later);
      await stage.start(tester);
    }
    expect(stage.ai.calls, 3);

    for (final gap in const [_later, Duration(days: 30), Duration(days: 400)]) {
      stage.wait(gap);
      await stage.start(tester);
    }
    expect(stage.ai.calls, 3, reason: 'a fourth try is never made');
    await stage.finish(tester);
  });

  testWidgets('KI3: failed tries still count after an older app version '
      'saved the recipe again', (tester) async {
    final recipe = pictureRecipe('r1');
    stage = await PictureStage.open(recipes: [recipe]);
    stage.ai.fails = true;
    await stage.start(tester);
    for (var day = 0; day < 2; day++) {
      stage.wait(_later);
      await stage.start(tester);
    }
    expect(stage.ai.calls, 3);

    await stage.app.templates.save(recipe);
    stage.wait(_later);
    await stage.start(tester);

    expect(stage.ai.calls, 3, reason: 'the three tries are not forgotten');
    await stage.finish(tester);
  });

  testWidgets('KI3: a try that never ends (the app was closed during the '
      'call) counts as one failed try after 10 minutes', (tester) async {
    stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    stage.ai.holdNext();
    await stage.start(tester);
    expect(stage.ai.calls, 1);
    await stage.stop(tester);
    stage.ai.fails = true;

    stage.wait(const Duration(minutes: 11));
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'one try a day, also after 10 minutes');

    for (var day = 0; day < 2; day++) {
      stage.wait(_later);
      await stage.start(tester);
    }
    expect(stage.ai.calls, 3, reason: 'the hung try was the first of three');

    stage.wait(_later);
    await stage.start(tester);
    expect(stage.ai.calls, 3);
    await stage.finish(tester);
  });

  testWidgets('KI3: without network nothing is asked and no try is counted; '
      'once the network is back the first try is made', (tester) async {
    stage = await PictureStage.open(recipes: [pictureRecipe('r1')]);
    stage.fakes.connectivity.goOffline();
    stage.ai.fails = true;
    for (var day = 0; day < 4; day++) {
      await stage.start(tester);
      stage.wait(_later);
    }
    expect(stage.ai.calls, 0, reason: 'offline phones ask nothing');

    stage.fakes.connectivity.goOnline();
    await stage.start(tester);
    await tester.pump(const Duration(seconds: 3));
    await stage.pumpWork(tester);

    expect(stage.ai.calls, 1, reason: 'not a try before, so the first now');
    await stage.finish(tester);
  });

  testWidgets('KI3: Wi-Fi without internet: the claim fails and no try is '
      'counted', (tester) async {
    final firestore = FlakyFirestore();
    stage = await PictureStage.open(
      recipes: [pictureRecipe('r1')],
      firestore: firestore,
    );
    stage.ai.fails = true;
    firestore.offline = true;
    await stage.start(tester);
    expect(stage.ai.calls, 0, reason: 'the claim failed, nothing is paid');

    firestore.offline = false;
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'still the first try, the same day');
    await stage.finish(tester);
  });
}
