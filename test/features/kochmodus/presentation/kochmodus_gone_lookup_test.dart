import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_async_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../kochmodus_fixtures.dart';
import 'controllers/slow_cook_runs.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_page_harness.dart';

/// The household's cooking list; every list that holds the cooking is followed
/// by one without it, and the answer of `load` is set by the test.
class _LookupRuns extends SlowCookRuns {
  _LookupRuns(super.inner);

  /// Set: `load` throws.
  bool loadFails = false;

  /// Set: `load` says the cooking does not exist, once [loadGate] opens.
  bool loadSaysGone = false;

  /// `load` waits for it, when set.
  Completer<void>? loadGate;

  /// The list that brings the cooking back after the empty one.
  final backInList = Completer<void>();

  /// Whether the next list that holds a cooking is followed by an empty one.
  bool flicker = false;

  @override
  Stream<List<CookRun>> watchAll() async* {
    await for (final runs in inner.watchAll()) {
      yield runs;
      if (flicker && runs.isNotEmpty) {
        flicker = false;
        yield const <CookRun>[];
        await backInList.future;
        yield runs;
      }
    }
  }

  @override
  Future<CookRun?> load(String id) async {
    await loadGate?.future;
    if (loadFails) throw StateError('offline');
    if (loadSaysGone) return null;
    return super.load(id);
  }
}

void main() {
  late KochmodusCookingHarness harness;
  late _LookupRuns runs;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    addRecipe(harness, kochmodusRecipe());
    runs = harness.runsOverride = _LookupRuns(harness.cook.runs);
  });

  Future<void> open(WidgetTester tester) => openPage(
    tester,
    harness,
    const KochmodusAssignPage(recipeId: 't1'),
    alarmsListened: true,
  );

  Future<void> answerAndWait(WidgetTester tester) async {
    await tester.tap(find.byKey(KochmodusCardAnswers.ignoreKey));
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
    }
  }

  testWidgets('"load" throws while the list lacks the cooking: the page '
      'stays', (tester) async {
    await open(tester);
    runs
      ..loadFails = true
      ..flicker = true;

    await answerAndWait(tester);

    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsNothing);
    expect(find.byType(KochmodusAssignPage), findsOneWidget);
    runs.backInList.complete();
    await harness.idle(tester);
  });

  testWidgets('the cooking is back in the list before "load" answers "no '
      'such cooking": the page stays', (tester) async {
    await open(tester);
    runs
      ..loadSaysGone = true
      ..loadGate = Completer<void>()
      ..flicker = true;

    await answerAndWait(tester);
    runs.backInList.complete();
    await harness.idle(tester);
    runs.loadGate!.complete();
    await harness.idle(tester);

    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsNothing);
    expect(find.byType(KochmodusAssignPage), findsOneWidget);
  });

  testWidgets('"load" says no such cooking and the list still lacks it: '
      'the page ends', (tester) async {
    await open(tester);
    runs
      ..loadSaysGone = true
      ..flicker = true;

    await answerAndWait(tester);
    await harness.idle(tester);

    expect(find.byKey(KochmodusAsyncView.goneBackKey), findsOneWidget);
    runs.backInList.complete();
  });
}
