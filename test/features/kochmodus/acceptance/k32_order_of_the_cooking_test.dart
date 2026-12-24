import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The cooking as "Kochen" on "Alles bereit" leaves it, before any pot.
  Future<void> openFresh(WidgetTester tester) =>
      openFreshCooking(tester, harness);

  group('K32: the main button goes on', () {
    testWidgets('K32: the cooking opens on Bereitlegen with "Alles liegt '
        'bereit"', (tester) async {
      await openFresh(tester);

      expect(onMise, findsOneWidget);
      expect(button('Alles liegt bereit'), findsOneWidget);
      expect(find.text('Zurück'), findsNothing, reason: 'no "Zurück" here');
    });

    testWidgets('K32: "Alles liegt bereit" leads to Utensilien', (
      tester,
    ) async {
      await openFresh(tester);

      await tapText(tester, harness, 'Alles liegt bereit');

      expect(onUtensils, findsOneWidget);
    });

    testWidgets('K32: Utensilien with a pot chosen: "Weiter · Kochen" leads '
        'to step 1 the first time', (tester) async {
      await openFresh(tester);
      await tapText(tester, harness, 'Alles liegt bereit');
      await tapText(tester, harness, 'Große Pfanne');

      expect(button('Weiter · Kochen'), findsOneWidget);
      await tapText(tester, harness, 'Weiter · Kochen');

      expect(onStep(1), findsOneWidget);
    });

    testWidgets('K32: Utensilien with nothing chosen: the main button asks '
        'for a pot and is off', (tester) async {
      await openFresh(tester);
      await tapText(tester, harness, 'Alles liegt bereit');

      final asking = button('Wähl einen Topf oder „Ohne\u00A0Topf“');
      expect(asking, findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(asking).onPressed, isNull);
      expect(find.text('Weiter · Kochen'), findsNothing);
    });

    testWidgets('K32: step 4 has "Nächster Schritt" to step 5', (tester) async {
      await openExample(tester, harness, at: 3);

      await tapText(tester, harness, 'Nächster Schritt');

      expect(onStep(5), findsOneWidget);
    });

    testWidgets('K32: the last step has "Fertig · Portionieren" to Portionen', (
      tester,
    ) async {
      await openExample(tester, harness, at: 6);

      expect(find.text('Nächster Schritt'), findsNothing);
      await tapText(tester, harness, 'Fertig · Portionieren');

      expect(onPortions, findsOneWidget);
    });
  });

  group('K32: "Weiter · Kochen" after a step was reached', () {
    testWidgets('K32: step 4, then Utensilien, another pot: "Weiter · Kochen" '
        'leads to step 4', (tester) async {
      await openExample(tester, harness, at: 3);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Großer Topf');

      await tapText(tester, harness, 'Weiter · Kochen');

      expect(onStep(4), findsOneWidget);
    });

    testWidgets('K32: step 4, then Bereitlegen, "Alles liegt bereit", another '
        'pot: leads to step 4', (tester) async {
      await openExample(tester, harness, at: 3);
      await tapPlace(tester, harness, 'Bereitlegen');
      await tapText(tester, harness, 'Alles liegt bereit');
      await tapText(tester, harness, 'Großer Topf');

      await tapText(tester, harness, 'Weiter · Kochen');

      expect(onStep(4), findsOneWidget);
    });

    testWidgets('K32: step 4, then Utensilien, nothing changed: leads to '
        'step 4', (tester) async {
      await openExample(tester, harness, at: 3);
      await tapPlace(tester, harness, 'Utensilien');

      await tapText(tester, harness, 'Weiter · Kochen');

      expect(onStep(4), findsOneWidget);
    });
  });

  group('K32: "Zurück"', () {
    testWidgets('K32: Utensilien leads back to Bereitlegen', (tester) async {
      await openFresh(tester);
      await tapText(tester, harness, 'Alles liegt bereit');

      await tapText(tester, harness, 'Zurück');

      expect(onMise, findsOneWidget);
    });

    testWidgets('K32: step 1 leads back to Utensilien', (tester) async {
      await openExample(tester, harness);

      await tapText(tester, harness, 'Zurück');

      expect(onUtensils, findsOneWidget);
    });

    testWidgets('K32: step 4 leads back to step 3', (tester) async {
      await openExample(tester, harness, at: 3);

      await tapText(tester, harness, 'Zurück');

      expect(onStep(3), findsOneWidget);
    });

    testWidgets('K32: Portionen leads back to step 7', (tester) async {
      await openExample(tester, harness, step: CookRunStep.portion);

      await tapText(tester, harness, 'Zurück');

      expect(onStep(7), findsOneWidget);
    });
  });
}
