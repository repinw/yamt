// F15, P33: a cook's own amount on a run line at other portions: a recipe
// line grows with them, an added line stays as set.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../cookbook_new/acceptance/recipe_page_harness.dart';

void main() {
  CookRunLine own(CookRunLine line) =>
      line.copyWith(amount: () => 200, amountPortions: () => 4);

  test('P33: a recipe line set to 200 for 4 is 300 at 6 and 100 at 2', () {
    final line = own(runOf(originalLines).lines.first);

    expect(line.amountAt(4), 200);
    expect(line.amountAt(6), 300);
    expect(line.amountAt(2), 100);
  });

  test('P33: an added line stays as set at any portions', () {
    final line = own(addedLine('added-1', '50 g Sahne'));

    expect(line.amountAt(6), 200);
    expect(line.amountAt(1), 200);
  });

  test('P33: a line without an own amount has none', () {
    expect(runOf(originalLines).lines.first.amountAt(6), isNull);
    expect(addedLine('added-1', '50 g Sahne').amountAt(6), isNull);
  });
}
