import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // "Große Pfanne" chosen, at step 4.
  Future<void> openAtStep4(WidgetTester tester) =>
      openExample(tester, harness, at: 3);

  group('K33: a tap on a place jumps there', () {
    testWidgets('K33: a tap on Utensilien shows "Worin kochst du?" with the '
        'pot still chosen', (tester) async {
      await openAtStep4(tester);

      await tapPlace(tester, harness, 'Utensilien');

      expect(onUtensils, findsOneWidget);
      // With a pot chosen the main button goes on; without one it asks.
      expect(button('Weiter · Kochen'), findsOneWidget);
      expect(find.text('Wähl einen Topf oder „Ohne\u00A0Topf“'), findsNothing);
    });

    testWidgets('K33: another pot, then "4": step 4, cooked in "Großer '
        'Topf"', (tester) async {
      await openAtStep4(tester);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Großer Topf');
      // Choosing "Großer Topf" does not take "Große Pfanne" away.
      await tapText(tester, harness, 'Große Pfanne');

      await tapPlace(tester, harness, '4');

      expect(onStep(4), findsOneWidget);
      expect(await storedPots(tester, harness), ['topf']);
    });

    testWidgets('K33: another pot, then Bereitlegen: "Mise en place", cooked '
        'in "Großer Topf"', (tester) async {
      await openAtStep4(tester);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Großer Topf');
      await tapText(tester, harness, 'Große Pfanne');

      await tapPlace(tester, harness, 'Bereitlegen');

      expect(onMise, findsOneWidget);
      expect(await storedPots(tester, harness), ['topf']);
    });

    testWidgets('K33: every pot taken away, then "4": step 4, still cooked in '
        '"Große Pfanne"', (tester) async {
      await openAtStep4(tester);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Große Pfanne');
      expect(
        find.text('Wähl einen Topf oder „Ohne\u00A0Topf“'),
        findsOneWidget,
        reason: 'the pot is taken away',
      );

      await tapPlace(tester, harness, '4');

      expect(onStep(4), findsOneWidget);
      expect(await storedPots(tester, harness), ['pan']);
    });

    testWidgets('K33: a tap on "7" shows step 7', (tester) async {
      await openAtStep4(tester);

      await tapPlace(tester, harness, '7');

      expect(onStep(7), findsOneWidget);
    });

    testWidgets('K33: a tap on Portionen shows "Fertig gekocht"', (
      tester,
    ) async {
      await openAtStep4(tester);

      await tapPlace(tester, harness, 'Portionen');

      expect(onPortions, findsOneWidget);
    });

    testWidgets('K33: a tap on Bereitlegen shows "Mise en place"', (
      tester,
    ) async {
      await openAtStep4(tester);

      await tapPlace(tester, harness, 'Bereitlegen');

      expect(onMise, findsOneWidget);
    });

    testWidgets('K33: a pot kept by the bar counts as one kept by "Weiter · '
        'Kochen": Portionen asks for "Großer Topf mit Essen"', (tester) async {
      await openAtStep4(tester);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Großer Topf');
      await tapText(tester, harness, 'Große Pfanne');
      await tapPlace(tester, harness, '4');

      await tapPlace(tester, harness, 'Portionen');

      expect(onPortions, findsOneWidget);
      expect(find.textContaining('Großer Topf mit Essen'), findsOneWidget);
    });
  });
}
