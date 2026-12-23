import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/data/cook_run_dto.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../cookbook_new/acceptance/version_store.dart';
import '../../kochmodus/acceptance/acceptance_harness.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import '../cook_run_details_fixtures.dart';
import '../cook_run_fixtures.dart';

// The field `details` of a stored cooking: encrypted JSON of the swaps and the
// originals, left out while there is nothing to say and the document has none.
CookRun _swapped() => cookRunDetailed(
  buildCookRun(),
  versionId: 'v-1',
  swaps: {'line-0': 'Chinakohl'},
  originals: {'line-0': 'Spitzkohl', 'line-1': null},
);

void main() {
  late CookHarness household;

  setUp(() async => household = await CookHarness.open());

  Future<void> settle() => household.runs.pending;

  test('a swap added to a cooking without `details` adds the field', () async {
    final run = buildCookRun();
    await household.runs.create(run);
    await settle();
    expect((await rawRun(household, run.id))!.containsKey('details'), isFalse);

    await household.runs.mutate(
      run.id,
      (r) => r.withSwap('line-0', 'Chinakohl'),
    );
    await settle();

    expect((await rawRun(household, run.id))!['details'], isA<String>());
    expect((await household.runs.load(run.id))!.swapOf('line-0'), 'Chinakohl');
  });

  test('every change sends `details` again, with the same text when nothing '
      'in it changed', () async {
    final run = _swapped();
    await household.runs.create(run);
    await settle();
    final before = (await rawRun(household, run.id))!['details'];

    await household.runs.mutate(run.id, (r) => r.copyWith(portions: 6));
    await settle();

    expect((await rawRun(household, run.id))!['details'], before);
  });

  test('the last swap taken back leaves the field, without any swap', () async {
    final run = _swapped();
    await household.runs.create(run);
    await settle();
    final before = (await rawRun(household, run.id))!['details'];

    await household.runs.mutate(
      run.id,
      (r) => r.withoutSwap('line-0').copyWith(lines: r.lines),
    );
    await settle();

    final raw = (await rawRun(household, run.id))!;
    expect(raw['details'], isA<String>());
    expect(raw['details'], isNot(before));
    expect((await household.runs.load(run.id))!.swaps, isEmpty);
  });

  test('a removed line takes its swap out of the stored details', () async {
    final run = _swapped();
    await household.runs.create(run);
    await settle();

    await household.runs.mutate(run.id, (r) => r.removeLine('line-0'));
    await settle();

    final read = (await household.runs.load(run.id))!;
    expect(read.swaps, isEmpty);
    expect(read.versionId, 'v-1');
  });

  test('an unknown key inside `details` survives a rewrite when a swap '
      'changes', () async {
    final run = _swapped();
    await household.runs.create(run);
    await settle();
    final path = 'households/h1/cook_runs/${run.id}';
    final aad = cookRunDetailsAad(path);
    final reference = household.firestore.doc(path);
    final stored = (await reference.get()).data()!['details'] as String;
    final inside = await household.cipher.decryptJson(stored, aad: aad);
    await reference.update({
      'details': await household.cipher.encryptJson({
        ...inside,
        'future': {'x': 1},
      }, aad: aad),
    });

    await household.runs.mutate(run.id, (r) => r.withSwap('line-1', 'Wirsing'));
    await settle();

    final after = await household.cipher.decryptJson(
      (await reference.get()).data()!['details'] as String,
      aad: aad,
    );
    expect(after['future'], {'x': 1});
    expect(after['swaps'], {'line-0': 'Chinakohl', 'line-1': 'Wirsing'});
    expect(after['originals'], {'line-0': 'Spitzkohl', 'line-1': null});
  });

  test(
    'held commits lose no version, no line "Nicht wiegen", and no swap',
    () async {
      final held = HoldingFirestore();
      final repo = CookRunRepository(
        scope: (householdId: 'h1', firestore: held, cipher: household.cipher),
      );
      final run = _swapped().withNotWeighed('line-1');
      held.holds = true;

      await repo.create(run);
      await repo.mutate(run.id, (r) => r.withSwap('line-1', 'Wirsing'));
      final last = await repo.mutate(run.id, (r) => r.copyWith(portions: 6));

      expect(last.swaps, {'line-0': 'Chinakohl', 'line-1': 'Wirsing'});
      expect(await repo.load(run.id), last);

      held.holds = false;
      await held.landAll();
      await repo.pending;

      final read = (await repo.load(run.id))!;
      expect(read, last);
      expect(read.versionId, 'v-1');
      expect(read.notWeighed, {'line-1'});
      expect(read.swaps, {'line-0': 'Chinakohl', 'line-1': 'Wirsing'});
      expect(read.originals, {'line-0': 'Spitzkohl', 'line-1': null});
    },
  );
}
