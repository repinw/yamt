// K79: the ticks on "Bereitlegen" are a checklist of the page: toggled by a
// tap, dropped when the line is left out, kept for "Nicht wiegen".
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_ticked_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

void main() {
  late StreamController<List<CookRun>> runs;
  late CookRun run;
  late ProviderContainer container;
  late KochmodusTarget target;

  setUp(() async {
    run = buildCookRun(
      lines: [
        textLine('a', '250 g Nudeln', settlement: assigned({'nudeln': 250})),
        textLine('b', '1 Prise Salz', settlement: assigned({'salz': 5})),
        textLine('c', '1 TL Kümmel', settlement: assigned({'kuemmel': 5})),
      ],
    );
    target = KochmodusTarget.run(run.id);
    runs = StreamController<List<CookRun>>();
    container = ProviderContainer(
      overrides: [cookRunsProvider.overrideWith((ref) => runs.stream)],
    );
    addTearDown(() async {
      container.dispose();
      await runs.close();
    });
    container
      ..listen(cookRunsProvider, (_, _) {})
      ..listen(kochmodusTickedControllerProvider(target), (_, _) {});
    runs.add([run]);
    await container.read(cookRunsProvider.future);
  });

  Set<String> ticked() =>
      container.read(kochmodusTickedControllerProvider(target));

  Future<void> publish(CookRun next) async {
    run = next;
    runs.add([next]);
    await container.read(cookRunsProvider.future);
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  KochmodusTickedController notifier() =>
      container.read(kochmodusTickedControllerProvider(target).notifier);

  test('K79: nothing is ticked at first', () {
    expect(ticked(), isEmpty);
  });

  test('K79: toggle ticks a line off and a second toggle takes it away', () {
    notifier().toggle('a');
    expect(ticked(), {'a'});

    notifier().toggle('b');
    expect(ticked(), {'a', 'b'});

    notifier().toggle('a');
    expect(ticked(), {'b'});
  });

  test('K79: leaving a line out drops its tick, the others stay', () async {
    notifier()
      ..toggle('a')
      ..toggle('b');

    await publish(run.settle('a', const LineIgnored()));

    expect(ticked(), {'b'});
  });

  test('K79: "Nicht wiegen" keeps the tick', () async {
    notifier().toggle('a');

    await publish(run.withNotWeighed('a'));

    expect(ticked(), {'a'});
  });

  test('K79: a line brought back is not ticked', () async {
    notifier().toggle('a');
    await publish(run.settle('a', const LineIgnored()));

    await publish(run.settle('a', assigned({'nudeln': 250})));

    expect(ticked(), isEmpty);
  });

  test('K79: another cooking has its own ticks', () {
    notifier().toggle('a');

    final other = container.read(
      kochmodusTickedControllerProvider(const KochmodusTarget.run('other')),
    );

    expect(other, isEmpty);
  });
}
