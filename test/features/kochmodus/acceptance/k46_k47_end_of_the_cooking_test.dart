import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// The meal of the criteria K46 and K47: 1892 g with 1952 kcal, 136 g
// protein, 208 g carbs and 64 g fat. One line takes 1000 g of a food of
// 195.2 kcal, 13.6 g protein, 20.8 g carbs and 6.4 g fat per 100 g.
const GlobalFoodNutrition _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 195.2,
  per100Protein: 13.6,
  per100Carbs: 20.8,
  per100Fat: 6.4,
);

// The pot [pan] (empty 1077 g) holds 1892 g of food.
const int _weighedGross = 1077 + 1892;

CookRun _cooked({
  bool inCans = false,
  int count = 4,
  bool inPieces = false,
  bool counted = false,
  int? gross = _weighedGross,
  int takeGrams = 1000,
}) => buildCookRun(
  step: CookRunStep.portion,
  pots: counted
      ? const CookCounted()
      : CookPotsChosen(pots: const [pan], inCans: inCans),
  steps: const [],
  meals: [
    CookMealDraft(
      potId: counted ? countedMealPotId : 'pan',
      name: kochenName,
      count: count,
      inPieces: inPieces,
      grossWeight: counted ? null : gross,
    ),
  ],
  lines: [
    textLine(
      'l-mix',
      '$takeGrams g Mischung',
      settlement: assigned({'mix': takeGrams}),
    ),
  ],
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(WidgetTester tester, CookRun run, {int? mixGrams}) async {
    harness.utensils.utensils = [];
    await harness.stock(tester, [
      stockItem('mix', 5000, nutrition: _nutrition),
    ]);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));
  }

  // Taps "In den Vorrat legen" and waits for the end screen.
  Future<void> finish(WidgetTester tester) async {
    await tester.ensureVisible(find.text('In den Vorrat legen'));
    await harness.idle(tester);
    await tester.tap(find.text('In den Vorrat legen'));
    await harness.idle(tester);
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.textContaining(text, findRichText: true).first).dy;

  group('K46: a cooking begun with "Danach in Dosen" reads "Portion"', () {
    testWidgets('K46: "Fertig gekocht" asks for Portionen and says "Pro '
        'Portion"', (tester) async {
      await open(tester, _cooked(inCans: true));

      expect(find.text('Wie viele Portionen sind es?'), findsOneWidget);
      expect(find.text('Pro Portion: 473 g'), findsOneWidget);
      expect(find.textContaining('Dose'), findsNothing);
      expect(find.textContaining('Dosen'), findsNothing);
    });

    testWidgets('K46: the end screen reads "In jede Portion kommen" and '
        '"4 Portionen · je 488 kcal"', (tester) async {
      await open(tester, _cooked(inCans: true));

      await finish(tester);

      expect(find.text('In jede Portion kommen'), findsOneWidget);
      expect(textExactly('4 Portionen · je 488 kcal'), findsOneWidget);
      expect(find.textContaining('Dose'), findsNothing);
      expect(find.textContaining('Dosen'), findsNothing);
    });
  });

  group('K47: the end screen says the grams per portion, large', () {
    testWidgets('K47: from top to bottom, the weighed pot', (tester) async {
      await open(tester, _cooked());

      await finish(tester);

      expect(find.text('In jede Portion kommen'), findsOneWidget);
      expect(textExactly('473 g'), findsOneWidget);
      expect(textExactly('4 Portionen · je 488 kcal'), findsOneWidget);
      for (final macro in ['34 g', '52 g', '16 g']) {
        expect(find.textContaining(macro, findRichText: true), findsWidgets);
      }
      for (final label in ['Eiweiß', 'Kohlenhydrate', 'Fett']) {
        expect(find.textContaining(label, findRichText: true), findsWidgets);
      }
      expect(find.text('$kochenName liegt jetzt im Vorrat.'), findsOneWidget);
      expect(find.text('Jetzt essen'), findsOneWidget);
      expect(find.text('Zum Kochbuch'), findsOneWidget);
      // The macros follow the kcal line as fat, carbs, protein (user
      // 2026-12-23), by position: top to bottom, then left to right.
      Offset at(String text) => tester.getTopLeft(
        find.textContaining(text, findRichText: true).first,
      );
      final positions = [
        tester.getTopLeft(textExactly('4 Portionen · je 488 kcal')),
        at('Fett'),
        at('Kohlenhydrate'),
        at('Eiweiß'),
      ];
      for (var i = 1; i < positions.length; i++) {
        final before = positions[i - 1];
        final after = positions[i];
        final later =
            after.dy > before.dy + 1 ||
            ((after.dy - before.dy).abs() <= 1 && after.dx > before.dx);
        expect(
          later,
          isTrue,
          reason: 'kcal, Fett, Kohlenhydrate, Eiweiß in order',
        );
      }
      final order = [
        top(tester, 'In jede Portion kommen'),
        top(tester, '473 g'),
        tester.getTopLeft(textExactly('4 Portionen · je 488 kcal')).dy,
        top(tester, 'Eiweiß'),
        top(tester, 'liegt jetzt im Vorrat'),
        top(tester, 'Jetzt essen'),
        top(tester, 'Zum Kochbuch'),
      ];
      expect(order, orderedEquals([...order]..sort()));
    });

    testWidgets('K47: the grams stand larger than the lines around them', (
      tester,
    ) async {
      await open(tester, _cooked());

      await finish(tester);

      final grams = tester.getSize(textExactly('473 g')).height;
      final kcal = tester.getSize(textExactly('4 Portionen · je 488 kcal'));
      expect(grams, greaterThan(kcal.height));
    });

    testWidgets('K47: no title "Guten Appetit", no "Dose" in any text', (
      tester,
    ) async {
      await open(tester, _cooked());

      await finish(tester);

      expect(find.text('Guten Appetit'), findsNothing);
      expect(find.textContaining('Dose'), findsNothing);
      expect(find.textContaining('Dosen'), findsNothing);
    });

    testWidgets('K47: a weight only estimated says "≈ 473 g"', (tester) async {
      await open(tester, _cooked(counted: true, takeGrams: 1892));

      await finish(tester);

      expect(find.text('In jede Portion kommen'), findsOneWidget);
      expect(textExactly('≈ 473 g'), findsOneWidget);
    });

    testWidgets('K47: one portion says "In die Portion kommen", "1.892 g" '
        'and "1 Portion · 1.952 kcal"', (tester) async {
      await open(tester, _cooked(count: 1));

      await finish(tester);

      expect(find.text('In die Portion kommen'), findsOneWidget);
      expect(textExactly('1.892 g'), findsOneWidget);
      expect(textExactly('1 Portion · 1.952 kcal'), findsOneWidget);
    });

    testWidgets('K47: a meal in pieces has no grams, only "6 Stück · je 325 '
        'kcal"', (tester) async {
      await open(tester, _cooked(counted: true, count: 6, inPieces: true));

      await finish(tester);

      expect(find.textContaining('In jede'), findsNothing);
      expect(find.textContaining('In die'), findsNothing);
      expect(textExactly('6 Stück · je 325 kcal'), findsOneWidget);
      expect(
        find.text('6 Stück $kochenName liegen jetzt im Vorrat.'),
        findsOneWidget,
      );
    });
  });
}
