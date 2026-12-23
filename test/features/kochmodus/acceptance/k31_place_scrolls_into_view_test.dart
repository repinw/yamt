import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The bar is narrow, so that "Lasagne mit zwei Soßen" does not fit in it.
  Future<void> openLasagne(
    WidgetTester tester, {
    CookRunStep step = CookRunStep.cook,
    int at = 0,
  }) {
    final recipe = lasagneRecipe();
    return openKochen(
      tester,
      harness,
      recipe,
      kochenRun(recipe, step: step, at: at),
      width: 360,
    );
  }

  // The place [label] stands wholly inside the visible part of the bar.
  void expectWhollyVisible(WidgetTester tester, String label) {
    expect(place(label), findsOneWidget, reason: 'the place "$label"');
    final viewport = tester.getRect(barScroller.first);
    final text = tester.getRect(place(label));
    expect(text.left, greaterThanOrEqualTo(viewport.left - 0.5), reason: label);
    expect(text.right, lessThanOrEqualTo(viewport.right + 0.5), reason: label);
  }

  group('K31: the place I am on scrolls into view', () {
    testWidgets('K31: opened at step 9, "9" is wholly visible', (tester) async {
      await openLasagne(tester, at: 8);

      expectWhollyVisible(tester, '9');
    });

    testWidgets('K31: opened at step 14, "14" is wholly visible', (
      tester,
    ) async {
      await openLasagne(tester, at: 13);

      expectWhollyVisible(tester, '14');
    });

    testWidgets('K31: opened at Portionen, "Portionen" is wholly visible', (
      tester,
    ) async {
      await openLasagne(tester, step: CookRunStep.portion);

      expectWhollyVisible(tester, 'Portionen');
    });

    testWidgets('K31: "Zurück" from step 1 to Utensilien shows "Utensilien" '
        'wholly', (tester) async {
      await openLasagne(tester, at: 1);
      await tapText(tester, harness, 'Zurück');
      await tapText(tester, harness, 'Zurück');

      expect(onUtensils, findsOneWidget);
      expectWhollyVisible(tester, 'Utensilien');
    });

    testWidgets('K31: the main button from step 9 shows "10" wholly', (
      tester,
    ) async {
      await openLasagne(tester, at: 8);
      await tapText(tester, harness, 'Nächster Schritt');

      expect(onStep(10, of: 14), findsOneWidget);
      expectWhollyVisible(tester, '10');
    });

    testWidgets('K31: a tap on "14" after a scroll back shows "14" wholly', (
      tester,
    ) async {
      await openLasagne(tester, at: 2);
      await tester.drag(barScroller.first, const Offset(-3000, 0));
      await harness.idle(tester);

      await tapPlace(tester, harness, '14');

      expect(onStep(14, of: 14), findsOneWidget);
      expectWhollyVisible(tester, '14');
    });
  });
}
