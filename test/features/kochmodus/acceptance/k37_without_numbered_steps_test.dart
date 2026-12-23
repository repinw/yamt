import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  const withList = ['Utensilien', 'Bereitlegen', 'Kochen', 'Portionen'];

  group('K37: without numbered steps the bar shows one place "Kochen"', () {
    testWidgets('K37: the example with "Mit Anleitung" off has Kochen in the '
        'place of 1 to 7', (tester) async {
      await openExample(tester, harness, withGuide: false);

      expect(barPlaces(tester), withList);
    });

    testWidgets('K37: a recipe without instructions has Kochen in the place '
        'of the steps', (tester) async {
      final recipe = noStepsRecipe();
      await openKochen(tester, harness, recipe, kochenRun(recipe));

      expect(barPlaces(tester), withList);
    });

    testWidgets('K37: free cooking has Utensilien, Kochen, Portionen and '
        'begins on "Worin kochst du?"', (tester) async {
      await openPage(
        tester,
        harness,
        const KochmodusPage.free(),
        locale: const Locale('de'),
      );

      expect(onUtensils, findsOneWidget);
      expect(barPlaces(tester), ['Utensilien', 'Kochen', 'Portionen']);
    });

    testWidgets('K37: "Mit Anleitung kochen" turns the steps on, the bar '
        'shows 1 to 7 and I am at step 1', (tester) async {
      await openExample(tester, harness, withGuide: false);
      await tapPlace(tester, harness, 'Kochen');
      expect(find.text('Mit Anleitung kochen'), findsOneWidget);

      await tapText(tester, harness, 'Mit Anleitung kochen');

      expect(onStep(1), findsOneWidget);
      expect(barPlaces(tester), [
        'Utensilien',
        'Bereitlegen',
        ...numbered(7),
        'Portionen',
      ]);
    });

    testWidgets('K37: "Weiter · Kochen" on Utensilien leads to Kochen, and '
        '"Zurück" on Kochen leads to Utensilien', (tester) async {
      await openExample(
        tester,
        harness,
        withGuide: false,
        step: CookRunStep.pots,
        pots: KochenPots.none,
      );
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Große Pfanne');

      await tapText(tester, harness, 'Weiter · Kochen');

      expect(onUtensils, findsNothing);
      expect(find.text('Mit Anleitung kochen'), findsOneWidget);
      await tapText(tester, harness, 'Zurück');
      expect(onUtensils, findsOneWidget);
    });

    testWidgets('K37: "Mit Anleitung kochen" leads to the step I was last at', (
      tester,
    ) async {
      await openExample(tester, harness, withGuide: false, at: 3);
      await tapPlace(tester, harness, 'Kochen');

      await tapText(tester, harness, 'Mit Anleitung kochen');

      expect(onStep(4), findsOneWidget);
    });

    testWidgets('K37: swiping on Kochen changes nothing', (tester) async {
      await openExample(tester, harness, withGuide: false);

      await swipe(
        tester,
        harness,
        find.text('Mit Anleitung kochen'),
        left: true,
      );
      expect(find.text('Mit Anleitung kochen'), findsOneWidget);
      await swipe(
        tester,
        harness,
        find.text('Mit Anleitung kochen'),
        left: false,
      );
      expect(find.text('Mit Anleitung kochen'), findsOneWidget);
    });
  });
}
