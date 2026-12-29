// Planning does not wait for the linking of the plans: when the read of the
// plans that the linker needs does not come back, the saved message still
// comes within a short time and the plan is there. "Rückgängig" removes the
// plan, and the late run of the linker does not bring it back.
//
// The limit of "a short time" is not fixed by a criterion: the test lets 1
// second of the clock pass. A try-out on 2026-12-24 (before the builder's
// fix) shows whether it is red.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_plan_flow.dart';

import 'recipe_plan_harness.dart';

/// The repository of the plans whose reads can be held back: the read goes
/// to the database at once, but its answer comes only when [release] is
/// called, as an answer that is late does.
class _HeldPlans extends PlannedEntryRepository {
  new(PlanWorld world)
    : super(
        dataCipher: (uid: 'user-1', cipher: world.userCipher),
        firestore: world.userStore,
      );

  Completer<void>? _gate;

  /// Holds the answer of every read from now on.
  void hold() => _gate = Completer<void>();

  /// Lets the held answers come.
  void release() {
    _gate?.complete();
    _gate = null;
  }

  @override
  Future<List<CalorieEntry>> loadPlannedEntries(
    DateTime first,
    DateTime last,
  ) async {
    final gate = _gate;
    final answer = await super.loadPlannedEntries(first, last);
    if (gate != null) await gate.future;
    return answer;
  }
}

void main() {
  testWidgets('the saved message comes while the linking is held, and '
      '"Rückgängig" is not undone by the late linking', (tester) async {
    final world = await PlanWorld.open(tester);
    final held = _HeldPlans(world);
    final repository = plannedEntryRepositoryProvider.overrideWithValue(held);
    await world.start(tester, extra: [repository]);
    // A cooking: the new plan has a meal to be linked to.
    await world.cook(tester);
    await world.start(tester, extra: [repository]);
    await world.app.openRecipe(tester, 'shakshuka');
    held.hold();

    await world.openSheet(tester);
    await tester.tap(find.byKey(PlanKeys.day(24)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.submit));
    await world.app.settle(tester);
    // Long enough for the message to be in its place, and it still shows.
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.byKey(RecipePlanFlow.snackBarKey),
      findsOneWidget,
      reason: 'the message does not wait for the linking',
    );
    final plain = PlannedEntryRepository(
      dataCipher: (uid: 'user-1', cipher: world.userCipher),
      firestore: world.userStore,
    );
    Future<List<CalorieEntry>> stored() =>
        world.real(() => plain.loadPlannedEntries(dec(1), dec(31)));
    expect(await stored(), hasLength(1), reason: 'the plan is there');

    await world.app.tapText(tester, 'Rückgängig');
    expect(await stored(), isEmpty, reason: 'undone');

    held.release();
    await world.app.settle(tester);
    expect(
      await stored(),
      isEmpty,
      reason: 'the late linking does not bring the plan back',
    );
  });
}
