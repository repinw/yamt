import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

// A line that takes nothing of its item holds "In den Vorrat legen"
// (`CookLineWithoutTake`): a weighed line always does, one nobody weighed
// only where its text names a counted amount.
void main() {
  bool takesNothing(String text, {int? weighed, int take = 0}) {
    final line = textLine(
      'a',
      text,
      weighed: weighed,
      settlement: assigned({'item': take}),
    );
    final run = buildCookRun(lines: [line]);
    return cookLineTakesNothing(run, line);
  }

  test('a weighed line that takes 0 takes nothing, whatever its text', () {
    expect(takesNothing('Salz', weighed: 5), isTrue);
    expect(takesNothing('1 Prise Salz', weighed: 5), isTrue);
  });

  test('a line nobody weighed with a text without an amount takes nothing on '
      'purpose', () {
    expect(takesNothing('Salz'), isFalse);
    expect(takesNothing('1 Prise Salz'), isFalse);
  });

  test('a line that takes something takes something, weighed or not', () {
    expect(takesNothing('200 g Reis', take: 200), isFalse);
    expect(takesNothing('Salz', weighed: 5, take: 5), isFalse);
  });

  test('a line that is open or left out takes nothing the item gives', () {
    final open = textLine('a', 'Salz');
    final ignored = textLine('b', 'Salz', settlement: const LineIgnored());
    final run = buildCookRun(lines: [open, ignored]);

    expect(cookLineTakesNothing(run, open), isFalse);
    expect(cookLineTakesNothing(run, ignored), isFalse);
  });
}
