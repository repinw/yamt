import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../presentation/controllers/kochmodus_controller_harness.dart';
import 'storage_harness.dart';

const _target = KochmodusTarget.recipe(recipeId: 't1');

// P43: the row of a left-out line says "nicht gewogen" only when the run
// holds the line as not weighed (`KochmodusLineView.notCounted`): the lines of
// an old stored cooking that said "zählt nicht mit". Its own file: a file
// with widget tests breaks the plain tests that read the page's controller.
void main() {
  late KochmodusHarness harness;

  setUp(() async => harness = await KochmodusHarness.open());

  Future<Map<String, bool>> notCounted({List<String>? notWeighed}) async {
    final run = buildCookRun(
      lines: [
        textLine('line-0', 'Salz', settlement: const LineIgnored()),
        textLine(
          'line-1',
          '2 TL Paprikapulver',
          settlement: const LineIgnored(),
        ),
      ],
    );
    await seedVersioned(
      harness.cook,
      run,
      notWeighed: notWeighed,
      generation: 'g1',
    );
    await harness.openPage(_target);
    return {
      for (final line in harness.view(_target)!.lines)
        line.line.id: line.notCounted,
    };
  }

  test('P43: a "weggelassen" Salz is left out, a "Nicht wiegen" '
      'Paprikapulver is "nicht gewogen"', () async {
    expect(await notCounted(notWeighed: const ['line-1']), {
      'line-0': false,
      'line-1': true,
    });
  });

  test('P43: a run stored without the field goes by the text, as before '
      'the change', () async {
    expect(await notCounted(), {'line-0': true, 'line-1': false});
  });

  test('P43: a run stored with an empty list has no line "nicht '
      'gewogen"', () async {
    expect(await notCounted(notWeighed: const []), {
      'line-0': false,
      'line-1': false,
    });
  });
}
