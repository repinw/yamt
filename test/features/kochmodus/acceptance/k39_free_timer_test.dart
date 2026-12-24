import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

// K39 and K42 (changed 2026-12-24): every step of the view "Schritt" offers
// a free timer, also a step whose sentence names no time. Where it sits and
// how it looks are not fixed (the user picks them from pictures), so the
// tests find it by a key only: the builder gives the free timer of the step
// exactly `ValueKey<String>('kochmodus-free-timer')`.
const _freeTimer = Key('kochmodus-free-timer');

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  group('K39: every step has a free timer', () {
    for (final (at, own) in [
      (1, null),
      (3, '2 Min starten'),
      (4, '10 Min starten'),
    ]) {
      testWidgets('K39: step ${at + 1}: a free timer'
          '${own == null ? ', no time button of its own' : ' and "$own"'}', (
        tester,
      ) async {
        await openExample(tester, harness, at: at);

        expect(find.byKey(_freeTimer), findsOneWidget);
        if (own == null) {
          expect(find.textContaining('Min starten'), findsNothing);
        } else {
          expect(find.text(own), findsOneWidget);
        }
      });
    }

    testWidgets('K39: all seven steps of the example have it', (tester) async {
      for (var at = 0; at < 7; at++) {
        // A new household for each step: a page opens once per harness.
        final page = await KochmodusCookingHarness.open();
        await openExample(tester, page, at: at);

        expect(
          find.byKey(_freeTimer),
          findsOneWidget,
          reason: 'step ${at + 1}',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('K39: it asks for the time with the same input as "Timer" '
        'under "Zutaten"', (tester) async {
      await openExample(tester, harness, at: 1);
      await tester.tap(find.byKey(_freeTimer));
      await harness.idle(tester);
      final choices = [
        for (var i = 0; i < kochmodusTimerChoices.length; i++)
          find.byKey(KochmodusTimerSheet.choiceKey(i)),
      ];
      for (final choice in choices) {
        expect(choice, findsOneWidget);
      }
      final fromStep = [
        for (final choice in choices)
          tester
              .widgetList<Text>(
                find.descendant(of: choice, matching: find.byType(Text)),
              )
              .map((text) => text.data)
              .toList(),
      ];
      await tester.tapAt(const Offset(10, 10));
      await harness.idle(tester);

      await tapText(tester, harness, 'Zutaten');
      await tapText(tester, harness, 'Timer');

      final fromList = [
        for (var i = 0; i < kochmodusTimerChoices.length; i++)
          tester
              .widgetList<Text>(
                find.descendant(
                  of: find.byKey(KochmodusTimerSheet.choiceKey(i)),
                  matching: find.byType(Text),
                ),
              )
              .map((text) => text.data)
              .toList(),
      ];
      expect(fromStep, fromList);
    });

    testWidgets('K39: 5 minutes on step 2 run in the timer row and count down '
        'from 5:00', (tester) async {
      await openExample(tester, harness, at: 1);

      await tester.tap(find.byKey(_freeTimer));
      await harness.idle(tester);
      await tester.tap(find.byKey(KochmodusTimerSheet.choiceKey(0)));
      await harness.idle(tester);

      expect(find.text('5:00'), findsOneWidget);
      final timers = (await stored(tester, harness)).timers;
      expect(timers, hasLength(1));
      expect(
        timers.single.endsAt,
        atMoment(kochmodusTestStart.add(const Duration(minutes: 5))),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('K39: it starts beside a running timer of the step', (
      tester,
    ) async {
      final running = CookTimer(
        id: 't-1',
        label: 'Schritt 4',
        endsAt: kochmodusTestStart.add(const Duration(seconds: 102)),
        deviceId: 'dev-1',
      );
      await openExample(tester, harness, at: 3, timers: [running]);
      expect(find.byKey(_freeTimer), findsOneWidget);

      await tester.tap(find.byKey(_freeTimer));
      await harness.idle(tester);
      await tester.tap(find.byKey(KochmodusTimerSheet.choiceKey(0)));
      await harness.idle(tester);

      expect(find.text('1:42'), findsOneWidget);
      expect(find.text('5:00'), findsOneWidget);
      expect((await stored(tester, harness)).timers, hasLength(2));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
