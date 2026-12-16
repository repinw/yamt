import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

void main() {
  final banner = find.textContaining('Offene Pläne vom');

  for (final inset in [0.0, 24.0, 48.0]) {
    testWidgets('K19: Tagebuch without meals, $inset px system navigation, '
        'the banner "Offene Pläne vom ..." stands above the bar', (
      tester,
    ) async {
      await pumpHomeShell(
        tester,
        size: phoneSize,
        plans: overduePlans(),
        bottomInset: inset,
      );
      await scrollToEnd(tester);

      expect(banner, findsOneWidget);
      expect(tester.getRect(banner).bottom, lessThan(barTop(tester)));
    });
  }
}
