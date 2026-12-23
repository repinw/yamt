import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../recipes/cook_run_details_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';

// P11 and P12 (kochmodus), F16 and F22 (cookbook): a cooking remembers which
// food took the place of a line (its swap) and, when a Fassung is cooked,
// which line of the Original each line comes from. The line's own text stays
// as it was, so app 3.11.1 still reads it.
void main() {
  final run = buildCookRun();

  group('swaps', () {
    test('P11: withSwap names the new food, the text of the line stays', () {
      final swapped = run.withSwap('line-0', 'Chinakohl');

      expect(swapped.swapOf('line-0'), 'Chinakohl');
      expect(swapped.swaps, {'line-0': 'Chinakohl'});
      expect(swapped.lineOf('line-0')!.text, run.lineOf('line-0')!.text);
      expect(swapped.swapOf('line-1'), isNull);
      expect(run.swapOf('line-0'), isNull);
    });

    test('P11: a second swap of the line replaces the first', () {
      final swapped = run
          .withSwap('line-0', 'Chinakohl')
          .withSwap('line-0', 'Wirsing');

      expect(swapped.swaps, {'line-0': 'Wirsing'});
    });

    test('P11: withoutSwap gives the line its own food again', () {
      final swapped = run.withSwap('line-0', 'Chinakohl');

      expect(swapped.withoutSwap('line-0'), run);
      expect(run.withoutSwap('line-0'), run);
    });

    test('P11: the swaps are no part of the stored payload', () {
      final detailed = cookRunDetailed(
        run,
        versionId: 'v-1',
        swaps: {'line-0': 'Chinakohl'},
        originals: {'line-0': 'Spitzkohl', 'line-1': null},
      );

      expect(detailed.toJson(), run.toJson());
    });

    test('P11: swaps and originals count in ==', () {
      final swapped = run.withSwap('line-0', 'Chinakohl');

      expect(swapped, isNot(run));
      expect(swapped, run.withSwap('line-0', 'Chinakohl'));
      expect(
        cookRunDetailed(run, originals: {'line-0': 'A'}),
        isNot(cookRunDetailed(run, originals: {'line-0': 'B'})),
      );
      expect(
        cookRunDetailed(run, originals: {'line-0': null}),
        isNot(cookRunDetailed(run)),
      );
    });

    test('P11: the other changes of a cooking keep swaps and originals', () {
      final detailed = cookRunDetailed(
        run,
        versionId: 'v-1',
        swaps: {'line-0': 'Chinakohl'},
        originals: {'line-0': 'Spitzkohl'},
      );

      final changed = detailed
          .copyWith(portions: 6)
          .withNotWeighed('line-1')
          .weigh('line-0', 120)
          .withAmount('line-0', 300);

      expect(changed.swapOf('line-0'), 'Chinakohl');
      expect(changed.originalOf('line-0'), 'Spitzkohl');
    });

    test('P11: settling a swapped line as ignored keeps the swap', () {
      final swapped = run.withSwap('line-0', 'Chinakohl');

      expect(
        swapped.settle('line-0', const LineIgnored()).swapOf('line-0'),
        'Chinakohl',
      );
    });

    test('P11: removing the line drops the swap, restoring brings it back', () {
      final swapped = run.withSwap('line-1', 'Chinakohl');
      final before = swapped.lineOf('line-1')!;

      final removed = swapped.removeLine('line-1');
      expect(removed.swaps, isEmpty);

      final restored = removed.restoreLine(
        before,
        index: 1,
        notWeighed: false,
        swappedTo: swapped.swapOf('line-1'),
      );
      expect(restored.swapOf('line-1'), 'Chinakohl');
      expect(restored, swapped);
    });

    test('P11: restoring a line that had no swap leaves none', () {
      final before = run.lineOf('line-1')!;

      final restored = run
          .removeLine('line-1')
          .restoreLine(before, index: 1, notWeighed: false, swappedTo: null);

      expect(restored.swaps, isEmpty);
      expect(restored, run);
    });
  });

  group('the Original line of a line', () {
    test('P12: a cooking of the Original: the text of a recipe line', () {
      expect(run.originalOf('line-0'), run.lineOf('line-0')!.text);
      expect(run.originalOf('line-1'), run.lineOf('line-1')!.text);
    });

    test('P12: a line added while cooking has none', () {
      final added = run.addLine(
        cookLine('line-9', origin: CookLineOrigin.cooking),
      );

      expect(added.originalOf('line-9'), isNull);
    });

    test('P12: a cooking of a Fassung takes it from the originals', () {
      final detailed = cookRunDetailed(
        run,
        versionId: 'v-1',
        originals: {'line-0': 'Spitzkohl', 'line-1': null},
      );

      expect(detailed.originalOf('line-0'), 'Spitzkohl');
      expect(detailed.originalOf('line-1'), isNull);
      expect(detailed.originals, {'line-0': 'Spitzkohl', 'line-1': null});
    });
  });
}
