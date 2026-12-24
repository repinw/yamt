import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_async_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/controllers/slow_cook_runs.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';

// K53: "Dieses Kochen gibt es nicht mehr." never shows for a cooking that
// exists. Phone test 2026-12-24: right after the first "Hab ich" of a new
// recipe the page said so for about a second.
//
// What these tests do, and do not do (the cause on the phone is not proven):
// the page is driven through the real repository (fake_cloud_firestore),
// whose list of cookings, for a short moment right after an answer, lacks
// the cooking that the answer stored. That is the suspicion; the real source
// of such a list is not known. The tests say what the page must do then.
const _runId = 'recipe-t1';

/// The household's cooking list, with one list that lacks the cooking right
/// after the cooking appears, held until [release].
class _FlickeringRuns extends SlowCookRuns {
  _FlickeringRuns(super.inner);

  /// Whether the next list that holds a cooking is followed by an empty one.
  bool armed = false;

  /// Lets the list with the cooking come back.
  final _gate = Completer<void>();

  void release() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Stream<List<CookRun>> watchAll() async* {
    await for (final runs in inner.watchAll()) {
      yield runs;
      if (armed && runs.isNotEmpty) {
        armed = false;
        yield const <CookRun>[];
        await _gate.future;
        yield runs;
      }
    }
  }
}

void main() {
  late KochmodusCookingHarness harness;
  late _FlickeringRuns runs;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    addRecipe(harness, kochmodusRecipe());
    runs = harness.runsOverride = _FlickeringRuns(harness.cook.runs);
  });

  Future<void> open(WidgetTester tester) => openPage(
    tester,
    harness,
    const KochmodusAssignPage(recipeId: 't1'),
    alarmsListened: true,
  );

  // About 400 ms of frames, with the held list released after 300 ms. The
  // text must be absent at every frame, not only at the end.
  Future<void> watchNeverGone(WidgetTester tester) async {
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      expect(
        find.byKey(KochmodusAsyncView.goneBackKey),
        findsNothing,
        reason: 'frame $frame',
      );
      if (frame == 15) runs.release();
    }
    await harness.idle(tester);
  }

  testWidgets('K53: the first answer of a new recipe never shows "gone"', (
    tester,
  ) async {
    await open(tester);
    runs.armed = true;

    await tester.tap(find.byKey(KochmodusCardAnswers.ignoreKey));
    await watchNeverGone(tester);

    // The page stays on "Vorbereiten" with the line answered.
    expect(find.byType(KochmodusAssignPage), findsOneWidget);
    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsNothing);
    expect(find.byKey(KochmodusAssignStep.cardKey), findsOneWidget);
    final run = await tester.runAsync(() => harness.cook.storedRun(_runId));
    expect(run!.lineOf('line-0')!.settlement, isA<LineIgnored>());
  });

  testWidgets('K53: a later answer never shows "gone"', (tester) async {
    await harness.store(
      tester,
      buildCookRun(
        step: CookRunStep.assign,
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        lines: [
          textLine('line-0', '500 g Hackfleisch'),
          textLine('line-1', '200 g Karotten'),
        ],
      ),
    );
    await open(tester);
    runs.armed = true;

    await tester.tap(find.byKey(KochmodusCardAnswers.ignoreKey));
    await watchNeverGone(tester);

    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsNothing);
    final run = await tester.runAsync(() => harness.cook.storedRun(_runId));
    expect(run!.lineOf('line-0')!.settlement, isA<LineIgnored>());
  });

  testWidgets('K53: a cooking finished or discarded on another phone '
      'still says "gone"', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(KochmodusCardAnswers.ignoreKey));
    await harness.idle(tester);
    runs.release();
    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsNothing);

    await tester.runAsync(() => harness.cook.removeRun(_runId));
    await harness.idle(tester);

    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsOneWidget);
  });
}
