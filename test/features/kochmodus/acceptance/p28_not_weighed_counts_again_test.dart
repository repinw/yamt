import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';

const _paprika = 'line-0';

// P28 and the domain part of P29: a line "Nicht wiegen" is a line that the
// run leaves out and remembers as "nicht gewogen" (`notWeighed`); a later
// weighing, pick or opening makes it count again.
CookRun _run({LineSettlement settlement = const LineOpen(), int? weighed}) =>
    buildCookRun(
      lines: [
        textLine(
          _paprika,
          '2 TL Paprikapulver',
          settlement: settlement,
          weighed: weighed,
        ),
        textLine('line-1', '200 g Reis'),
      ],
    );

CookRun _notWeighed() => _run().withNotWeighed(_paprika);

const _take = ItemTake(itemId: 'paprika-edelsuess', amount: 6);

void main() {
  test('P28: `withNotWeighed` itself (used when the pick cannot be kept, '
      'e.g. "1 Handvoll Nüsse" of a food in grams; `cookWithoutWeighing` '
      'keeps a pick otherwise, 2026-12-26): it counts nothing, the pick and '
      'the 6 g held go', () {
    final run = _run(settlement: LineAssigned(const [_take]));
    expect(reservationsOf([run]), {'paprika-edelsuess': 6});

    final changed = run.withNotWeighed(_paprika);

    expect(changed.isNotWeighed(_paprika), isTrue);
    expect(changed.notWeighed, {_paprika});
    expect(changed.lineOf(_paprika)!.settlement, const LineIgnored());
    expect(reservationsOf([changed]), isEmpty);
  });

  test('P28: "Nicht wiegen" on a weighed line: the weight goes', () {
    final changed = _run(weighed: 5).withNotWeighed(_paprika);

    expect(changed.isNotWeighed(_paprika), isTrue);
    expect(changed.lineOf(_paprika)!.settlement, const LineIgnored());
    expect(changed.lineOf(_paprika)!.weighed, isNull);
  });

  test('P28: "Nicht wiegen" touches only its line', () {
    final run = _run();

    final changed = run.withNotWeighed(_paprika);

    expect(changed.lineOf('line-1'), run.lineOf('line-1'));
    expect(changed.isNotWeighed('line-1'), isFalse);
  });

  test('P28: "Nicht wiegen" on a line that the run does not have throws a '
      'StateError', () {
    expect(() => _run().withNotWeighed('line-9'), throwsStateError);
  });

  test('P28: "Austauschen" with a pick: swapped, counts, held', () {
    final changed = _notWeighed().withTakes(_paprika, const [_take]);

    expect(changed.isNotWeighed(_paprika), isFalse);
    expect(changed.notWeighed, isEmpty);
    expect(changed.lineOf(_paprika)!.settlement, LineAssigned(const [_take]));
    expect(reservationsOf([changed]), {'paprika-edelsuess': 6});
  });

  test('P28: a pick settled on the line counts it again', () {
    final changed = _notWeighed().settle(_paprika, LineAssigned(const [_take]));

    expect(changed.isNotWeighed(_paprika), isFalse);
    expect(changed.notWeighed, isEmpty);
  });

  test(
    'P28: "Auswahl zurücknehmen": the line is open, not "nicht gewogen"',
    () {
      final changed = _notWeighed().withTakes(_paprika, const []);

      expect(changed.lineOf(_paprika)!.settlement, const LineOpen());
      expect(changed.isNotWeighed(_paprika), isFalse);
      expect(changed.notWeighed, isEmpty);
    },
  );

  test('P28: weighing 5 g in a step: the line counts with 5 g, no longer '
      '"nicht gewogen"', () {
    final changed = _notWeighed().weigh(_paprika, 5);

    final line = changed.lineOf(_paprika)!;
    expect(line.weighed, 5);
    // A line that counts by its weight is not left out (today a weighed line
    // without a pick is open with `weighed` set).
    expect(line.settlement, isNot(isA<LineIgnored>()));
    expect(changed.isNotWeighed(_paprika), isFalse);
    expect(changed.notWeighed, isEmpty);
  });

  test('P28: picking a food in a step counts the line again', () {
    final changed = _notWeighed().withTakes(_paprika, const [_take]);

    expect(changed.isNotWeighed(_paprika), isFalse);
    expect(changed.lineOf(_paprika)!.settlement, isA<LineAssigned>());
  });

  test('P28: "Weglassen" is not "nicht gewogen": the line stays left out, '
      'without the mark', () {
    final changed = _notWeighed().settle(_paprika, const LineIgnored());

    expect(changed.lineOf(_paprika)!.settlement, const LineIgnored());
    expect(changed.isNotWeighed(_paprika), isFalse);
    expect(changed.notWeighed, isEmpty);
  });

  test('P28: a change of the amount keeps "nicht gewogen"', () {
    final changed = _notWeighed().withAmount(_paprika, 3);

    expect(changed.isNotWeighed(_paprika), isTrue);
    expect(changed.lineOf(_paprika)!.settlement, const LineIgnored());
  });

  test('P28: undo of "Weglassen" brings "nicht gewogen" back', () {
    final run = _notWeighed();
    final before = run.lineOf(_paprika)!;
    final wasNotWeighed = run.isNotWeighed(_paprika);

    final left = run.settle(_paprika, const LineIgnored());
    final undone = left.restoreLine(
      before,
      index: 0,
      notWeighed: wasNotWeighed,
      swappedTo: null,
    );

    expect(left.isNotWeighed(_paprika), isFalse);
    expect(undone.isNotWeighed(_paprika), isTrue);
    expect(undone, run);
  });

  test('P28: undo of "Austauschen" brings "nicht gewogen" back', () {
    final run = _notWeighed();
    final before = run.lineOf(_paprika)!;

    final swapped = run.withTakes(_paprika, const [_take]);
    final undone = swapped.restoreLine(
      before,
      index: 0,
      notWeighed: true,
      swappedTo: null,
    );

    expect(undone.isNotWeighed(_paprika), isTrue);
    expect(undone.lineOf(_paprika), before);
  });

  test('P28: removing the line drops its mark; undo gets it back', () {
    final run = _notWeighed();
    final before = run.lineOf(_paprika)!;

    final removed = run.removeLine(_paprika);
    final undone = removed.restoreLine(
      before,
      index: 0,
      notWeighed: true,
      swappedTo: null,
    );

    expect(removed.notWeighed, isEmpty);
    expect(undone.isNotWeighed(_paprika), isTrue);
    expect(undone, run);
  });

  test('P28: restoring a line that was not "nicht gewogen" does not mark '
      'it', () {
    final run = _run();
    final before = run.lineOf(_paprika)!;

    final undone = run
        .removeLine(_paprika)
        .restoreLine(before, index: 0, notWeighed: false, swappedTo: null);

    expect(undone.isNotWeighed(_paprika), isFalse);
    expect(undone, run);
  });

  test('P28: a line that is not "nicht gewogen" is not marked', () {
    expect(_run().isNotWeighed(_paprika), isFalse);
    expect(_run().notWeighed, isEmpty);
  });

  test('P29: the mark and the Fassung are not in the stored form, but part of '
      'the equality', () {
    final plain = _run();
    final marked = cookRunWith(
      _run(settlement: const LineIgnored()),
      versionId: 'v-1',
      notWeighed: {_paprika},
    );

    expect(marked.toJson().keys, isNot(contains('version_id')));
    expect(marked.toJson().keys, isNot(contains('not_weighed')));
    expect(marked.toJson().keys, plain.toJson().keys);
    expect(cookRunWith(_run(settlement: const LineIgnored())), isNot(marked));
    expect(
      cookRunWith(_run(settlement: const LineIgnored()), versionId: 'v-1'),
      isNot(marked),
    );
    expect(
      cookRunWith(
        _run(settlement: const LineIgnored()),
        versionId: 'v-1',
        notWeighed: {_paprika},
      ),
      marked,
    );
  });

  group('P28: a "nicht gewogen" line that kept a pick (2026-12-26)', () {
    // As "Nicht wiegen" leaves a line that holds its pick (`withNotWeighed`
    // would drop the pick).
    CookRun kept() =>
        _run(settlement: LineAssigned(const [_take]))
            .withEstimateNotWeighed(_paprika);

    test('it is "nicht gewogen" with its food', () {
      final run = kept();

      expect(run.isNotWeighed(_paprika), isTrue);
      expect(run.lineOf(_paprika)!.settlement, LineAssigned(const [_take]));
      expect(reservationsOf([run]), {'paprika-edelsuess': 6});
    });

    test('picking or swapping another food by hand clears the mark', () {
      final changed = kept().withTakes(_paprika, const [
        ItemTake(itemId: 'other', amount: 6),
      ]);

      expect(changed.isNotWeighed(_paprika), isFalse);
      expect(changed.notWeighed, isEmpty);
      expect(
        changed.lineOf(_paprika)!.settlement,
        LineAssigned(const [ItemTake(itemId: 'other', amount: 6)]),
      );
    });

    test('a new amount of the same food keeps the mark', () {
      final changed = kept().withTakes(_paprika, const [
        ItemTake(itemId: 'paprika-edelsuess', amount: 12),
      ]);

      expect(changed.isNotWeighed(_paprika), isTrue);
    });

    test('picking the kept food again by hand clears the mark; changing only '
        'its amount (`recounted`) keeps it', () {
      final again = kochmodusPicked(kept(), _paprika, null, null, null);
      final amount = kochmodusPicked(
        kept(),
        _paprika,
        null,
        null,
        null,
        'paprika-edelsuess',
      );

      expect(again.isNotWeighed(_paprika), isFalse);
      expect(amount.isNotWeighed(_paprika), isTrue);
    });

    test('weighing it clears the mark', () {
      final changed = kept().weigh(_paprika, 5);

      expect(changed.isNotWeighed(_paprika), isFalse);
    });
  });
}
