import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'version_assignment_harness.dart';

// F22: when the AI could not assign the steps of a Fassung, the cooking goes
// on without tiles and the app does not ask again for it while it is open.
void main() {
  testWidgets('F22: a failed ask for the steps of a Fassung is not repeated '
      'while the cook goes through the steps', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    final ai = FakeVersionAssignments()..failure = Exception('offline');
    await prepare(tester, harness, ai, saved: fassung(assigned: false));
    await harness.store(tester, cooking(fassungId, 0));
    await harness.pumpRun(tester, 'recipe-t1', locale: const Locale('de'));
    await harness.idle(tester);
    expect(ai.calls, 1);
    expect(allTiles, findsNothing, reason: 'No tiles without an assignment.');

    // The cook goes on through the steps.
    await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
    await harness.idle(tester);

    expect(ai.calls, 1, reason: 'The failed ask is not repeated.');
    expect(allTiles, findsNothing);
  });
}
