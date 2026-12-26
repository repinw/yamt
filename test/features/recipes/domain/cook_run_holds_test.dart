import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_holds.dart';

import '../../kochmodus/kochmodus_fixtures.dart';
import '../cook_run_fixtures.dart';

// P28 (user 2026-12-26, "abziehen"): a "nicht gewogen" line that kept a jar
// holds only what the other takes leave of it; the takes of the lines that
// are not "nicht gewogen" come first.

// A cooking [id] with one line that takes [take] of the jar, "nicht gewogen"
// when [soft].
CookRun _run(String id, int take, {bool soft = false}) {
  final run = buildCookRun(
    id: 'recipe-$id',
    recipeId: id,
    lines: [
      textLine('a', 'Paprikapulver', settlement: assigned({'jar': take})),
    ],
  );
  return soft ? run.withEstimateNotWeighed('a') : run;
}

void main() {
  group('cookFirmTakes', () {
    test('counts the takes of lines that are not "nicht gewogen"', () {
      final firm = cookFirmTakes([_run('t1', 96), _run('t2', 6, soft: true)]);

      expect(firm, {'jar': 96});
    });

    test('without a cooking nothing is held', () {
      expect(cookFirmTakes(const []), isEmpty);
    });
  });

  group('two "nicht gewogen" cookings and the firm takes', () {
    test('two "nicht gewogen" cookings on one jar hold nothing firm', () {
      final firm = cookFirmTakes([
        _run('t1', 6, soft: true),
        _run('t2', 6, soft: true),
      ]);

      expect(firm['jar'] ?? 0, 0);
    });

    test('96 g firm beside two "nicht gewogen" takes: only the 96 g count, '
        'whatever the jar holds', () {
      final firm = cookFirmTakes([
        _run('t1', 96),
        _run('t2', 6, soft: true),
        _run('t3', 6, soft: true),
      ]);

      expect(firm, {'jar': 96});
    });

    test('an item that is missing from the stock still counts for a firm '
        'take, and a "nicht gewogen" take of it counts for nothing', () {
      final firm = cookFirmTakes([_run('t1', 30), _run('t2', 6, soft: true)]);

      expect(firm, {'jar': 30});
    });
  });
}
