import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../application/cook_services_harness.dart';
import 'acceptance_harness.dart';
import 'storage_harness.dart';

// F22 (what the cooking remembers): nothing for the Original, else the
// Fassung by its id, or "last-cook". The start service takes it as the named
// parameter `versionId` of `recipeDraft`.
PreparedMeal _recipe() =>
    linsensuppe().copyWith(recipeIngredients: const ['200 g Linsen', 'Salz']);

void main() {
  late CookHarness household;

  setUp(() async => household = await CookHarness.open());

  test('F22: "Original" at 4 and at 6: the cooking remembers no Fassung', () {
    final at4 = startService().recipeDraft(_recipe());
    final at6 = startService().recipeDraft(_recipe(), portions: 6);

    expect(at4.versionId, isNull);
    expect(at6.versionId, isNull);
    expect(at6.portions, 6);
  });

  test('F22: "Mit Hähnchenhack": the cooking remembers that Fassung by its '
      'id', () {
    final run = startService().recipeDraft(_recipe(), versionId: 'v-7');

    expect(run.versionId, 'v-7');
  });

  test('F22: "Wie letztes Mal": the cooking remembers "last-cook"', () {
    final run = startService().recipeDraft(
      _recipe(),
      portions: 6,
      versionId: 'last-cook',
    );

    expect(run.versionId, 'last-cook');
    expect(run.portions, 6);
  });

  test('F22: the start chooses nothing from the Vorrat: every line starts '
      'open as today, also with a Fassung', () {
    final run = startService().recipeDraft(_recipe(), versionId: 'v-7');

    expect(run.lineOf('line-0')!.settlement, const LineOpen());
    expect(run.reservations, isEmpty);
  });

  test('F22: the Fassung of a cooking never changes', () {
    final run = cookRunWith(buildCookRun(), versionId: 'v-1');

    final changed = run
        .copyWith(portions: 6)
        .withNotWeighed('line-0')
        .weigh('line-1', 100)
        .settle('line-0', const LineIgnored())
        .withTakes('line-1', const [ItemTake(itemId: 'i1', amount: 5)])
        .removeLine('line-1');

    expect(run.versionId, 'v-1');
    expect(changed.versionId, 'v-1');
  });

  test('F22: a Fassung cooked: the cooking remembers the Original line of '
      'each line, null for an added line', () {
    final run = startService().recipeDraft(
      _recipe(),
      versionId: 'v-7',
      originals: const ['200 g Lauch', null],
    );

    expect(run.originals, {'line-0': '200 g Lauch', 'line-1': null});
    expect(run.originalOf('line-0'), '200 g Lauch');
    expect(run.originalOf('line-1'), isNull);
    expect(run.swaps, isEmpty);
  });

  test('F22: a cooking of the Original remembers no originals, and each line '
      'is its own', () {
    final run = startService().recipeDraft(_recipe());

    expect(run.originals, isEmpty);
    expect(run.originalOf('line-0'), '200 g Linsen');
    expect(run.originalOf('line-1'), 'Salz');
  });

  test('F22: a cooking of the Original has no Fassung', () {
    expect(buildCookRun().versionId, isNull);
  });

  test('F22: the Fassung is stored in the plaintext field `version_id` and '
      'comes back', () async {
    final run = startService().recipeDraft(_recipe(), versionId: 'v-7');

    await household.runs.create(run);
    await household.runs.pending;

    expect((await rawRun(household, run.id))!['version_id'], 'v-7');
    expect((await household.runs.load(run.id))!.versionId, 'v-7');
    expect((await household.runs.watchAll().first).single.versionId, 'v-7');
  });

  test('F22: "last-cook" is stored like any Fassung id', () async {
    final run = startService().recipeDraft(_recipe(), versionId: 'last-cook');

    await household.runs.create(run);
    await household.runs.pending;

    expect((await rawRun(household, run.id))!['version_id'], 'last-cook');
  });

  test('F22: the Original stores no `version_id`', () async {
    final run = startService().recipeDraft(_recipe());

    await household.runs.create(run);
    await household.runs.pending;

    expect((await rawRun(household, run.id))!.keys.toSet(), fieldsOf3111);
  });

  test('F22: every change of the cooking keeps its Fassung', () async {
    final run = cookRunWith(buildCookRun(), versionId: 'v-1');
    await household.runs.create(run);
    await household.runs.pending;

    final changed = await household.runs.mutate(
      run.id,
      (run) => run.copyWith(portions: 8).settle('line-0', const LineShopping()),
    );
    await household.runs.pending;

    expect(changed.versionId, 'v-1');
    expect((await household.runs.load(run.id))!.versionId, 'v-1');
    expect((await rawRun(household, run.id))!['version_id'], 'v-1');
  });
}
