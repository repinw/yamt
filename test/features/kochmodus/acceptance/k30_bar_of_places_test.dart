import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> openRecipe(
    WidgetTester tester,
    PreparedMeal recipe, {
    double width = 1600,
    bool withGuide = true,
  }) => openKochen(
    tester,
    harness,
    recipe,
    kochenRun(recipe, withGuide: withGuide),
    width: width,
  );

  group('K30: one bar of places replaces the tabs', () {
    testWidgets('K30: the example has Utensilien, Bereitlegen, 1 to 7, '
        'Portionen, in this order', (tester) async {
      await openExample(tester, harness, at: 3, width: 1600);

      expect(barPlaces(tester), [
        'Utensilien',
        'Bereitlegen',
        ...numbered(7),
        'Portionen',
      ]);
    });

    testWidgets('K30: "Lasagne mit zwei Soßen" has 14 steps in the bar', (
      tester,
    ) async {
      await openRecipe(tester, lasagneRecipe());

      expect(barPlaces(tester), [
        'Utensilien',
        'Bereitlegen',
        ...numbered(14),
        'Portionen',
      ]);
    });

    testWidgets('K30: a recipe with 1 step has Utensilien, Bereitlegen, 1, '
        'Portionen', (tester) async {
      await openRecipe(tester, oneStepRecipe());

      expect(barPlaces(tester), [
        'Utensilien',
        'Bereitlegen',
        '1',
        'Portionen',
      ]);
    });

    testWidgets('K30: there are no tabs Töpfe, Kochen and Portion any more', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3);

      for (final tab in ['Töpfe', 'Kochen', 'Portion']) {
        expect(find.text(tab), findsNothing, reason: 'the old tab "$tab"');
      }
    });

    testWidgets('K30: the bar scrolls sideways as one, Utensilien scrolls '
        'away with the rest', (tester) async {
      await openRecipe(tester, lasagneRecipe(), width: 360);
      expect(barPlaces(tester).first, 'Utensilien');
      final viewport = tester.getRect(barScroller.first);

      await tester.drag(barScroller.first, const Offset(-3000, 0));
      await harness.idle(tester);

      final utensils = place('Utensilien');
      final stillVisible =
          utensils.evaluate().isNotEmpty &&
          tester.getRect(utensils).right > viewport.left;
      expect(stillVisible, isFalse, reason: 'Utensilien is not fixed');
      expect(place('Portionen'), findsOneWidget);
      expect(
        tester.getRect(place('Portionen')).right,
        lessThanOrEqualTo(viewport.right + 0.5),
        reason: 'the whole bar moved, Portionen is at its end',
      );
    });

    testWidgets('K30: the place I am on is marked', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);

        expect(isMarked(tester, '4'), isTrue);
        for (final other in [
          'Utensilien',
          'Bereitlegen',
          '3',
          '5',
          'Portionen',
        ]) {
          expect(isMarked(tester, other), isFalse, reason: other);
        }
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K49: the place "4" is announced as "Schritt 4"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);

        expect(find.bySemanticsLabel(RegExp(r'^Schritt 4$')), findsOneWidget);
        expect(find.bySemanticsLabel('Utensilien'), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });
  });
}
