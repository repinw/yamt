import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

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

      // K11: the sentence stays as in the recipe, whatever is said.
      expect(
        sentence(mixStep),
        findsOneWidget,
        reason: shownSentence(tester, 'Mayonnaise'),
      );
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

  // Rows of the table "Which line a short said word names". Lines are
  // `line-0`, `line-1`; the steps are [steps], [stepLines] what the AI
  // assigned to them, and the cook is at step [at].
  Future<void> sayShort(
    WidgetTester tester, {
    required List<String> lines,
    required List<String> steps,
    required List<StepLines> stepLines,
    required int at,
    required String said,
  }) async {
    final recipe = assignedRecipe(
      ingredients: lines,
      steps: steps,
      symbols: [for (final _ in lines) noodleSymbols.first],
      stepLines: stepLines,
      lineWeights: const {},
    );
    await openGuide(tester, harness, recipe, at);
    await say(tester, said);
  }

  void expectNothingReplaced(CookRun run, List<String> lines, String said) {
    for (var i = 0; i < lines.length; i++) {
      expect(run.lineOf('line-$i')!.amount, isNull, reason: lines[i]);
    }
    expect(run.lines, hasLength(lines.length + 1));
    expect(run.lines.last.text, said);
    expect(run.lines.last.origin, CookLineOrigin.cooking);
  }

  testWidgets('K13: "3 EL Soja" with Sojasauce and Sojaöl in the step '
      'replaces nothing', (tester) async {
    const lines = ['2 EL Sojasauce', '1 EL Sojaöl'];
    await sayShort(
      tester,
      lines: lines,
      steps: ['Sojasauce und Sojaöl verrühren.'],
      stepLines: [
        [(0, 'Sojasauce'), (1, 'Sojaöl')],
      ],
      at: 0,
      said: '3 EL Soja',
    );

    expectNothingReplaced(await stored(tester), lines, '3 EL Soja');
    await close(tester);
  });

  testWidgets('K13: "3 EL Ketchup" with only "2 EL Mayonnaise" replaces '
      'nothing', (tester) async {
    const lines = ['2 EL Mayonnaise'];
    await sayShort(
      tester,
      lines: lines,
      steps: ['Mayonnaise verrühren.'],
      stepLines: [
        [(0, 'Mayonnaise')],
      ],
      at: 0,
      said: '3 EL Ketchup',
    );

    expectNothingReplaced(await stored(tester), lines, '3 EL Ketchup');
    await close(tester);
  });

  testWidgets('K13: "3 EL Soja" with Sojasauce and "200 ml Sojamilch" '
      'replaces Sojasauce only', (tester) async {
    await sayShort(
      tester,
      lines: ['2 EL Sojasauce', '200 ml Sojamilch'],
      steps: ['Sojasauce und Sojamilch verrühren.'],
      stepLines: [
        [(0, 'Sojasauce'), (1, 'Sojamilch')],
      ],
      at: 0,
      said: '3 EL Soja',
    );

    final run = await stored(tester);
    expect(run.lines, hasLength(2));
    expect(run.lineOf('line-0')!.amount, 3);
    expect(run.lineOf('line-1')!.amount, isNull);
    expect(run.lineOf('line-1')!.weighed, isNull);
    await close(tester);
  });

  testWidgets('K13: "3 EL Mayo" at step 1 ignores "2 EL Mayonnaise" of '
      'step 2', (tester) async {
    const lines = ['1 Zwiebel', '2 EL Mayonnaise'];
    await sayShort(
      tester,
      lines: lines,
      steps: ['Zwiebel würfeln.', 'Mayonnaise unterrühren.'],
      stepLines: [
        [(0, 'Zwiebel')],
        [(1, 'Mayonnaise')],
      ],
      at: 0,
      said: '3 EL Mayo',
    );

    expectNothingReplaced(await stored(tester), lines, '3 EL Mayo');
    await close(tester);
  });

  testWidgets('K13: "3 EL Mayo" leaves "1 Zwiebel" of the step unchanged', (
    tester,
  ) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    await say(tester, '3 EL Mayo');

    final run = await stored(tester);
    expect(run.lineOf('line-4')!.amount, 3);
    expect(run.lineOf('line-1')!.amount, isNull);
    expect(run.lineOf('line-1')!.weighed, isNull);
    await close(tester);
  });
}
