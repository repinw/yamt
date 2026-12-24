import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

// K33: two taps on places, one right after the other: the last one wins.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('K33: a tap on "5", at once a tap on "6": step 6 shows', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3);

    await tester.tap(place('5'));
    await tester.tap(place('6'));
    await harness.idle(tester);

    expect(onStep(6), findsOneWidget);
    expect(onStep(5), findsNothing);
  });

  testWidgets('K33: a tap on "7", at once a tap on "2": step 2 shows', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3);

    await tester.tap(place('7'));
    await tester.tap(place('2'));
    await harness.idle(tester);

    expect(onStep(2), findsOneWidget);
    expect((await stored(tester, harness)).guideStep, 1);
  });

  testWidgets('K33: "Portionen", at once "Bereitlegen": "Mise en place" '
      'shows', (tester) async {
    await openExample(tester, harness, at: 3);

    await tester.dragUntilVisible(
      place('Portionen'),
      barScroller,
      const Offset(-100, 0),
    );
    await tester.tap(place('Portionen'));
    // "Bereitlegen" is the first place and out of view at this width: the
    // cook scrolls the bar to it, as a person would.
    await tester.dragUntilVisible(
      place('Bereitlegen'),
      barScroller,
      const Offset(100, 0),
    );
    await tester.tap(place('Bereitlegen'));
    await harness.idle(tester);

    expect(onMise, findsOneWidget);
  });
}
