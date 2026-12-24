// LK6 / Paket 1: the entry is enough on its own, even when the version is
// deleted later: the version of the run, its steps, its base portions, and
// two optional texts per line.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'last_cook_harness.dart';

void main() {
  group('LK1: the version of the run goes into the record', () {
    for (final (name, versionId) in [
      ('a version id', 'scharf-uuid'),
      ('the version "last-cook"', 'last-cook'),
    ]) {
      test(
        'LK1: a run of $name is recorded under it, through record',
        () async {
          final h = await LastCookHarness.open();
          final run = cookRunWith(recipeRun(), versionId: versionId);

          await h.record(run, [
            cookedMeal(
              mealIdOf(run, 'p'),
              portions: 4,
              foods: const [Food('i-1', 'X', kcal: 800)],
            ),
          ]);

          final own = await h.own('linsensuppe', versionId);
          expect(own, isNotNull);
          expect(own!.versionId, versionId);
          expect(
            await h.own('linsensuppe'),
            isNull,
            reason: 'not the original',
          );
          expect(await h.documentCount(), 1);
        },
      );
    }

    test(
      'LK1: a version cooked leaves the original record as it was',
      () async {
        final h = await LastCookHarness.open();
        final original = recipeRun();
        await h.record(original, [
          cookedMeal(
            mealIdOf(original, 'p'),
            portions: 4,
            foods: const [Food('i-1', 'X', kcal: 800)],
          ),
        ]);
        h.now = h.now.add(const Duration(days: 1));
        final scharf = cookRunWith(
          recipeRun(startedAt: cookRunStart.add(const Duration(days: 1))),
          versionId: 'scharf-uuid',
        );

        await h.record(scharf, [
          cookedMeal(
            mealIdOf(scharf, 'p'),
            portions: 4,
            foods: const [Food('i-1', 'X', kcal: 1200)],
          ),
        ]);

        expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 200);
        expect(
          perPortion((await h.own('linsensuppe', 'scharf-uuid'))!)['kcal'],
          300,
        );
        expect(await h.documentCount(), 2);
      },
    );

    test('LK1: a run without a version is recorded as the original', () async {
      final h = await LastCookHarness.open();
      final run = recipeRun();

      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 4,
          foods: const [Food('i-1', 'X', kcal: 800)],
        ),
      ]);

      expect((await h.own('linsensuppe'))!.versionId, isNull);
    });
  });

  group('LK6: steps and base portions of the run', () {
    test('LK6: the record holds the steps and the base portions', () async {
      final h = await LastCookHarness.open();
      final run = recipeRun(
        portions: 6,
      ); // base portions 4, steps one/two/three
      expect(run.basePortions, 4);

      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 6,
          foods: const [Food('i-1', 'X', kcal: 800)],
        ),
      ]);

      final last = (await h.own('linsensuppe'))!;
      expect(last.steps, ['one', 'two', 'three']);
      expect(last.basePortions, 4, reason: 'not the 6 cooked for');
      final stored = last.toJson();
      expect(stored['steps'], ['one', 'two', 'three']);
      expect(stored['base_portions'], 4);
    });

    test('LK6: steps and base portions survive storing and reading', () async {
      final h = await LastCookHarness.open();
      await h.save(
        h.model(
          'linsensuppe',
          cookedAt: DateTime.utc(2026, 12, 23),
          steps: const ['Linsen waschen', 'Kochen'],
          basePortions: 4,
        ),
      );

      final read = (await h.all()).single;

      expect(read.steps, ['Linsen waschen', 'Kochen']);
      expect(read.basePortions, 4);
    });
  });

  group('LK6: two optional texts per line', () {
    test('LK6: original and swappedTo survive storing and reading', () async {
      final h = await LastCookHarness.open();
      await h.save(
        h.model(
          'linsensuppe',
          cookedAt: DateTime.utc(2026, 12, 23),
          lines: const [
            RecipeLastCookLine(
              text: '200 g Kichererbsen',
              index: 1,
              original: '200 g Linsen',
              swappedTo: '200 g Kichererbsen',
            ),
            RecipeLastCookLine(text: '1 Zwiebel', index: 2),
          ],
        ),
      );

      final read = (await h.all()).single;

      expect(read.lines[0].original, '200 g Linsen');
      expect(read.lines[0].swappedTo, '200 g Kichererbsen');
      expect(read.lines[0].toJson()['original'], '200 g Linsen');
      expect(read.lines[0].toJson()['swapped_to'], '200 g Kichererbsen');
      expect(read.lines[1].original, isNull);
      expect(read.lines[1].swappedTo, isNull);
    });

    test('LK6: a recorded cooking of the Original keeps its own text as '
        'the Original line', () async {
      final h = await LastCookHarness.open();
      final run = recipeRun(lines: [textLine('l1', '200 g Linsen')]);

      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 4,
          foods: const [Food('i-1', 'X', kcal: 8)],
        ),
      ]);

      final line = (await h.own('linsensuppe'))!.lines.single;
      expect(line.original, '200 g Linsen');
      expect(line.swappedTo, isNull);
    });
  });
}
