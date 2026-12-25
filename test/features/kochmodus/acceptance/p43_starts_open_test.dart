import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../application/cook_services_harness.dart';
import 'acceptance_harness.dart';
import 'storage_harness.dart';
import 'vorbereiten_harness.dart';

// P43 (P31 retired 2026-12-25): Salz, Pfeffer, Zucker, Wasser and a Prise
// start open like any line; the card asks for them and they count in "Noch N
// offen". What the recipe leaves out starts "weggelassen". A cooking stored
// before the change, whose lines said "zählt nicht mit", stays readable: those
// lines read "nicht gewogen". The rule has no word list: "Safran" starts the
// way "Salz" does.

const _ingredients = [
  'Salz',
  '200 g Linsen',
  '1 Prise Salz',
  '200 ml Wasser',
  'Pfeffer',
  '1 TL Zucker',
  'Safran',
  'Kümmel',
];

CookRun _draft() => startService().recipeDraft(
  linsensuppe().copyWith(
    recipeIngredients: _ingredients,
    ignoredRecipeIngredients: const ['Kümmel'],
  ),
);

void main() {
  group('P43: a new cooking, the draft of the recipe', () {
    late CookHarness household;

    setUp(() async => household = await CookHarness.open());

    for (final (id, text) in [
      ('line-0', 'Salz'),
      ('line-2', '1 Prise Salz'),
      ('line-3', '200 ml Wasser'),
      ('line-4', 'Pfeffer'),
      ('line-5', '1 TL Zucker'),
      ('line-6', 'Safran'),
      ('line-1', '200 g Linsen'),
    ]) {
      test('P43: "$text" starts open, not answered, not "nicht gewogen"', () {
        final run = _draft();

        expect(run.lineOf(id)!.settlement, const LineOpen(), reason: text);
        expect(run.isNotWeighed(id), isFalse, reason: text);
      });
    }

    test('P43: nothing is "nicht gewogen" at the start; every line the recipe '
        'does not leave out is open', () {
      final run = _draft();

      expect(run.notWeighed, isEmpty);
      expect(run.openCount, 7);
    });

    test('P43: a line that the recipe leaves out starts "weggelassen", not '
        '"nicht gewogen"', () {
      final run = _draft();

      expect(run.lineOf('line-7')!.settlement, const LineIgnored());
      expect(run.isNotWeighed('line-7'), isFalse);
    });

    test(
      'P43: a cooking that starts writes exactly the fields of today',
      () async {
        final run = _draft();

        await household.runs.create(run);
        await household.runs.pending;

        final raw = (await rawRun(household, run.id))!;
        expect(raw.keys.toSet(), fieldsOf3111);
        expect((await household.runs.load(run.id))!.notWeighed, isEmpty);
      },
    );
  });

  group('P43: an old stored cooking, lines that said "zählt nicht mit"', () {
    late CookHarness household;

    setUp(() async => household = await CookHarness.open());

    test('P43: stored without the field, a left-out line whose text did not '
        'count is "nicht gewogen"; the others stay "weggelassen"', () async {
      final run = buildCookRun(
        lines: [
          textLine('line-0', 'Salz', settlement: const LineIgnored()),
          textLine('line-1', '200 g Linsen'),
          textLine('line-2', 'Kümmel', settlement: const LineIgnored()),
          textLine('line-3', '1 Prise Salz', settlement: const LineIgnored()),
          textLine('line-4', 'Salz'),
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

    test(
      'P43: stored with the field (also empty), only the field decides',
      () async {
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
      },
    );

    test('P43: a stored id of a line that is open does not make it "nicht '
        'gewogen"', () async {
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
  });

  group('P43: "Vorbereiten" of a new cooking', () {
    const lines = [
      'Salz',
      '1 Prise Salz',
      '200 ml Wasser',
      'Pfeffer',
      '1 TL Zucker',
      'Safran',
      '200 g Linsen',
    ];

    testWidgets('P43: the lines of Salz, a Prise, Wasser, Pfeffer, Zucker and '
        'Safran are "offen", counted in "Noch 7 offen", and the card asks '
        'for the first', (tester) async {
      final v = await Vorbereiten.open(
        tester,
        ingredients: lines,
        stock: [food('meersalz', 'Meersalz', 500)],
      );

      for (var i = 0; i < lines.length; i++) {
        final texts = v.textsOf(v.row('line-$i'));
        expect(texts, contains('offen'), reason: lines[i]);
        expect(texts, isNot(contains('nicht gewogen')), reason: lines[i]);
        expect(texts, isNot(contains('weggelassen')), reason: lines[i]);
      }
      expect(find.text('Noch 7 offen'), findsOneWidget);
      expect(v.flat(v.card), contains('Salz'));
      expect(v.flat(v.card), contains(vorbereitenQuestion));
      // Nothing was answered, so nothing is stored yet: the rows above show
      // that no line starts "nicht gewogen".
    });

    testWidgets('P43: a tap on the open row of Pfeffer brings its line onto '
        'the card', (tester) async {
      final v = await Vorbereiten.open(tester, ingredients: lines);

      await v.tapRow('line-3');

      expect(v.flat(v.card), contains('Pfeffer'));
      expect(v.flat(v.card), isNot(contains('Wasser')));
    });

    testWidgets('P43: a recipe of Salz and Pfeffer only does not show "Alles '
        'bereit": the card asks; after both are answered it does', (
      tester,
    ) async {
      final v = await Vorbereiten.open(
        tester,
        ingredients: const ['Salz', 'Pfeffer'],
      );

      expect(find.text('Alles bereit'), findsNothing);
      expect(find.text('Noch 2 offen'), findsOneWidget);
      expect(v.flat(v.card), contains('Salz'));

      await v.tapOnCard('Weglassen');
      await v.tapOnCard('Weglassen');

      expect(v.flat(v.card), contains('Alles bereit'));
    });

    testWidgets('P43: "Weglassen" on Salz: "weggelassen", not "nicht '
        'gewogen", nothing counts', (tester) async {
      final v = await Vorbereiten.open(tester, ingredients: lines);

      await v.tapOnCard('Weglassen');

      final run = await v.stored();
      expect(run.lineOf('line-0')!.settlement, const LineIgnored());
      expect(run.isNotWeighed('line-0'), isFalse);
      expect(v.textsOf(v.row('line-0')), contains('weggelassen'));
      expect(find.text('Noch 6 offen'), findsOneWidget);
    });

    testWidgets('P43: an old stored cooking with Salz left out by its text '
        'reads "nicht gewogen", is no open line, and "Weglassen" of the '
        'recipe stays "weggelassen"', (tester) async {
      final v = await Vorbereiten.open(
        tester,
        run: vorbereitenRun([
          textLine('s', 'Salz', settlement: const LineIgnored()),
          textLine('k', 'Kümmel', settlement: const LineIgnored()),
          textLine('l', '200 g Linsen'),
        ]),
      );

      expect(v.textsOf(v.row('s')), contains('nicht gewogen'));
      expect(v.textsOf(v.row('k')), contains('weggelassen'));
      expect(find.text('Noch 1 offen'), findsOneWidget);
    });
  });
}
