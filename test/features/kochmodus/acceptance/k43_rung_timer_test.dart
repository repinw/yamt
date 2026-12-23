import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The timer of step 4 with [left] to go; a negative [left] has rung.
  CookTimer timer(Duration left) => CookTimer(
    id: 't-1',
    label: 'Schritt 4',
    endsAt: kochmodusTestStart.add(left),
    deviceId: 'dev-1',
  );

  Future<void> openWith(WidgetTester tester, Duration left) =>
      openExample(tester, harness, at: 3, timers: [timer(left)]);

  group('K43: a rung timer has one button "Fertig"', () {
    testWidgets('K43: a counting timer shows "Schritt 4" and the time left, '
        'with "+1 Min" and "Stopp"', (tester) async {
      await openWith(tester, const Duration(seconds: 102));

      expect(find.text('Schritt 4'), findsOneWidget);
      expect(find.text('1:42'), findsOneWidget);
      expect(find.text('+1 Min'), findsOneWidget);
      expect(find.text('Stopp'), findsOneWidget);
      expect(find.text('Fertig'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('K43: a rung timer shows "Schritt 4" and "Zeit ist um", with '
        '"+1 Min" and "Fertig"', (tester) async {
      await openWith(tester, const Duration(seconds: -1));

      expect(find.text('Schritt 4'), findsOneWidget);
      expect(find.text('Zeit ist um'), findsOneWidget);
      expect(find.text('+1 Min'), findsOneWidget);
      expect(find.text('Fertig'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('K43: on a rung timer there is no "Stopp" and no "fertig"', (
      tester,
    ) async {
      await openWith(tester, const Duration(seconds: -1));

      expect(find.text('Stopp'), findsNothing);
      expect(find.text('fertig'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('K43: "Fertig" takes the timer row away', (tester) async {
      await openWith(tester, const Duration(seconds: -1));

      await tapText(tester, harness, 'Fertig');

      expect(find.text('Zeit ist um'), findsNothing);
      expect(find.byKey(KochmodusTimerBar.extendKey('t-1')), findsNothing);
      expect((await stored(tester, harness)).timers, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('K43: "+1 Min" on a rung timer counts one more minute', (
      tester,
    ) async {
      await openWith(tester, const Duration(seconds: -1));

      await tapText(tester, harness, '+1 Min');

      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('Zeit ist um'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('K43: after "Fertig", "2 Min starten" starts a new timer', (
      tester,
    ) async {
      await openWith(tester, const Duration(seconds: -1));
      await tapText(tester, harness, 'Fertig');

      await tapText(tester, harness, '2 Min starten');

      final timers = (await stored(tester, harness)).timers;
      expect(timers, hasLength(1));
      expect(find.text('2:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
