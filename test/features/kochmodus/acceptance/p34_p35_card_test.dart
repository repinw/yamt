// P34, P35, K48: when the end screen shows "Als Fassung merken?", against
// which base, and what the card says and where it stands.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'p33_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> cooked(
    WidgetTester tester,
    CookRun run, {
    bool withFassung = false,
  }) async {
    await openEnd(
      tester,
      harness,
      run,
      saved: withFassung ? haehnchenVersion() : null,
    );
    await finishCooking(tester, harness);
  }

  group('P35: what the card shows', () {
    testWidgets('P35: title, card line, sentence, and the two buttons side by '
        'side', (tester) async {
      await cooked(tester, changedRun());

      expect(find.byKey(versionCardKey), findsOneWidget);
      expect(inCard('Als Fassung merken?'), findsOneWidget);
      expect(inCard('Hack 400 statt 500 g · ohne Kümmel'), findsOneWidget);
      expect(inCard('Das Original bleibt, wie es ist.'), findsOneWidget);
      expect(find.byKey(versionKeepKey), findsOneWidget);
      expect(find.byKey(versionSkipKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(versionKeepKey),
          matching: find.text('Merken'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(versionSkipKey),
          matching: find.text('Nur dieses Mal'),
        ),
        findsOneWidget,
      );
      final keep = tester.getTopLeft(find.byKey(versionKeepKey));
      final skip = tester.getTopLeft(find.byKey(versionSkipKey));
      expect(keep.dy, skip.dy, reason: 'one row');
      expect(keep.dx, lessThan(skip.dx));
      final order = [
        topOf(tester, 'Als Fassung merken?'),
        topOf(tester, 'Hack 400 statt 500 g · ohne Kümmel'),
        topOf(tester, 'Das Original bleibt, wie es ist.'),
        keep.dy,
      ];
      expect(order, orderedEquals([...order]..sort()));
    });

    testWidgets(
      'P35: no "Guten Appetit", no "Für N", not a sheet or a dialog',
      (tester) async {
        await cooked(tester, changedRun());

        expect(find.text('Guten Appetit'), findsNothing);
        expect(find.textContaining('Für 4'), findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(Dialog), findsNothing);
        expect(find.byKey(saveSheetKey), findsNothing);
      },
    );

    testWidgets('P35: many changes: the line shows every part, no ellipsis', (
      tester,
    ) async {
      final run = endRun(
        change: (run) => run
            .weigh(lineId(hack), 400)
            .weigh(lineId(oel), 12)
            .weigh(lineId(spitzkohl), 1200)
            .settle(lineId(kuemmel), const LineIgnored())
            .withSwap(lineId(reis), 'Couscous'),
      );

      await cooked(tester, run);

      final line = find.byKey(versionCardKey);
      for (final part in ['Hack 400 statt 500 g', 'Öl 12 statt 10 g']) {
        expect(
          find.descendant(
            of: line,
            matching: find.byWidgetPredicate(
              (w) => w is Text && textOf(w).contains(plain(part)),
            ),
          ),
          findsOneWidget,
        );
      }
      for (final text in tester.widgetList<Text>(
        find.descendant(of: line, matching: find.byType(Text)),
      )) {
        expect(text.overflow, isNot(TextOverflow.ellipsis));
      }
    });
  });

  group('K48: where the card stands', () {
    testWidgets('K48: under "… liegt jetzt im Vorrat.", above "Jetzt essen" '
        'and "Zum Kochbuch", which stay', (tester) async {
      await cooked(tester, changedRun());

      expect(find.text('$kochenName liegt jetzt im Vorrat.'), findsOneWidget);
      final order = [
        topOf(tester, 'liegt jetzt im Vorrat'),
        topOf(tester, 'Als Fassung merken?'),
        tester.getTopLeft(find.byKey(versionSkipKey)).dy,
        topOf(tester, 'Jetzt essen'),
        topOf(tester, 'Zum Kochbuch'),
      ];
      expect(order, orderedEquals([...order]..sort()));
      expect(find.text('Jetzt essen'), findsOneWidget);
      expect(find.text('Zum Kochbuch'), findsOneWidget);
    });

    testWidgets('K48: at most one card: "Als Fassung merken?" stands once', (
      tester,
    ) async {
      await cooked(tester, changedRun());

      expect(cardTitle, findsOneWidget);
      expect(find.byKey(versionCardKey), findsOneWidget);
    });
  });

  group('P34: against which base the card compares', () {
    testWidgets('P34: the Original, as the Original: no card', (tester) async {
      await cooked(tester, endRun());

      expect(cardTitle, findsNothing);
      expect(find.byKey(versionCardKey), findsNothing);
      expect(find.text('Jetzt essen'), findsOneWidget);
    });

    testWidgets('P34: Hack weighed 503 g is no change: no card', (
      tester,
    ) async {
      await cooked(tester, endRun(change: (r) => r.weigh(lineId(hack), 503)));

      expect(cardTitle, findsNothing);
    });

    testWidgets('P34: other portions alone: no card', (tester) async {
      await cooked(tester, endRun(portions: 6));

      expect(cardTitle, findsNothing);
    });

    testWidgets('P34: an own Fassung, as that Fassung: no card, although it '
        'differs from the Original', (tester) async {
      await cooked(
        tester,
        endRun(lines: haehnchenLines, versionId: 'v-haehnchen'),
        withFassung: true,
      );

      expect(cardTitle, findsNothing);
    });

    testWidgets('P34: an own Fassung with Hähnchenhack weighed 400 g: the '
        'card compares with that Fassung, not the Original', (tester) async {
      await cooked(
        tester,
        endRun(
          lines: haehnchenLines,
          versionId: 'v-haehnchen',
          change: (r) => r.weigh(lineId(hack), 400),
        ),
        withFassung: true,
      );

      expect(cardTitle, findsOneWidget);
      expect(inCard('Hähnchenhack 400 statt 500 g'), findsOneWidget);
    });

    testWidgets('P34: the Fassung is deleted meanwhile: the card compares '
        'with the lines the cooking started with', (tester) async {
      await cooked(
        tester,
        endRun(
          lines: haehnchenLines,
          versionId: 'v-gone',
          change: (r) => r.weigh(lineId(hack), 400),
        ),
      );

      expect(inCard('Hähnchenhack 400 statt 500 g'), findsOneWidget);
    });

    testWidgets('P34: the Fassung is deleted meanwhile, nothing changed: no '
        'card', (tester) async {
      await cooked(tester, endRun(lines: haehnchenLines, versionId: 'v-gone'));

      expect(cardTitle, findsNothing);
    });

    testWidgets('P34: free cooking, with changes: never a card', (
      tester,
    ) async {
      await cooked(tester, freeRun(changedRun()));

      expect(cardTitle, findsNothing);
      expect(find.byKey(versionCardKey), findsNothing);
    });
  });
}
