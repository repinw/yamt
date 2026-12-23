import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../application/cook_services_harness.dart';
import 'acceptance_harness.dart';
import 'storage_harness.dart';

// P31 (domain part): Salz, Pfeffer, Wasser and a Prise start as "zählt nicht
// mit"; a line that the recipe leaves out starts as "weggelassen". The list of
// words is the one of today (`cookLineNotCounted`).
const _ingredients = [
  'Salz',
  '200 g Linsen',
  '1 Prise Salz',
  '200 ml Wasser',
  'Pfeffer',
  'Kümmel',
];

CookRun _draft() => startService().recipeDraft(
  linsensuppe().copyWith(
    recipeIngredients: _ingredients,
    ignoredRecipeIngredients: const ['Kümmel'],
  ),
);

void main() {
  late CookHarness household;

  setUp(() async => household = await CookHarness.open());

  test('P31: Salz, a Prise, Wasser and Pfeffer start as "zählt nicht mit": '
      'left out and marked', () {
    final run = _draft();

    for (final id in ['line-0', 'line-2', 'line-3', 'line-4']) {
      expect(run.lineOf(id)!.settlement, const LineIgnored(), reason: id);
      expect(run.isNotWeighed(id), isTrue, reason: id);
    }
    expect(run.notWeighed, {'line-0', 'line-2', 'line-3', 'line-4'});
  });

  test('P31: a line that the recipe leaves out starts as "weggelassen", not '
      '"zählt nicht mit"', () {
    final run = _draft();

    expect(run.lineOf('line-5')!.settlement, const LineIgnored());
    expect(run.isNotWeighed('line-5'), isFalse);
  });

  test('P31: an ordinary line starts open and not marked', () {
    final run = _draft();

    expect(run.lineOf('line-1')!.settlement, const LineOpen());
    expect(run.isNotWeighed('line-1'), isFalse);
  });

  test('P31: "1 Prise Salz", "Austauschen", pick "Meersalz": it counts, no '
      'longer "zählt nicht mit"', () {
    final run = _draft().withTakes(
      'line-2',
      const [ItemTake(itemId: 'meersalz', amount: 1)],
    );

    expect(run.isNotWeighed('line-2'), isFalse);
    expect(run.lineOf('line-2')!.settlement, isA<LineAssigned>());
  });

  test('P31: "200 ml Wasser", "Auswahl zurücknehmen": open, the card asks for '
      'it', () {
    final run = _draft().withTakes('line-3', const []);

    expect(run.isNotWeighed('line-3'), isFalse);
    expect(run.lineOf('line-3')!.settlement, const LineOpen());
    expect(run.openCount, 2); // Linsen and Wasser
  });

  test('P31: "Pfeffer", "Weglassen": "weggelassen", not "zählt nicht mit"', () {
    final run = _draft().settle('line-4', const LineIgnored());

    expect(run.lineOf('line-4')!.settlement, const LineIgnored());
    expect(run.isNotWeighed('line-4'), isFalse);
  });

  test('P31: a cooking that starts with the words of today writes exactly the '
      'fields of today', () async {
    final run = _draft();

    await household.runs.create(run);
    await household.runs.pending;

    final raw = (await rawRun(household, run.id))!;
    expect(raw.keys.toSet(), fieldsOf3111);
    expect((await household.runs.load(run.id))!.notWeighed, run.notWeighed);
  });

  test('P31: "Pfeffer" set to "weggelassen" stays "weggelassen" when the '
      'cooking is read again', () async {
    final run = _draft().settle('line-4', const LineIgnored());

    await household.runs.create(run);
    await household.runs.pending;

    final read = (await household.runs.load(run.id))!;
    expect(read.isNotWeighed('line-4'), isFalse);
    expect(read.isNotWeighed('line-0'), isTrue);
    expect(read.notWeighed, run.notWeighed);
    expect((await household.runs.watchAll().first).single.notWeighed, run.notWeighed);
  });

  test('P31: a stored cooking without the field: the left-out lines whose '
      'text does not count are "zählt nicht mit"', () async {
    final run = buildCookRun(
      lines: [
        textLine('line-0', 'Salz', settlement: const LineIgnored()),
        textLine('line-1', '200 g Linsen'),
        textLine('line-2', 'Kümmel', settlement: const LineIgnored()),
        textLine('line-3', '1 Prise Salz', settlement: const LineIgnored()),
        textLine('line-4', 'Salz', settlement: const LineOpen()),
      ],
    );
    await seedVersioned(household, run, generation: 'g1');

    final read = (await household.runs.load(run.id))!;

    expect(read.notWeighed, {'line-0', 'line-3'});
    expect((await household.runs.watchAll().first).single.notWeighed, {
      'line-0',
      'line-3',
    });
  });

  test('P31: a stored cooking with the field (also empty): only the field '
      'decides, so "Pfeffer" can be "weggelassen"', () async {
    final run = buildCookRun(
      lines: [
        textLine('line-0', 'Pfeffer', settlement: const LineIgnored()),
        textLine('line-1', 'Kümmel', settlement: const LineIgnored()),
        textLine('line-2', 'Salz', settlement: const LineIgnored()),
      ],
    );
    await seedVersioned(
      household,
      run,
      notWeighed: const [],
      generation: 'g1',
    );
    expect((await household.runs.load(run.id))!.notWeighed, isEmpty);

    await seedVersioned(
      household,
      run,
      notWeighed: const ['line-1'],
      generation: 'g1',
    );
    final read = (await household.runs.load(run.id))!;
    expect(read.notWeighed, {'line-1'});
    expect(read.isNotWeighed('line-0'), isFalse);
    expect(read.isNotWeighed('line-2'), isFalse);
  });

  test('P31: a stored id of a line that is not left out does not count', () async {
    final run = buildCookRun(
      lines: [
        textLine('line-0', '200 g Linsen'),
        textLine('line-1', 'Salz', settlement: const LineIgnored()),
      ],
    );
    await seedVersioned(
      household,
      run,
      notWeighed: const ['line-0', 'line-1', 'line-9'],
      generation: 'g1',
    );

    final read = (await household.runs.load(run.id))!;

    expect(read.notWeighed, {'line-1'});
    expect(read.isNotWeighed('line-0'), isFalse);
  });
}
