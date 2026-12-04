import 'package:flutter_test/flutter_test.dart';

import '../application/cook_services_harness.dart';
import 'acceptance_harness.dart';

const _path = 'households/h1/cook_runs/recipe-t1';

// The generation is the plaintext string field `generation` of the stored
// document, next to the encrypted `payload`.
void main() {
  test('R2a: starting a cooking stores a generation in plain text next to '
      'the payload', () async {
    final household = await CookHarness.open();

    await household.start(startService().recipeDraft(linsensuppe()));

    final raw = (await rawRun(household, 'recipe-t1'))!;
    expect(raw['payload'], isA<String>());
    expect(raw['generation'], isA<String>());
    expect(raw['generation'] as String, isNotEmpty);
  });

  test('R2a: a cooking started again after the first one ended has a '
      'different generation, under the same id', () async {
    final household = await CookHarness.open();
    final service = startService();

    final first = service.recipeDraft(linsensuppe());
    await household.start(first);
    final firstGeneration = await storedGeneration(household, first.id);
    await household.removeRun(first.id);
    await household.settle();
    final second = service.recipeDraft(linsensuppe());
    await household.start(second);
    final secondGeneration = await storedGeneration(household, second.id);

    expect(second.id, first.id);
    expect(second.id, 'recipe-t1');
    expect(firstGeneration, isA<String>());
    expect(secondGeneration, isA<String>());
    expect(secondGeneration, isNot(firstGeneration));
  });

  test('R2a: five cookings one after the other all have their own '
      'generation', () async {
    final household = await CookHarness.open();
    final service = startService();
    final generations = <Object?>[];

    for (var i = 0; i < 5; i++) {
      final run = service.recipeDraft(linsensuppe());
      await household.start(run);
      generations.add(await storedGeneration(household, run.id));
      await household.removeRun(run.id);
      await household.settle();
    }

    expect(generations.whereType<String>(), hasLength(5));
    expect(generations.toSet(), hasLength(5));
  });

  test('R2a: every change of a cooking keeps the generation it had', () async {
    final household = await openRecordingHousehold();
    final run = startService().recipeDraft(linsensuppe());
    await household.runs.create(run);
    await household.runs.pending;
    final generation = (await household.firestore.doc(_path).get())
        .data()!['generation'];
    expect(generation, isA<String>());

    await household.runs.mutate(run.id, (run) => run.copyWith(portions: 6));
    await household.runs.mutate(run.id, (run) => run.copyWith(step: run.step));
    await household.runs.mutate(
      run.id,
      (run) => run.copyWith(portions: run.portions + 1),
    );
    await household.runs.pending;

    final sent = household.firestore.updatesOf(_path);
    expect(sent, isNotEmpty);
    expect([
      for (final data in sent) data['generation'],
    ], everyElement(generation));
    expect(
      (await household.firestore.doc(_path).get()).data()!['generation'],
      generation,
    );
  });
}
