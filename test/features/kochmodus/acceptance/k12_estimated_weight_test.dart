import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('K12: an onion that is not weighed shows "≈ … g" and the '
      'state "wiegen"', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    final tile = find.byKey(tileKey('line-1'));
    expect(joined(tester, tile), matches(RegExp(r'≈\s*\d[\d.,]*\s*g\b')));
    expect(
      find.descendant(of: tile, matching: textExactly('wiegen')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
