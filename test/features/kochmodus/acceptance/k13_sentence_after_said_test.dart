// K13 of the kochmodus criteria (user decision 2026-12-22): a said amount
// changes the tile and the meal, never the sentence of the step, also when the
// step's text names "2 EL Mayonnaise".
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

const _step = '2 EL Mayonnaise verrühren.';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('K13: after "3 EL Mayo" the sentence still names 2 EL, the '
      'tile and the meal say 3 EL', (tester) async {
    await openTextStep(
      tester,
      harness,
      lines: const ['2 EL Mayonnaise'],
      steps: const [_step],
      stepLines: const [
        [(0, 'Mayonnaise')],
      ],
    );

    await sayAmount(tester, harness, '3 EL Mayo');

    expect(
      sentence(_step),
      findsOneWidget,
      reason: shownSentence(tester, 'EL'),
    );
    final rich = tester.widget<RichText>(sentence(_step));
    expect(
      [for (final (_, style) in styledChars(rich.text)) style?.backgroundColor]
          .every((color) => color == null),
      isTrue,
      reason: 'nothing of the sentence is marked',
    );
    final tile = joined(tester, find.byKey(tileKey('line-0')));
    expect(tile, contains('statt 2 EL'));
    expect(tile, contains('≈'));
    final run = await harness.storedRun(tester, 'recipe-t1');
    expect(run.lineOf('line-0')!.amount, 3);
    await closePage(tester);
  });
}
