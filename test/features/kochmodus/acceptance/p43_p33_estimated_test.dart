import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/domain/cooking_changes.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import 'p33_harness.dart';

// P43, P33: "Nicht wiegen" is no change for "Als Fassung merken?", before and
// after the estimate has come. "2 TL Paprikapulver" of the example recipe is
// answered with "Nicht wiegen"; the card never counts it as a change.

void main() {
  test('P33, P43: "Nicht wiegen" before the estimate has come (left out, in '
      'the list of not weighed lines) is no change', () {
    final run = endRun(
      change: (run) => run
          .settle(lineId(paprika), const LineIgnored())
          .withNotWeighed(lineId(paprika)),
    );

    expect(run.isNotWeighed(lineId(paprika)), isTrue);
    expect(cookingParts(cookingLines(run)), isEmpty);
  });

  test('P33, P43: "Nicht wiegen" after the estimate has come (its food, in '
      'the list of not weighed lines) is no change', () {
    final run = endRun(
      change: (run) => run
          .settle(
            lineId(paprika),
            LineAssigned(const [ItemTake(itemId: 'est', amount: 5)]),
          )
          .withNotWeighed(lineId(paprika)),
    );

    expect(
      run.isNotWeighed(lineId(paprika)),
      isTrue,
      reason: 'the estimated line is in the list of not weighed lines',
    );
    expect(cookingParts(cookingLines(run)), isEmpty);
  });

  test('P33, P43: weighing that line at 5 g, as the recipe says, is no change '
      'either', () {
    final run = endRun(
      change: (run) => run
          .settle(
            lineId(paprika),
            LineAssigned(const [ItemTake(itemId: 'est', amount: 5)]),
          )
          .withNotWeighed(lineId(paprika))
          .weigh(lineId(paprika), 5),
    );

    expect(cookingParts(cookingLines(run)), isEmpty);
  });
}
