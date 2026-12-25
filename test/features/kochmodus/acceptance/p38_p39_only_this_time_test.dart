// P38: "Nur dieses Mal" or leaving without a tap saves nothing; P39: two taps
// save one Fassung.
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'p33_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> cooked(WidgetTester tester) async {
    await openEnd(tester, harness, changedRun());
    await finishCooking(tester, harness);
  }

  group('P38: nothing is saved', () {
    testWidgets('P38: "Nur dieses Mal": the card goes, nothing in its place, '
        'nothing is saved', (tester) async {
      await cooked(tester);

      await tapAndIdle(tester, harness, find.byKey(versionSkipKey));

      expect(cardTitle, findsNothing);
      expect(find.byKey(versionCardKey), findsNothing);
      expect(find.byKey(versionSavedKey), findsNothing);
      expect(find.textContaining('gespeichert'), findsNothing);
      expect(await storedVersions(tester, harness), isEmpty);
      expect(find.text('Jetzt essen'), findsOneWidget);
      expect(find.text('Zum Kochbuch'), findsOneWidget);
    });

    testWidgets('P38: "Zum Kochbuch" without touching the card: nothing is '
        'saved', (tester) async {
      await cooked(tester);

      await tapAndIdle(tester, harness, find.text('Zum Kochbuch'));

      expect(await storedVersions(tester, harness), isEmpty);
      expect(find.byKey(homeKey), findsOneWidget);
    });

    testWidgets('P38: "Jetzt essen" without touching the card: nothing is '
        'saved', (tester) async {
      await cooked(tester);

      await tapAndIdle(tester, harness, find.text('Jetzt essen'));

      expect(await storedVersions(tester, harness), isEmpty);
      expect(find.byKey(inventoryKey), findsOneWidget);
    });
  });

  group('P39: two taps save one Fassung', () {
    testWidgets('P39: "Merken" twice quickly: one sheet', (tester) async {
      await cooked(tester);

      await tester.ensureVisible(find.byKey(versionKeepKey));
      await tester.tap(find.byKey(versionKeepKey));
      await tester.tap(find.byKey(versionKeepKey), warnIfMissed: false);
      await harness.idle(tester);

      expect(find.byKey(saveSheetKey), findsOneWidget);
    });

    testWidgets('P39: "Als neue Fassung" twice quickly: one Fassung', (
      tester,
    ) async {
      await cooked(tester);
      await tapAndIdle(tester, harness, find.byKey(versionKeepKey));

      await tester.tap(find.text('Als neue Fassung'));
      await tester.tap(find.text('Als neue Fassung'), warnIfMissed: false);
      await harness.idle(tester);

      final stored = await storedVersions(tester, harness);
      expect(stored.map((v) => v.name), ['Fassung 1']);
      expect(find.textContaining('gespeichert'), findsOneWidget);
    });

    testWidgets('P39: "Nur dieses Mal" and "Merken" at once: the first tap '
        'holds, no Fassung without "Als neue Fassung"', (tester) async {
      await cooked(tester);

      await tester.ensureVisible(find.byKey(versionSkipKey));
      await tester.tap(find.byKey(versionSkipKey));
      await tester.tap(find.byKey(versionKeepKey), warnIfMissed: false);
      await harness.idle(tester);

      expect(find.byKey(saveSheetKey), findsNothing);
      expect(await storedVersions(tester, harness), isEmpty);
    });
  });
}
