import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

String _mix(String mayo) =>
    '1 Zwiebel würfeln und mit 1 Dose Thunfisch, 1 Dose Mais und $mayo '
    'verrühren.';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> say(WidgetTester tester, String said) async {
    await tester.tap(find.byKey(KochmodusVoiceBar.speakKey));
    await harness.idle(tester);
    harness.voice.say(said);
    await harness.idle(tester);
  }

  Future<CookRun> stored(WidgetTester tester) =>
      harness.storedRun(tester, 'recipe-t1');

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  // Row of the table: a spoon amount said for "2 EL Mayonnaise".
  for (final (said, amount) in [('3 EL Mayo', '3 EL'), ('1 EL Mayo', '1 EL')]) {
    testWidgets('K13: "2 EL Mayonnaise" said as "$said" is $amount, not '
        'added to 2 EL', (tester) async {
      await openGuide(tester, harness, assignedRecipe(), 1);

      await say(tester, said);

      expect(sentence(_mix('$amount Mayonnaise')), findsOneWidget);
      final tile = find.byKey(tileKey('line-4'));
      final text = joined(tester, tile);
      expect(text, contains('≈'));
      expect(text, contains('statt 2 EL'));
      // Replaced, not added: still the five recipe lines, nothing new.
      final run = await stored(tester);
      expect(run.lines, hasLength(5));
      expect(
        run.lines.where((line) => line.origin == CookLineOrigin.cooking),
        isEmpty,
      );
      await close(tester);
    });
  }

  testWidgets('K13: "1 Zwiebel (≈ 80 g)" said as "Zwiebel 90 g" is 90 g', (
    tester,
  ) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    await say(tester, 'Zwiebel 90 g');

    final run = await stored(tester);
    expect(run.lineOf('line-1')!.weighed, 90);
    expect(run.lines, hasLength(5));
    final text = joined(tester, find.byKey(tileKey('line-1')));
    expect(text, matches(RegExp(r'90\s*g\b')));
    expect(text, isNot(contains('≈')));
    await close(tester);
  });
}
