import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../presentation/controllers/kochmodus_controller_harness.dart';
import 'acceptance_harness.dart';

const _path = 'households/h1/cook_runs/recipe-t1';
const _target = KochmodusTarget.recipe(recipeId: 't1');

// The stored document field is the plaintext string `generation`, next to the
// encrypted `payload`. The fake Firestore has no rules, so the tests look at
// what every change sends. A change that is stale on a second, offline device
// is Phone only.
void main() {
  test('R1a: a change of a cooking read with generation g1 sends g1', () async {
    final household = await openRecordingHousehold();
    await seedRecorded(household, buildCookRun(), generation: 'g1');

    await household.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 6),
    );
    await household.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 7),
    );
    await household.runs.pending;

    final sent = household.firestore.updatesOf(_path);
    expect(sent, hasLength(2));
    expect([for (final data in sent) data['generation']], ['g1', 'g1']);
  });

  test('R1a: after the cooking ended and a new one with generation g2 was '
      'stored, a change sends g2 and never g1', () async {
    final household = await openRecordingHousehold();
    await seedRecorded(household, buildCookRun(), generation: 'g1');
    await household.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 6),
    );
    await household.runs.pending;

    // Another device finishes it and starts the recipe again.
    await household.firestore.doc(_path).delete();
    await seedRecorded(household, buildCookRun(portions: 8), generation: 'g2');
    await household.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 9),
    );
    await household.runs.pending;

    final sent = [
      for (final data in household.firestore.updatesOf(_path))
        data['generation'],
    ];
    expect(sent, ['g1', 'g2']);
  });

  test('R1a: a change from the cooking page sends the generation of the '
      'cooking it opened', () async {
    final harness = await KochmodusHarness.open();
    final household = await openRecordingHousehold();
    await seedRecorded(household, buildCookRun(), generation: 'g1');
    harness.runsOverride = household.runs;
    final controller = await harness.openPage(_target);
    expect(harness.view(_target)!.saved, isTrue);

    await controller.setGuide(on: true);
    await household.runs.pending;

    final sent = household.firestore.updatesOf(_path);
    expect(sent, isNotEmpty);
    expect([for (final data in sent) data['generation']], everyElement('g1'));
  });
}
