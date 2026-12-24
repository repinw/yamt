import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K35 (changed 2026-12-24, "vielleicht eine umblätteranimation rein?"): the
// step slides when it changes by a swipe or by "Nächster Schritt" and
// "Zurück", and changes at once when the phone's animations are off. The
// tests look at where the sentences stand while the step moves, never at a
// duration or a curve.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Finder sentenceOf(int n) => sentence(kochenSteps[n - 1]);

  // The sentence [n] shows, at least in part, on the screen of the phone.
  bool onScreen(WidgetTester tester, int n) {
    final finder = sentenceOf(n);
    if (finder.evaluate().isEmpty) return false;
    final rect = tester.getRect(finder.first);
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    return rect.right > 0 && rect.left < width;
  }

  double centerOf(WidgetTester tester, int n) =>
      tester.getCenter(sentenceOf(n).first).dx;

  // A frame that lets the tap start the change, with no time passing, then
  // [passed] of the slide.
  Future<void> afterTap(
    WidgetTester tester,
    String text, {
    Duration passed = const Duration(milliseconds: 60),
  }) async {
    await tester.tap(find.text(text).first);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(passed);
  }

  void animationsOff(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  group('K35: turning the page', () {
    testWidgets('K35: swipe left on step 4, finger down halfway: step 4 has '
        'moved with the finger and part of step 5 shows', (tester) async {
      await openExample(tester, harness, at: 3);
      final before = centerOf(tester, 4);

      final finger = await tester.startGesture(tester.getCenter(sentenceOf(4)));
      await finger.moveBy(const Offset(-40, 0));
      await finger.moveBy(const Offset(-160, 0));
      await tester.pump();

      expect(centerOf(tester, 4), lessThan(before - 100));
      expect(onScreen(tester, 5), isTrue, reason: 'part of step 5 shows');
      expect(onScreen(tester, 3), isFalse);
      await finger.cancel();
      await harness.idle(tester);
    });

    testWidgets('K35: let go after that swipe: step 5 slides in and stands '
        'on its own', (tester) async {
      await openExample(tester, harness, at: 3);

      await swipe(tester, harness, sentenceOf(4), left: true);

      expect(onStep(5), findsOneWidget);
      expect(onScreen(tester, 5), isTrue);
      expect(onScreen(tester, 4), isFalse);
    });

    testWidgets('K35: "Nächster Schritt" on step 4: step 4 slides out, step 5 '
        'slides in after it', (tester) async {
      await openExample(tester, harness, at: 3);

      await afterTap(tester, 'Nächster Schritt');

      expect(onScreen(tester, 4), isTrue, reason: 'step 4 is still leaving');
      expect(onScreen(tester, 5), isTrue, reason: 'step 5 is coming in');
      expect(centerOf(tester, 5), greaterThan(centerOf(tester, 4)));
      await harness.idle(tester);
      expect(onStep(5), findsOneWidget);
      expect(onScreen(tester, 4), isFalse);
    });

    testWidgets('K35: "Zurück" on step 4: step 4 slides out the other way, '
        'step 3 slides in', (tester) async {
      await openExample(tester, harness, at: 3);

      await afterTap(tester, 'Zurück');

      expect(onScreen(tester, 4), isTrue, reason: 'step 4 is still leaving');
      expect(onScreen(tester, 3), isTrue, reason: 'step 3 is coming in');
      expect(centerOf(tester, 3), lessThan(centerOf(tester, 4)));
      await harness.idle(tester);
      expect(onStep(3), findsOneWidget);
      expect(onScreen(tester, 4), isFalse);
    });

    testWidgets('K35: while a step slides, the bar already marks the new '
        'step', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);

        await afterTap(tester, 'Nächster Schritt');

        expect(onScreen(tester, 4), isTrue, reason: 'it is still sliding');
        expect(isMarked(tester, '5'), isTrue);
        await harness.idle(tester);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K35: animations off, "Nächster Schritt" on step 4: step 5 '
        'at once, without motion', (tester) async {
      animationsOff(tester);
      await openExample(tester, harness, at: 3);

      await afterTap(tester, 'Nächster Schritt', passed: Duration.zero);

      expect(onScreen(tester, 5), isTrue);
      expect(onScreen(tester, 4), isFalse, reason: 'no slide, no time passed');
      await harness.idle(tester);
    });

    testWidgets('K35: animations off, a swipe left on step 4: step 5 shows '
        'at once', (tester) async {
      animationsOff(tester);
      await openExample(tester, harness, at: 3);

      await swipe(tester, harness, sentenceOf(4), left: true);

      expect(onScreen(tester, 5), isTrue);
      expect(onScreen(tester, 4), isFalse);
      expect((await stored(tester, harness)).guideStep, 4);
    });

    testWidgets('K35: animations off, "Zurück" on step 4: step 3 at once', (
      tester,
    ) async {
      animationsOff(tester);
      await openExample(tester, harness, at: 3);

      await afterTap(tester, 'Zurück', passed: Duration.zero);

      expect(onScreen(tester, 3), isTrue);
      expect(onScreen(tester, 4), isFalse, reason: 'no slide, no time passed');
      await harness.idle(tester);
    });

    testWidgets('K35: a tap on "4" while on step 1 shows step 4, with no '
        'slide over the steps between', (tester) async {
      await openExample(tester, harness);

      await tester.tap(place('4'));
      await tester.pump();
      for (var frame = 0; frame < 12; frame++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 25));
        expect(onScreen(tester, 2), isFalse, reason: 'frame $frame, step 2');
        expect(onScreen(tester, 3), isFalse, reason: 'frame $frame, step 3');
      }
      await harness.idle(tester);
      expect(onStep(4), findsOneWidget);
    });

    testWidgets('K35: scrolling a step up or down never changes it', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3);

      await tester.fling(sentenceOf(4), const Offset(0, -300), 1000);
      await harness.idle(tester);
      expect(onStep(4), findsOneWidget);
      await tester.fling(sentenceOf(4), const Offset(0, 300), 1000);
      await harness.idle(tester);

      expect(onStep(4), findsOneWidget);
    });
  });
}
