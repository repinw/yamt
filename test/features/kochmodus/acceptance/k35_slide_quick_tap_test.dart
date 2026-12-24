import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K35: a quick tap (finger down and up at once, nothing moves) during the
// first half of a slide by "Nächster Schritt" or "Zurück". Whatever the tap
// does, the step on the screen, the bar, "Schritt N von M" and the stored
// step agree once everything rests.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Finder sentenceOf(int n) => sentence(kochenSteps[n - 1]);

  double screenWidth(WidgetTester tester) =>
      tester.view.physicalSize.width / tester.view.devicePixelRatio;

  // The tiles of the step pages that stand on the screen, left to right.
  List<Offset> tilesOnScreen(WidgetTester tester) {
    final tiles = find.byWidgetPredicate(
      (widget) => switch (widget.key) {
        ValueKey<String>(:final value) => value.startsWith('cook-step-tile-'),
        _ => false,
      },
    );
    final width = screenWidth(tester);
    return [
        for (var i = 0; i < tiles.evaluate().length; i++)
          tester.getCenter(tiles.at(i)),
      ].where((at) => at.dx > 10 && at.dx < width - 10).toList()
      ..sort((a, b) => a.dx.compareTo(b.dx));
  }

  // Where the quick tap lands, by name.
  Offset? spot(WidgetTester tester, String where, int oldStep) {
    final tiles = tilesOnScreen(tester);
    final old = sentenceOf(oldStep).evaluate().isEmpty
        ? null
        : tester.getCenter(sentenceOf(oldStep).first);
    return switch (where) {
      'sentence' => old,
      'old tile' => tiles.isEmpty ? null : tiles.first,
      _ => tiles.length < 2 ? null : tiles.last,
    };
  }

  int shown(WidgetTester tester) {
    final width = screenWidth(tester);
    return [
      for (var n = 1; n <= 7; n++)
        if (sentenceOf(n).evaluate().isNotEmpty)
          if ((tester.getCenter(sentenceOf(n).first).dx - width / 2).abs() < 40)
            n,
    ].single;
  }

  for (final button in ['Nächster Schritt', 'Zurück']) {
    for (final where in ['sentence', 'old tile', 'new tile']) {
      for (final ms in [40, 60]) {
        testWidgets('K35: a quick tap on the $where $ms ms into the "$button" '
            'slide: everything agrees', (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await openExample(tester, harness, at: 3);
            await tester.tap(find.text(button).first);
            await tester.pump();
            await tester.pump(Duration(milliseconds: ms));

            // The first half of the slide: step 4 is still more than half
            // on the screen.
            final offset =
                tester.getCenter(sentenceOf(4).first).dx -
                screenWidth(tester) / 2;
            printOnFailure('old sentence is $offset from the middle');
            expect(offset.abs(), greaterThan(0), reason: 'it has moved');
            expect(
              offset.abs(),
              lessThan(screenWidth(tester) / 2),
              reason: 'first half of the slide',
            );
            final at = spot(tester, where, 4);
            printOnFailure('tap at $at');
            expect(at, isNotNull, reason: 'a place for the "$where" tap');

            final finger = await tester.startGesture(at!);
            await finger.up();
            await harness.idle(tester);

            final step = shown(tester);
            final marked = [
              for (var i = 1; i <= 7; i++)
                if (isMarked(tester, '$i')) i,
            ];
            final guide = (await stored(tester, harness)).guideStep + 1;
            printOnFailure(
              'shown $step, bar $marked, stored $guide, offset $offset',
            );
            expect(onStep(step), findsOneWidget, reason: 'the line');
            expect(marked, [step], reason: 'the bar');
            expect(guide, step, reason: 'the stored step');
          } finally {
            handle.dispose();
          }
        });
      }
    }
  }

  testWidgets('K35: in the app shell a quick tap 40 ms into the "Nächster '
      'Schritt" slide: everything agrees', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      final recipe = kochenRecipe();
      harness.utensils.utensils = [
        utensil('pan', 'Große Pfanne', weight: 1077),
      ];
      addRecipe(harness, recipe);
      await harness.stock(tester, noodleStock());
      final run = kochenRun(recipe, at: 3);
      await harness.store(tester, run);
      await harness.pumpApp(
        tester,
        initialLocation: AppRoutes.homeCookRunPath(run.id),
      );
      await harness.idle(tester);

      await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final finger = await tester.startGesture(
        tester.getCenter(sentenceOf(4).first),
      );
      await finger.up();
      await harness.idle(tester);

      final step = shown(tester);
      final guide = (await stored(tester, harness)).guideStep + 1;
      final l10n = harness.l10n(tester);
      printOnFailure('shown $step, stored $guide');
      expect(find.text(l10n.kochmodusGuideProgress(step, 7)), findsOneWidget);
      expect(guide, step);
    } finally {
      handle.dispose();
    }
  });
}
