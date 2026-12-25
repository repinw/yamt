import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'version_assignment_harness.dart';

// F22: a cooking of a Fassung uses that Fassung's step assignment, not the
// Original's. The page is the cooking page of the stored run (target run).
void main() {
  late KochmodusCookingHarness harness;
  late FakeVersionAssignments ai;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    ai = FakeVersionAssignments();
  });

  Future<void> open(
    WidgetTester tester, {
    required String? versionId,
    required int at,
  }) async {
    await harness.store(tester, cooking(versionId, at));
    await harness.pumpRun(tester, 'recipe-t1', locale: const Locale('de'));
    await harness.idle(tester);
  }

  testWidgets("F22: the steps of a Fassung show the tiles of the Fassung's "
      'assignment, at the right line, with fewer lines than the Original', (
    tester,
  ) async {
    await prepare(tester, harness, ai, saved: fassung());
    await open(tester, versionId: fassungId, at: 1);

    expect(sentence(fassungSteps[1]), findsOneWidget);
    expect(find.byKey(tileKey('line-2')), findsOneWidget);
    expect(find.byKey(tileKey('line-1')), findsNothing);
    expect(allTiles, findsOneWidget);
    expect(ai.calls, 0);

    await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
    await harness.idle(tester);

    expect(sentence(fassungSteps[2]), findsOneWidget);
    expect(find.byKey(tileKey('line-0')), findsOneWidget);
    expect(allTiles, findsOneWidget);
  });

  testWidgets('F22: a Fassung without an assignment: the app asks once for '
      'the Fassung, the answer lands on the Fassung only', (tester) async {
    final recipeBefore = original();
    await prepare(tester, harness, ai, saved: fassung(assigned: false));
    await open(tester, versionId: fassungId, at: 0);
    await harness.idle(tester);

    expect(ai.calls, 1);
    expect(ai.asked.single.lines, fassungLines);
    expect(ai.asked.single.steps, fassungSteps);
    final saved = await tester.runAsync(
      () => versionsOf(harness).load(fassungId),
    );
    expect(saved!.assignment, isNotNull);
    expect(harness.cook.templates.templates.single, recipeBefore);
  });

  testWidgets('F22: the Fassung was deleted while cooking: the steps show '
      'without tiles, no AI call, cooking goes on', (tester) async {
    await prepare(tester, harness, ai);
    await open(tester, versionId: fassungId, at: 1);

    expect(sentence(fassungSteps[1]), findsOneWidget);
    expect(allTiles, findsNothing);
    expect(ai.calls, 0);

    await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
    await harness.idle(tester);

    expect(sentence(fassungSteps[2]), findsOneWidget);
    expect(allTiles, findsNothing);
    expect(ai.calls, 0);
  });

  testWidgets("F22: a cooking of the Original keeps the Original's "
      'assignment and asks nothing, also when the recipe has Fassungen', (
    tester,
  ) async {
    await prepare(tester, harness, ai, saved: fassung(assigned: false));
    await open(tester, versionId: null, at: 1);

    expect(sentence(noodleSteps[1]), findsOneWidget);
    for (var line = 1; line <= 4; line++) {
      expect(find.byKey(tileKey('line-$line')), findsOneWidget);
    }
    expect(allTiles, findsNWidgets(4));
    expect(ai.calls, 0);
  });
}
