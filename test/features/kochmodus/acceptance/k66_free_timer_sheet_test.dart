import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show FilledButton;
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

// K66: the sheet of the free timer takes any time with the number keys of
// "Wiegen": minutes, at most 999.
const _freeTimer = Key('kochmodus-free-timer');

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> openOther(WidgetTester tester) async {
    await openExample(tester, harness);
    await tester.tap(find.byKey(_freeTimer));
    await harness.idle(tester);
    await tester.tap(find.text('Andere Zeit'));
    await harness.idle(tester);
  }

  Future<void> type(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      await tester.tap(
        find.byKey(KochmodusWeighSheet.digitKey(int.parse(digit))),
      );
      await tester.pump();
    }
  }

  testWidgets('K66: the sheet offers 5, 10 and 15 Min and "Andere Zeit"', (
    tester,
  ) async {
    await openExample(tester, harness);
    await tester.tap(find.byKey(_freeTimer));
    await harness.idle(tester);

    for (final text in ['5 Min', '10 Min', '15 Min', 'Andere Zeit']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: "Andere Zeit" shows the keys 0 to 9 and the main button', (
    tester,
  ) async {
    await openOther(tester);

    for (var digit = 0; digit <= 9; digit++) {
      expect(
        find.byKey(KochmodusWeighSheet.digitKey(digit)),
        findsOneWidget,
        reason: 'key $digit',
      );
    }
    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final (digits, label, minutes) in [
    ('3', '3 Min starten', 3),
    ('20', '20 Min starten', 20),
    ('999', '999 Min starten', 999),
  ]) {
    testWidgets('K66: typing $digits reads "$label" and starts $minutes:00', (
      tester,
    ) async {
      await openOther(tester);

      await type(tester, digits);

      expect(find.text(label), findsOneWidget);
      await tester.tap(find.byKey(KochmodusWeighSheet.confirmKey));
      await harness.idle(tester);
      final timer = (await stored(tester, harness)).timers.single;
      expect(
        timer.endsAt,
        atMoment(kochmodusTestStart.add(Duration(minutes: minutes))),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final digits in ['', '0']) {
    testWidgets('K66: typing "$digits" leaves the main button off', (
      tester,
    ) async {
      await openOther(tester);

      await type(tester, digits);

      final button = tester.widget<FilledButton>(
        find.byKey(KochmodusWeighSheet.confirmKey),
      );
      expect(button.onPressed, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('K66: a fourth digit changes nothing: at most 999', (
    tester,
  ) async {
    await openOther(tester);

    await type(tester, '9991');

    expect(find.text('999 Min starten'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: a tap on "5 Min" still starts at once', (tester) async {
    await openExample(tester, harness);
    await tester.tap(find.byKey(_freeTimer));
    await harness.idle(tester);

    await tester.tap(find.byKey(KochmodusTimerSheet.choiceKey(0)));
    await harness.idle(tester);

    expect((await stored(tester, harness)).timers, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
