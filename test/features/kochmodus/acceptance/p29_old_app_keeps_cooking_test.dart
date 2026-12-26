import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../application/cook_services_harness.dart';
import 'acceptance_harness.dart';
import 'storage_harness.dart';

// P29 and F23: a cooking with a Fassung and a line "Nicht wiegen" stays
// readable for app version 3.11.1, which reads the payload strictly and
// updates only `payload`.
void main() {
  late CookHarness household;

  setUp(() async => household = await CookHarness.open());

  test('P29: the stored payload of a cooking with a Fassung, a line "Nicht '
      'wiegen", a changed amount and an added line has only the keys of '
      '3.11.1, at every level', () async {
    final run = versionedRun();
    expect(run.isNotWeighed('line-2'), isTrue);

    await household.runs.create(run);
    await household.runs.pending;

    final payload = await storedPayload(household, run.id);
    expectKeysOf3111(payload);
    final lines = payload['lines'] as List<dynamic>;
    final left =
        lines.firstWhere((line) => (line as Map)['id'] == 'line-2') as Map;
    expect(left['settlement'], {'type': 'ignored'});
  });

  test('P29: after a change, the stored payload still has only the keys of '
      '3.11.1', () async {
    final run = versionedRun();
    await household.runs.create(run);
    await household.runs.pending;

    await household.runs.mutate(
      run.id,
      (run) => run.copyWith(portions: 6).withNotWeighed('line-0'),
    );
    await household.runs.pending;

    final payload = await storedPayload(household, run.id);
    expectKeysOf3111(payload);
    final first = (payload['lines'] as List<dynamic>).first as Map;
    expect(first['settlement'], {'type': 'ignored'});
  });

  test('P29: the Fassung and the lines "Nicht wiegen" are plaintext fields '
      'next to the payload', () async {
    final run = versionedRun();

    await household.runs.create(run);
    await household.runs.pending;

    final raw = (await rawRun(household, run.id))!;
    expect(raw['version_id'], 'v-1');
    expect(raw['not_weighed'], ['line-2']);
    expect(raw.keys, containsAll(fieldsOf3111));
    expect(raw.keys.toSet().difference(fieldsOf3111), {
      'version_id',
      'not_weighed',
    });
  });

  test('P29: an update as 3.11.1 sends it (only the payload) keeps both '
      'plaintext fields', () async {
    final run = versionedRun();
    await household.runs.create(run);
    await household.runs.pending;
    final before = (await rawRun(household, run.id))!;

    final payload = await storedPayload(household, run.id);
    await updateLike3111(household, run.id, {...payload, 'portions': 8});

    final after = (await rawRun(household, run.id))!;
    expect(after['version_id'], before['version_id']);
    expect(after['not_weighed'], before['not_weighed']);
    expect(after['generation'], before['generation']);
    expect(after['payload'], isNot(before['payload']));
  });

  test('P29: after 3.11.1 changed the cooking, the new app reads it: an '
      'untouched line is still "nicht gewogen", a line that 3.11.1 '
      'assigned is "nicht gewogen" with that food (P28, 2026-12-26)', () async {
    final run = versionedRun().withNotWeighed('line-0');
    await household.runs.create(run);
    await household.runs.pending;

    // 3.11.1 answers line-0 "Hab ich" with a pick and leaves line-2 alone.
    final payload = await storedPayload(household, run.id);
    final lines = [
      for (final line in payload['lines'] as List<dynamic>)
        if ((line as Map<String, dynamic>)['id'] == 'line-0')
          {...line, 'settlement': assignedByOldApp.toJson()}
        else
          line,
    ];
    await updateLike3111(household, run.id, {...payload, 'lines': lines});

    final read = (await household.runs.load(run.id))!;
    expect(read.lineOf('line-0')!.settlement, assignedByOldApp);
    expect(read.isNotWeighed('line-0'), isTrue);
    expect(read.lineOf('line-2')!.settlement, const LineIgnored());
    expect(read.isNotWeighed('line-2'), isTrue);
    expect(read.versionId, 'v-1');
    expect(read.notWeighed, {'line-0', 'line-2'});
  });

  test('P29: the same holds when the new app watches all runs', () async {
    final run = versionedRun().withNotWeighed('line-0');
    await household.runs.create(run);
    await household.runs.pending;
    final payload = await storedPayload(household, run.id);
    final lines = [
      for (final line in payload['lines'] as List<dynamic>)
        if ((line as Map<String, dynamic>)['id'] == 'line-0')
          {...line, 'settlement': assignedByOldApp.toJson()}
        else
          line,
    ];
    await updateLike3111(household, run.id, {...payload, 'lines': lines});

    final runs = await household.runs.watchAll().first;

    expect(runs, hasLength(1));
    expect(runs.single.isNotWeighed('line-0'), isTrue);
    expect(runs.single.lineOf('line-0')!.settlement, assignedByOldApp);
    expect(runs.single.isNotWeighed('line-2'), isTrue);
  });

  test('P29: a change by the new app after 3.11.1 changed the cooking keeps '
      'the Fassung and what is still "nicht gewogen"', () async {
    final run = versionedRun().withNotWeighed('line-0');
    await household.runs.create(run);
    await household.runs.pending;
    final payload = await storedPayload(household, run.id);
    final lines = [
      for (final line in payload['lines'] as List<dynamic>)
        if ((line as Map<String, dynamic>)['id'] == 'line-0')
          {...line, 'settlement': assignedByOldApp.toJson()}
        else
          line,
    ];
    await updateLike3111(household, run.id, {...payload, 'lines': lines});

    final changed = await household.runs.mutate(
      run.id,
      (run) => run.copyWith(portions: 8),
    );
    await household.runs.pending;

    expect(changed.isNotWeighed('line-0'), isTrue);
    expect(changed.lineOf('line-0')!.settlement, assignedByOldApp);
    expect(changed.isNotWeighed('line-2'), isTrue);
    final raw = (await rawRun(household, run.id))!;
    expect(raw['version_id'], 'v-1');
    expect(raw.containsKey('not_weighed'), isTrue);
    expect((await household.runs.load(run.id))!.notWeighed, {
      'line-0',
      'line-2',
    });
  });

  test('F23: a cooking started in 3.11.1 (no Fassung field) is a cooking of '
      'the Original in the new app', () async {
    await seedRun(household, buildCookRun(), generation: 'g1');

    final read = (await household.runs.load('recipe-t1'))!;

    expect(read.versionId, isNull);
    expect((await household.runs.watchAll().first).single.versionId, isNull);
  });

  test('F23: a cooking that 3.11.1 changed keeps its Fassung for the new '
      'app', () async {
    await seedVersioned(
      household,
      buildCookRun(),
      versionId: 'v-1',
      generation: 'g1',
    );
    final payload = await storedPayload(household, 'recipe-t1');

    await updateLike3111(household, 'recipe-t1', {...payload, 'portions': 5});

    final read = (await household.runs.load('recipe-t1'))!;
    expect(read.portions, 5);
    expect(read.versionId, 'v-1');
  });
}
