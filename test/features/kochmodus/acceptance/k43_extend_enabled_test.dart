import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

// K43 (added 2026-12-24): from the moment the row says "Zeit ist um",
// "+1 Min" can be tapped; it is never grey or locked for a moment.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  CookTimer timer(Duration left) => CookTimer(
    id: 't-1',
    label: 'Schritt 4',
    endsAt: kochmodusTestStart.add(left),
    deviceId: 'dev-1',
  );

  bool extendEnabled(WidgetTester tester) => tester
      .widget<FilledButton>(find.byKey(KochmodusTimerBar.extendKey('t-1')))
      .enabled;

  testWidgets('K43: a timer that rings while the page shows it: from the '
      'first frame of "Zeit ist um" "+1 Min" can be tapped', (tester) async {
    await openExample(
      tester,
      harness,
      at: 3,
      timers: [timer(const Duration(seconds: 2))],
    );
    expect(extendEnabled(tester), isTrue);

    harness.now = kochmodusTestStart.add(const Duration(seconds: 2));
    var rung = false;
    for (var frame = 0; frame < 150; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (find.text('Zeit ist um').evaluate().isNotEmpty) rung = true;
      if (rung) {
        expect(extendEnabled(tester), isTrue, reason: 'frame $frame');
      }
    }
    expect(rung, isTrue, reason: 'the row says "Zeit ist um"');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K43: a timer that rang before the page opened: "+1 Min" can '
      'be tapped at once and works', (tester) async {
    await openExample(
      tester,
      harness,
      at: 3,
      timers: [timer(const Duration(seconds: -1))],
    );

    expect(find.text('Zeit ist um'), findsOneWidget);
    expect(extendEnabled(tester), isTrue);
    await tester.tap(find.byKey(KochmodusTimerBar.extendKey('t-1')));
    await harness.idle(tester);

    expect(find.text('Zeit ist um'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
