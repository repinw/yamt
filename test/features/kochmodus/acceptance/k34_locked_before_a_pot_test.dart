import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  group('K34: before a pot is chosen, the steps and Portionen are locked', () {
    testWidgets('K34: before a pot is chosen, the bar reads Bereitlegen, '
        'Utensilien, 1 to 7, Portionen', (tester) async {
      await openFreshCooking(tester, harness);

      expect(barPlaces(tester), [
        'Bereitlegen',
        'Utensilien',
        ...numbered(7),
        'Portionen',
      ]);
    });

    testWidgets('K34: on "Mise en place" a tap on "1" does nothing', (
      tester,
    ) async {
      await openFreshCooking(tester, harness);

      await tapPlace(tester, harness, '1');

      expect(onMise, findsOneWidget);
      expect(onStep(1), findsNothing);
    });

    testWidgets('K34: on "Mise en place" a tap on "7" does nothing', (
      tester,
    ) async {
      await openFreshCooking(tester, harness);

      await tapPlace(tester, harness, '7');

      expect(onMise, findsOneWidget);
      expect(onStep(7), findsNothing);
    });

    testWidgets('K34: on "Mise en place" a tap on Portionen does nothing', (
      tester,
    ) async {
      await openFreshCooking(tester, harness);

      await tapPlace(tester, harness, 'Portionen');

      expect(onMise, findsOneWidget);
      expect(onPortions, findsNothing);
    });

    testWidgets('K34: on "Worin kochst du?" a tap on "1" does nothing', (
      tester,
    ) async {
      await openFreshCooking(tester, harness);
      await tapPlace(tester, harness, 'Utensilien');
      expect(onUtensils, findsOneWidget);

      await tapPlace(tester, harness, '1');

      expect(onUtensils, findsOneWidget);
      expect(onStep(1), findsNothing);
    });

    testWidgets('K34: Utensilien and Bereitlegen open on a tap', (
      tester,
    ) async {
      await openFreshCooking(tester, harness);

      await tapPlace(tester, harness, 'Utensilien');
      expect(onUtensils, findsOneWidget);
      await tapPlace(tester, harness, 'Bereitlegen');
      expect(onMise, findsOneWidget);
    });

    testWidgets('K34: as soon as a pot is chosen, "1" opens on a tap', (
      tester,
    ) async {
      await openFreshCooking(tester, harness);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Große Pfanne');

      await tapPlace(tester, harness, '1');

      expect(onStep(1), findsOneWidget);
    });

    testWidgets('K34: as soon as "Ohne Topf" is chosen, Portionen opens on a '
        'tap', (tester) async {
      await openFreshCooking(tester, harness);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Ohne Topf');

      await tapPlace(tester, harness, 'Portionen');

      expect(onPortions, findsOneWidget);
    });

    testWidgets('K34: once a choice was taken, taking every pot away locks '
        'nothing', (tester) async {
      await openExample(tester, harness, at: 3);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Große Pfanne');

      await tapPlace(tester, harness, '1');

      expect(onStep(1), findsOneWidget);
      expect(await storedPots(tester, harness), ['pan']);
    });
  });
}
