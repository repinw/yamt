import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

/// The bar of the harness (Ahem font) only gets taller from a text scale of
/// about 3.0; at 1.3 and 2.0 it keeps its height. At 3.0 its top edge is
/// about 16 px higher than at 1.0.
const _growingScale = 3.0;

Future<double> _gapAtEnd(
  WidgetTester tester,
  AcceptanceTab tab,
  double scale,
) async {
  await pumpHomeShell(
    tester,
    tab: tab,
    size: phoneSize,
    vorratFoods: 30,
    recipes: 30,
    calorieEntries: diaryEntries(24),
    textScale: scale,
  );
  await scrollToEnd(tester);
  return barTop(tester) - lastTextBottom(tester);
}

void main() {
  for (final tab in AcceptanceTab.values) {
    testWidgets('K17: ${tab.name}, when the bar grows with the font, the '
        'free space at the end grows with it', (tester) async {
      final normal = await _gapAtEnd(tester, tab, 1);
      final large = await _gapAtEnd(tester, tab, _growingScale);

      expect(
        large,
        greaterThanOrEqualTo(normal - 1),
        reason: 'gap at 1.0: $normal, gap at $_growingScale: $large',
      );
    });
  }
}
