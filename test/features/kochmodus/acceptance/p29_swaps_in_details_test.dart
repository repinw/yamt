import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../recipes/cook_run_details_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../application/cook_services_harness.dart';
import 'acceptance_harness.dart';
import 'storage_harness.dart';

// P29 for the swaps: they are stored in the encrypted field `details` next to
// `payload`, which app 3.11.1 does not know. It reads the payload strictly,
// updates only the payload, and keeps every other field.
CookRun _swapped() => cookRunDetailed(
  buildCookRun(),
  versionId: 'v-1',
  swaps: {'line-0': 'Chinakohl'},
  originals: {'line-0': 'Spitzkohl', 'line-1': null},
);

void main() {
  late CookHarness household;

  setUp(() async => household = await CookHarness.open());

  Future<CookRun> store(CookRun run) async {
    await household.runs.create(run);
    await household.runs.pending;
    return run;
  }

  test('P29: the swaps are one extra field `details`, and the payload has '
      'only the keys of 3.11.1', () async {
    final run = await store(_swapped());

    final raw = (await rawRun(household, run.id))!;

    expect(raw['details'], isA<String>());
    expect(raw.keys.toSet().difference(fieldsOf3111), {
      'version_id',
      'details',
    });
    expectKeysOf3111(await storedPayload(household, run.id));
  });

  test('P29: no food name stands in plaintext in the document', () async {
    final run = await store(_swapped());

    final raw = (await rawRun(household, run.id))!;

    expect(raw.toString(), isNot(contains('Chinakohl')));
    expect(raw.toString(), isNot(contains('Spitzkohl')));
    expect(raw['details'] as String, isNot(contains('Chinakohl')));
    expect(
      (await storedPayload(household, run.id)).toString(),
      isNot(contains('Chinakohl')),
    );
  });

  test('P29: a cooking without swaps has no `details`', () async {
    final run = await store(buildCookRun());

    expect((await rawRun(household, run.id))!.keys.toSet(), fieldsOf3111);
  });

  test(
    'P29: swaps and originals come back from a load and from the watch',
    () async {
      final run = await store(_swapped());

      final loaded = (await household.runs.load(run.id))!;
      final watched = (await household.runs.watchAll().first).single;

      for (final read in [loaded, watched]) {
        expect(read.swaps, {'line-0': 'Chinakohl'});
        expect(read.originals, {'line-0': 'Spitzkohl', 'line-1': null});
        expect(read, run);
      }
    },
  );

  test('P29: a document without `details` has no swaps', () async {
    final run = await store(buildCookRun());

    expect((await household.runs.load(run.id))!.swaps, isEmpty);
  });

  test('P29: the payload in place of `details` does not open: the cooking is '
      'unreadable like one with a bad payload', () async {
    final run = await store(_swapped());
    final reference = household.firestore.doc(
      'households/h1/cook_runs/${run.id}',
    );
    final raw = (await rawRun(household, run.id))!;
    await reference.update({'details': raw['payload']});

    await expectLater(household.runs.load(run.id), throwsA(anything));
    expect(await household.runs.watchAll().first, isEmpty);
  });

  test(
    'P29: a `details` that is no ciphertext makes the cooking unreadable',
    () async {
      final run = await store(_swapped());
      final reference = household.firestore.doc(
        'households/h1/cook_runs/${run.id}',
      );
      await reference.update({'details': 'not sealed'});

      await expectLater(household.runs.load(run.id), throwsA(anything));
      expect(await household.runs.watchAll().first, isEmpty);
    },
  );

  test(
    'P29: an update as 3.11.1 sends it (only the payload) keeps `details`',
    () async {
      final run = await store(_swapped());
      final before = (await rawRun(household, run.id))!;

      final payload = await storedPayload(household, run.id);
      await updateLike3111(household, run.id, {...payload, 'portions': 8});

      final after = (await rawRun(household, run.id))!;
      expect(after['details'], before['details']);
      expect(after['version_id'], 'v-1');
      final read = (await household.runs.load(run.id))!;
      expect(read.portions, 8);
      expect(read.swaps, {'line-0': 'Chinakohl'});
      expect(read.originals, {'line-0': 'Spitzkohl', 'line-1': null});
    },
  );

  test('P29: ids of lines that 3.11.1 removed are ignored', () async {
    final run = await store(_swapped());
    final payload = await storedPayload(household, run.id);
    final lines = [
      for (final line in payload['lines'] as List<dynamic>)
        if ((line as Map<String, dynamic>)['id'] != 'line-0') line,
    ];

    await updateLike3111(household, run.id, {...payload, 'lines': lines});

    final read = (await household.runs.load(run.id))!;
    expect(read.swaps, isEmpty);
    expect(read.swapOf('line-0'), isNull);
    expect(read.originals.containsKey('line-0'), isFalse);
    expect(read.lineOf('line-1'), isNotNull);
  });

  test('P29: a change by the new app after 3.11.1 changed the cooking keeps '
      'the swaps', () async {
    final run = await store(_swapped());
    final payload = await storedPayload(household, run.id);
    await updateLike3111(household, run.id, {...payload, 'portions': 8});

    await household.runs.mutate(run.id, (run) => run.copyWith(guideStep: 1));
    await household.runs.pending;

    final read = (await household.runs.load(run.id))!;
    expect(read.portions, 8);
    expect(read.swaps, {'line-0': 'Chinakohl'});
    expect(read.versionId, 'v-1');
  });
}
