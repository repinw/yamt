import 'package:flutter_test/flutter_test.dart';

import '../acceptance/p13_pick_harness.dart';
import 'kochmodus_cooking_harness.dart';

// Helpers of the page tests that drive the window "Welches nimmst du?" with
// a food of the search in it (a brand hit, the plain food, the AI estimate).

/// Lets the window of [harness] find [seams]; call it before the page opens.
void usePickSeams(KochmodusCookingHarness harness, PickSeams seams) {
  harness.extraOverrides = pickSearchOverrides(seams);
}

/// Types [word] into the field of the open window and taps the brand hit
/// [code]: a food new to the Vorrat, which the line takes whole or in part.
Future<void> pickBrandHit(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String word,
  String code,
) async {
  await tester.enterText(find.byKey(pickFieldKey), word);
  await harness.idle(tester);
  await tester.tap(pickBrand(code).first);
  await harness.idle(tester);
}

/// Taps "Mit KI schätzen" in the open window.
Future<void> pickByEstimate(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async {
  await tester.tap(find.byKey(pickAiKey));
  await harness.idle(tester);
}
