import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> openSheet(WidgetTester tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);
    await tester.tap(find.byKey(tileKey('line-1')));
    await harness.idle(tester);
  }

  testWidgets('K14: a tap on the tile "Zwiebel" opens "Wiegen" for '
      '"1 Zwiebel"', (tester) async {
    await openSheet(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    expect(
      joined(tester, find.byType(KochmodusWeighSheet)),
      contains('Zwiebel'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K14: typing 90 g and confirming leaves "90 g" without "≈" '
      'and weighs the line at 90 g', (tester) async {
    await openSheet(tester);

    for (final digit in [9, 0]) {
      await tester.tap(find.byKey(KochmodusWeighSheet.digitKey(digit)));
      await tester.pump();
    }
    await tester.tap(find.byKey(KochmodusWeighSheet.confirmKey));
    await harness.idle(tester);

    final text = joined(tester, find.byKey(tileKey('line-1')));
    expect(text, matches(RegExp(r'90\s*g\b')));
    expect(text, isNot(contains('≈')));
    expect(
      (await harness.storedRun(tester, 'recipe-t1')).lineOf('line-1')!.weighed,
      90,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
