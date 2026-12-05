import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';

void main() {
  group('cookLineForSaidMeasure', () {
    final tomatoes = textLine(
      'tomato',
      '400 g Tomaten',
      settlement: assigned({'tomato': 400}),
    );
    final paste = textLine(
      'paste',
      '2 EL Tomatenmark',
      settlement: assigned({'paste': 30}),
    );

    CookRunLine? find(CookRunLine? whole, List<CookRunLine> stepLines) =>
        cookLineForSaidMeasure(
          'Tomaten',
          'EL',
          whole: whole,
          stepLines: stepLines,
        );

    test('a whole-name line of another step that does not count in the '
        'measure does not block the start of the food', () {
      expect(find(tomatoes, [paste])?.id, 'paste');
    });

    test('a whole-name line of the step that does not count in the measure '
        'blocks it', () {
      expect(find(tomatoes, [tomatoes, paste]), isNull);
    });

    test('a whole-name line that counts wins, also over the step', () {
      final spoons = textLine(
        'tomato',
        '2 EL Tomaten',
        settlement: assigned({'tomato': 30}),
      );

      expect(find(spoons, [paste])?.id, 'tomato');
      expect(find(spoons, [spoons, paste])?.id, 'tomato');
    });

    test('with no whole-name line the start of the food names the line', () {
      expect(find(null, [paste])?.id, 'paste');
    });

    test('with no whole-name line and no line of the step it finds none', () {
      expect(find(null, const []), isNull);
    });
  });
}
