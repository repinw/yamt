import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'version_assignment_harness.dart';

// F22: the same through the target `recipe` (the page "Vorbereiten"): the
// Fassung of a stored cooking, or the one that "Vorbereiten" starts, is
// assigned once and the answer lands on the Fassung only.
void main() {
  late KochmodusCookingHarness harness;
  late FakeVersionAssignments ai;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    ai = FakeVersionAssignments();
  });

  Future<void> open(WidgetTester tester, KochmodusAssignPage page) async {
    await openPage(
      tester,
      harness,
      page,
      overrides: [
        householdDataScopeProvider.overrideWithValue(scopeOf(harness)),
      ],
    );
    await harness.idle(tester);
    await harness.idle(tester);
  }

  Future<void> expectAskedOnceForTheFassung(WidgetTester tester) async {
    expect(ai.calls, 1);
    expect(ai.asked.single.lines, fassungLines);
    final saved = await tester.runAsync(
      () => versionsOf(harness).load(fassungId),
    );
    expect(saved!.assignment, isNotNull);
  }

  testWidgets('F22: "Vorbereiten" of a stored cooking of a Fassung without an '
      'assignment: asks once for the Fassung, the recipe stays', (
    tester,
  ) async {
    final recipeBefore = original();
    await prepare(tester, harness, ai, saved: fassung(assigned: false));
    await harness.store(
      tester,
      cooking(fassungId, 0).copyWith(step: CookRunStep.assign),
    );

    await open(tester, const KochmodusAssignPage(recipeId: 't1'));

    await expectAskedOnceForTheFassung(tester);
    expect(harness.cook.templates.templates.single, recipeBefore);
  });

  testWidgets('F22: "Vorbereiten" with a shown Fassung and no cooking yet: '
      'asks once for the Fassung, the recipe stays', (tester) async {
    final recipeBefore = original();
    await prepare(tester, harness, ai, saved: fassung(assigned: false));

    await open(
      tester,
      const KochmodusAssignPage(recipeId: 't1', versionId: fassungId),
    );

    await expectAskedOnceForTheFassung(tester);
    expect(harness.cook.templates.templates.single, recipeBefore);
  });

  testWidgets('F22: "Vorbereiten" of the Original asks nothing, also when the '
      'recipe has Fassungen', (tester) async {
    await prepare(tester, harness, ai, saved: fassung(assigned: false));

    await open(tester, const KochmodusAssignPage(recipeId: 't1'));

    expect(ai.calls, 0);
  });

  testWidgets('F22: "Vorbereiten" of a Fassung that is gone asks nothing '
      'and still opens', (tester) async {
    await prepare(tester, harness, ai);

    await open(
      tester,
      const KochmodusAssignPage(recipeId: 't1', versionId: 'v-gone'),
    );

    expect(ai.calls, 0);
    expect(find.byType(KochmodusAssignPage), findsOneWidget);
  });
}
