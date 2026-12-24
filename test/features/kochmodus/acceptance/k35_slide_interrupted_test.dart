import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K35: a slide that is cut short by a second swipe or by a touch. Once
// everything rests, the step on the screen, the bar, the line "Schritt N von
// M" and the stored step name the same step.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Finder sentenceOf(int n) => sentence(kochenSteps[n - 1]);

  // The one step whose sentence stands in the middle of the screen.
  int shown(WidgetTester tester) {
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    return [
      for (var n = 1; n <= 7; n++)
        if (sentenceOf(n).evaluate().isNotEmpty)
          if ((tester.getCenter(sentenceOf(n).first).dx - width / 2).abs() < 40)
            n,
    ].single;
  }

  Future<void> midSlide(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
  }

  // Opens step 4, runs [act], lets everything rest, and returns the step
  // that all four places agree on.
  Future<int> restsOn(WidgetTester tester, Future<void> Function() act) async {
    final handle = tester.ensureSemantics();
    try {
      await openExample(tester, harness, at: 3);
      await act();
      await harness.idle(tester);
      final step = shown(tester);
      expect(onStep(step), findsOneWidget, reason: 'the line');
      expect(isMarked(tester, '$step'), isTrue, reason: 'the bar');
      expect(
        (await stored(tester, harness)).guideStep + 1,
        step,
        reason: 'the stored step',
      );
      return step;
    } finally {
      handle.dispose();
    }
  }

  Future<void> swipe4(WidgetTester tester, {required bool left}) => tester
      .flingFrom(const Offset(300, 300), Offset(left ? -500 : 500, 0), 1500);

  Future<void> touchAndLift(WidgetTester tester) async {
    final finger = await tester.startGesture(const Offset(200, 300));
    await tester.pump(const Duration(milliseconds: 200));
    await finger.up();
  }

  testWidgets('K35: a second swipe the same way during the slide goes one '
      'step further: 4 to 6', (tester) async {
    final step = await restsOn(tester, () async {
      await tester.fling(sentenceOf(4), const Offset(-500, 0), 1500);
      await midSlide(tester);
      await swipe4(tester, left: true);
    });

    expect(step, 6);
  });

  testWidgets('K35: a swipe back during the slide ends on step 4', (
    tester,
  ) async {
    final step = await restsOn(tester, () async {
      await tester.fling(sentenceOf(4), const Offset(-500, 0), 1500);
      await midSlide(tester);
      await swipe4(tester, left: false);
    });

    expect(step, 4);
  });

  testWidgets('K35: a touch that stops a swipe slide and lifts: everything '
      'agrees', (tester) async {
    await restsOn(tester, () async {
      await tester.fling(sentenceOf(4), const Offset(-150, 0), 600);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await touchAndLift(tester);
    });
  });

  testWidgets('K35: a touch that stops a "Nächster Schritt" slide and lifts: '
      'everything agrees', (tester) async {
    await restsOn(tester, () async {
      await tester.tap(find.text('Nächster Schritt'));
      await midSlide(tester);
      await touchAndLift(tester);
    });
  });

  testWidgets('K35: a swipe during the "Nächster Schritt" slide: everything '
      'agrees', (tester) async {
    await restsOn(tester, () async {
      await tester.tap(find.text('Nächster Schritt'));
      await midSlide(tester);
      await swipe4(tester, left: true);
    });
  });
}
