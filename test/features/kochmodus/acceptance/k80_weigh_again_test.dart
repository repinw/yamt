// K80, K81: "Doch wiegen" stands in the place of "Nicht wiegen" on a line that
// is on "Nicht wiegen" and brings the line back as it was before: its food,
// its weight or estimate, its swap, its rest on the shopping list. The
// estimated food of "Nicht wiegen" goes and leaves nothing in the Vorrat,
// after it landed and while it is on its way. Where the page cannot know the
// line as it was, it asks "Welches nimmst du?" and picks nothing itself.
//
// The expectations come from the table of K80 only. Whether "Nicht wiegen"
// takes from a food already chosen is not tested here (open, P43/P19/P28).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_run_discard_service.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'p13_pick_harness.dart'
    show PickQueries, PickSeams, pickOwn, pickSearchOverrides;
import 'p43_harness.dart' show takenItemIds;
import 'recipe_step_acceptance_harness.dart';
import 'rueckfrage_harness.dart' show tapDiscard;

// The lines: 0 "2 TL Paprikapulver" (weighed 120 g), 1 "1 Zwiebel" (the
// estimate "≈ 80 g", "wiegen"), 2 "240 g Reis" (180 g of its own amount; the
// rest of 60 g on the shopping list), 3 "800 g Spitzkohl" swapped to
// "Chinakohl", 4 "Zimt" (no food known; a run with an open
// line goes to "Vorbereiten", so no line is open here).
const _lines = [
  '2 TL Paprikapulver',
  '1 Zwiebel',
  '240 g Reis',
  '800 g Spitzkohl',
  '2 TL Zimt',
];
const _foods = ['Paprikapulver', 'Zwiebel', 'Reis', 'Spitzkohl', 'Zimt'];

/// How the cook reaches the menu of a line.
enum _How {
  /// A tap on the tile at a step, then "Optionen" of "Wiegen" (K81).
  step,

  /// A tap on the text of the tile on "Bereitlegen" (K80).
  mise,
}

/// What of a cooking tells how a line stands: its lines (with the rest), the
/// swaps, what is held, the shopping list, the foods the cooking added.
List<Object?> _facets(CookRun run, String lineId, {bool added = true}) => [
  run.lines,
  run.swaps,
  run.reservations,
  run.shoppingCount,
  if (added) run.addedItemIds,
  run.isNotWeighed(lineId),
];

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  List<InventoryItem> stock() => [
    stockItem('paprika', 500).copyWith(name: 'Paprikapulver'),
    stockItem(
      'onion',
      6000,
      unit: InventoryAmountUnit.piece,
      scale: 1000,
      servingQuantity: 80,
      servingQuantityUnit: 'g',
    ).copyWith(name: 'Zwiebel'),
    stockItem('basmati', 5000).copyWith(name: 'Reis'),
    stockItem('kohl', 5000).copyWith(name: 'Chinakohl'),
    stockItem('onion2', 800).copyWith(name: 'Rote Zwiebeln'),
  ];

  Future<void> open(
    WidgetTester tester, {
    PickSeams seams = const PickSeams(estimateFails: true),
    bool mise = false,
    Set<String> notWeighed = const {},
  }) async {
    harness.extraOverrides = pickSearchOverrides(seams);
    await openLines(
      tester,
      harness,
      lines: _lines,
      foods: _foods,
      settlements: [
        assigned({'paprika': 120}),
        assigned({'onion': 1000}),
        assigned({'basmati': 180}),
        assigned({'kohl': 800}),
        const LineIgnored(),
      ],
      stock: stock(),
      mise: mise,
      notWeighed: notWeighed,
      swaps: const {'line-3': 'Chinakohl'},
      edits: {
        0: (line) => line.copyWith(weighed: () => 120),
        2: (line) => line.copyWith(amount: () => 180, amountPortions: () => 4),
      },
    );
  }

  Finder tile(int i) => find.byKey(tileKey('line-$i'));
  Finder shown(int i, _How how) => how == _How.mise ? prepTile(i) : tile(i);

  Future<void> openMenu(WidgetTester tester, int i, _How how) async {
    if (how == _How.mise) {
      await openLineMenuOnMise(tester, harness, 'line-$i');
    } else {
      await tester.tap(tile(i));
      await harness.idle(tester);
      await openWeighOptions(tester, harness);
    }
  }

  Future<void> choose(
    WidgetTester tester,
    int i,
    _How how,
    String entry,
  ) async {
    await openMenu(tester, i, how);
    await tapLineEntry(tester, harness, entry);
  }

  Future<CookRun> run(WidgetTester tester) => stored(tester, harness);

  List<String> vorratIds() => [
    for (final item in harness.cook.inventory.items) item.id,
  ];

  // The rows of the table that need nothing special: the line stands as it
  // did, as the stored cooking and as the tile read it.
  for (final how in _How.values) {
    for (final (name, line) in [
      ('its Vorrat item and the estimate "≈ 80 g", "wiegen"', 1),
      ('its Vorrat item, weighed "120 g"', 0),
      ('a swap to "Chinakohl", "statt Spitzkohl"', 3),
      ('200 g of its amount on the shopping list', 2),
    ]) {
      testWidgets('K80: ${how.name}: before "Nicht wiegen" the line had '
          '$name: "Doch wiegen" brings it back as it was', (tester) async {
        await open(tester, mise: how == _How.mise);
        if (line == 2) {
          await tester.runAsync(
            () => harness.cook.runs.mutate(
              kochenRunId,
              (run) => kochmodusWithRest(run, 'line-2', '60 g Reis'),
            ),
          );
          await harness.idle(tester);
        }
        final before = await run(tester);
        final textBefore = joined(tester, shown(line, how));
        expect(before.isNotWeighed('line-$line'), isFalse);
        if (line == 2) {
          expect(before.shoppingCount, greaterThan(0), reason: 'the rest');
        }

        await choose(tester, line, how, 'Nicht wiegen');
        expect(
          (await run(tester)).isNotWeighed('line-$line'),
          isTrue,
          reason: 'it is on "Nicht wiegen"',
        );
        expect(joined(tester, shown(line, how)), contains('nicht gewogen'));

        await choose(tester, line, how, 'Doch wiegen');

        expect(lineMenu, findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byKey(pickWindowKey), findsNothing, reason: 'no asking');
        final after = await run(tester);
        expect(after.isNotWeighed('line-$line'), isFalse);
        expect(_facets(after, 'line-$line'), _facets(before, 'line-$line'));
        expect(joined(tester, shown(line, how)), textBefore);
        expect(
          joined(tester, shown(line, how)),
          isNot(contains('nicht gewogen')),
        );
      });
    }
  }

  testWidgets('K80: the estimate "≈ 80 g" and "wiegen" stand again on the '
      'tile after "Doch wiegen"', (tester) async {
    await open(tester);
    await choose(tester, 1, _How.step, 'Nicht wiegen');

    await choose(tester, 1, _How.step, 'Doch wiegen');

    final text = joined(tester, tile(1));
    expect(text, matches(RegExp(r'≈\s*80\s*g\b')));
    expect(
      find.descendant(of: tile(1), matching: textExactly('wiegen')),
      findsOneWidget,
    );
  });

  for (final how in _How.values) {
    testWidgets('K80: ${how.name}: the estimate has landed ("nicht gewogen · '
        '≈ …"): "Doch wiegen" brings the line back and the estimated food '
        'leaves nothing in the Vorrat', (tester) async {
      await open(tester, seams: const PickSeams(), mise: how == _How.mise);
      final before = await run(tester);
      final textBefore = joined(tester, shown(4, how));
      final foodsBefore = vorratIds();

      await choose(tester, 4, how, 'Nicht wiegen');
      await harness.idle(tester);
      final waiting = await run(tester);
      expect(
        waiting.lineOf('line-4')!.addedItemIds,
        isNotEmpty,
        reason: 'the estimate landed: a food of this cooking',
      );
      expect(joined(tester, shown(4, how)), contains('nicht gewogen'));

      await choose(tester, 4, how, 'Doch wiegen');
      await harness.idle(tester);

      final after = await run(tester);
      expect(
        _facets(after, 'line-4', added: false),
        _facets(before, 'line-4', added: false),
      );
      expect(after.lineOf('line-4')!.addedItemIds, isEmpty);
      // The estimated food is dropped by the cooking, so finish and discard
      // still delete it.
      expect(after.droppedItemIds, waiting.lineOf('line-4')!.addedItemIds);
      expect(
        after.addedItemIds,
        waiting.lineOf('line-4')!.addedItemIds.toSet(),
      );
      expect(vorratIds(), foodsBefore, reason: 'nothing of the estimate');
      expect(joined(tester, shown(4, how)), textBefore);
    });
  }

  for (final how in _How.values) {
    testWidgets(
      'K80: ${how.name}: estimate still on its way: "Doch wiegen" brings '
      'the line back and the late estimate is dropped',
      (tester) async {
        final queries = PickQueries()..estimateGate = Completer<void>();
        addTearDown(() {
          if (!queries.estimateGate!.isCompleted) {
            queries.estimateGate!.complete();
          }
        });
        await open(
          tester,
          seams: PickSeams(queries: queries),
          mise: how == _How.mise,
        );
        final before = await run(tester);
        final textBefore = joined(tester, shown(4, how));
        final foodsBefore = vorratIds();

        await choose(tester, 4, how, 'Nicht wiegen');
        expect(
          queries.estimates,
          hasLength(1),
          reason: 'the estimate is asked',
        );
        expect(joined(tester, shown(4, how)), contains('nicht gewogen'));
        await choose(tester, 4, how, 'Doch wiegen');
        queries.estimateGate!.complete();
        await harness.idle(tester);
        await harness.idle(tester);

        final after = await run(tester);
        expect(
          _facets(after, 'line-4', added: false),
          _facets(before, 'line-4', added: false),
        );
        final line = after.lineOf('line-4')!;
        expect(
          line.addedItemIds,
          isEmpty,
          reason: 'the late food is not on it',
        );
        expect(line.settlement, before.lineOf('line-4')!.settlement);
        // The run may list the late food in droppedItemIds (so finish and
        // discard delete it); on the line it must not be.
        expect(
          takenItemIds(line),
          takenItemIds(before.lineOf('line-4')!),
          reason: 'takes unchanged',
        );
        expect(
          vorratIds(),
          foodsBefore,
          reason: 'nothing of the late estimate',
        );
        expect(joined(tester, shown(4, how)), textBefore);
        expect(joined(tester, shown(4, how)), isNot(contains('nicht gewogen')));
      },
    );
  }

  for (final how in _How.values) {
    testWidgets('K80: ${how.name}: a line that was open before "Nicht wiegen" '
        '(here: "nicht gewogen" without a known food): "Doch wiegen" opens '
        '"Welches nimmst du?" at once; closing it leaves the line "nicht '
        'gewogen", it never becomes open', (tester) async {
      await open(tester, mise: how == _How.mise, notWeighed: {'line-4'});
      expect(joined(tester, shown(4, how)), contains('nicht gewogen'));

      await choose(tester, 4, how, 'Doch wiegen');

      expect(find.byKey(pickWindowKey), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);
      expect(find.byKey(pickWindowKey), findsNothing);
      final after = await run(tester);
      expect(after.isNotWeighed('line-4'), isTrue);
      expect(after.lineOf('line-4')!.settlement, isNot(isA<LineOpen>()));
      expect(joined(tester, shown(4, how)), contains('nicht gewogen'));
    });
  }

  testWidgets('K80: a line answered "Nicht wiegen" on the card of '
      '"Vorbereiten": "Doch wiegen" at a step opens "Welches nimmst du?"', (
    tester,
  ) async {
    // What the card leaves in the stored cooking: the line on "Nicht wiegen",
    // no food the page knows (the estimate failed or never came).
    await open(tester, notWeighed: {'line-0'});

    await choose(tester, 0, _How.step, 'Doch wiegen');

    expect(find.byKey(pickWindowKey), findsOneWidget);
  });

  testWidgets('K80: left out, then "Nicht wiegen", then "Doch wiegen": left '
      'out again; "Doch dazugeben" then brings back the state before '
      '"Weglassen"', (tester) async {
    await open(tester, mise: true);
    final before = await run(tester);
    final textBefore = joined(tester, prepTile(1));
    await choose(tester, 1, _How.mise, 'Weglassen');
    expect(joined(tester, prepTile(1)), contains('weggelassen'));
    await choose(tester, 1, _How.mise, 'Nicht wiegen');
    expect(joined(tester, prepTile(1)), contains('nicht gewogen'));

    await choose(tester, 1, _How.mise, 'Doch wiegen');
    await harness.idle(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    expect(joined(tester, prepTile(1)), contains('weggelassen'));
    expect((await run(tester)).isNotWeighed('line-1'), isFalse);
    await choose(tester, 1, _How.mise, 'Doch dazugeben');
    await harness.idle(tester);
    expect(find.byKey(pickWindowKey), findsNothing);
    expect(_facets(await run(tester), 'line-1'), _facets(before, 'line-1'));
    expect(joined(tester, prepTile(1)), textBefore);
  });

  testWidgets('K80: the estimated food cannot be removed at "Doch wiegen": '
      'it stays in the Vorrat for now, finishing and discarding still '
      'delete it', (tester) async {
    await open(tester, seams: const PickSeams());
    final foodsBefore = vorratIds();
    await choose(tester, 4, _How.step, 'Nicht wiegen');
    await harness.idle(tester);
    final estimate = (await run(tester)).lineOf('line-4')!.addedItemIds;
    expect(estimate, isNotEmpty);
    expect(vorratIds(), containsAll(estimate));

    harness.cook.inventory.saves = false;
    await choose(tester, 4, _How.step, 'Doch wiegen');
    await harness.idle(tester);
    harness.cook.inventory.saves = true;

    final after = await run(tester);
    expect(after.lineOf('line-4')!.addedItemIds, isEmpty);
    expect(after.droppedItemIds, estimate, reason: 'still to be deleted');
    expect(vorratIds(), containsAll(estimate), reason: 'the removal failed');

    // What a discard or a finish deletes: the foods this cooking added and
    // nobody touched. The estimated food is among them (the household's
    // meal repository of this harness does not reach the fake Vorrat, so the
    // list is read, not the deletion).
    expect(
      untouchedAddedItemIds(
        after,
        harness.cook.inventory.items,
        used: const {},
        runs: [after],
      ),
      estimate,
      reason: 'finish and discard still delete it',
    );
    expect(foodsBefore, isNot(containsAll(estimate)));
  });

  // The page still knows how the line was (first table of K80): a line on a
  // food the cook chose keeps it through "Nicht wiegen" (P28) and gets
  // exactly its takes, amount and holds back with "Doch wiegen".
  Future<void> openFixture(
    WidgetTester tester, {
    required _How how,
    required List<String> lines,
    required List<String> foods,
    required List<LineSettlement> settlements,
    required List<InventoryItem> stock,
    Map<int, CookRunLine Function(CookRunLine)> edits = const {},
    Set<String> estimated = const {},
    PickSeams seams = const PickSeams(estimateFails: true),
  }) async {
    harness.extraOverrides = pickSearchOverrides(seams);
    await openLines(
      tester,
      harness,
      lines: lines,
      foods: foods,
      settlements: settlements,
      stock: stock,
      mise: how == _How.mise,
      estimated: estimated,
      edits: edits,
    );
  }

  Map<String, int> held(CookRun run) => run.reservations;

  for (final how in _How.values) {
    for (final (name, lines, foods, settlements, stockItems, edits, keeps) in [
      (
        'my 100 g jar, 6 g held',
        ['2 TL Paprikapulver'],
        ['Paprikapulver'],
        [
          assigned({'jar': 6}),
        ],
        [stockItem('jar', 100).copyWith(name: 'Paprikapulver')],
        <int, CookRunLine Function(CookRunLine)>{},
        {'jar': 6},
      ),
      (
        'my 500 g pack, weighed 120 g',
        ['1 Stange/n Lauch'],
        ['Lauch'],
        [
          assigned({'pack': 120}),
        ],
        [stockItem('pack', 500).copyWith(name: 'Lauch')],
        <int, CookRunLine Function(CookRunLine)>{
          0: (line) => line.copyWith(weighed: () => 120),
        },
        {'pack': 120},
      ),
      (
        'my two 250 g packs, 250 g and 150 g held',
        ['400 g Rinderhackfleisch'],
        ['Rinderhackfleisch'],
        [
          assigned({'a': 250, 'b': 150}),
        ],
        [
          stockItem('a', 250).copyWith(name: 'Rinderhackfleisch'),
          stockItem('b', 250).copyWith(name: 'Rinderhackfleisch'),
        ],
        <int, CookRunLine Function(CookRunLine)>{},
        {'a': 250, 'b': 150},
      ),
      (
        'my jar with a second line on the same jar',
        ['2 TL Paprikapulver', '1 TL Paprikapulver'],
        ['Paprikapulver', 'Paprikapulver'],
        [
          assigned({'jar': 6}),
          assigned({'jar': 3}),
        ],
        [stockItem('jar', 100).copyWith(name: 'Paprikapulver')],
        <int, CookRunLine Function(CookRunLine)>{},
        {'jar': 9},
      ),
    ]) {
      testWidgets('K80: ${how.name}: a line on $name: "Nicht wiegen" keeps '
          'the food, "Doch wiegen" brings back its holds, nothing is '
          '"nicht gewogen"', (tester) async {
        await openFixture(
          tester,
          how: how,
          lines: lines,
          foods: foods,
          settlements: settlements,
          stock: stockItems,
          edits: edits,
        );
        final before = await run(tester);
        final textBefore = joined(tester, shown(0, how));
        expect(held(before), keeps, reason: 'what is held to begin with');

        await choose(tester, 0, how, 'Nicht wiegen');
        expect((await run(tester)).isNotWeighed('line-0'), isTrue);
        expect(find.byKey(pickWindowKey), findsNothing);

        await choose(tester, 0, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        final after = await run(tester);
        expect(held(after), keeps, reason: 'the reservation per item');
        expect(_facets(after, 'line-0'), _facets(before, 'line-0'));
        for (var i = 0; i < lines.length; i++) {
          expect(after.isNotWeighed('line-$i'), isFalse);
          expect(
            joined(tester, shown(i, how)),
            isNot(contains('nicht gewogen')),
          );
        }
        expect(joined(tester, shown(0, how)), textBefore);
      });
    }
  }

  // Second table of K80: the page no longer knows how the line was.
  group('K80: the page no longer knows, with a food I chose', () {
    Future<void> openJar(
      WidgetTester tester, {
      required _How how,
      List<String> lines = const ['2 TL Paprikapulver'],
      List<String> foods = const ['Paprikapulver'],
      List<LineSettlement>? settlements,
      List<InventoryItem>? stock,
      Map<int, CookRunLine Function(CookRunLine)> edits = const {},
    }) => openFixture(
      tester,
      how: how,
      lines: lines,
      foods: foods,
      // "nicht gewogen" on my jar, as a closed and reopened page finds it.
      settlements:
          settlements ??
          [
            assigned({'jar': 6}),
          ],
      stock: stock ?? [stockItem('jar', 100).copyWith(name: 'Paprikapulver')],
      estimated: {for (var i = 0; i < lines.length; i++) 'line-$i'},
      edits: edits,
    );

    for (final how in _How.values) {
      testWidgets('K80: ${how.name}: "nicht gewogen" on my jar, page closed '
          'and opened since: no question; my jar, "≈ …", "wiegen"; the '
          'earlier 5 g do not come back', (tester) async {
        await openJar(tester, how: how);
        expect(joined(tester, shown(0, how)), contains('nicht gewogen'));

        await choose(tester, 0, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        final after = await run(tester);
        expect(after.isNotWeighed('line-0'), isFalse);
        expect(takenItemIds(after.lineOf('line-0')!), ['jar']);
        expect(after.lineOf('line-0')!.weighed, isNull);
        final text = joined(tester, shown(0, how));
        expect(text, isNot(contains('nicht gewogen')));
        expect(text, matches(RegExp(r'≈\s*\d+\s*g\b')));
        expect(
          find.descendant(of: shown(0, how), matching: textExactly('wiegen')),
          findsOneWidget,
        );
      });

      testWidgets('K80: ${how.name}: with the portions doubled since the '
          'estimate is for the doubled amount: no question, "wiegen", twice '
          'the grams', (tester) async {
        await openJar(tester, how: how);
        int grams() => int.parse(
          RegExp(r'≈\s*(\d+)\s*g')
              .firstMatch(joined(tester, shown(0, how)))!
              .group(1)!,
        );
        await choose(tester, 0, how, 'Doch wiegen');
        await harness.idle(tester);
        final once = grams();
        await choose(tester, 0, how, 'Nicht wiegen');
        await tester.runAsync(
          () => harness.cook.runs.mutate(
            kochenRunId,
            (run) => run.copyWith(portions: run.portions * 2),
          ),
        );
        await harness.idle(tester);

        await choose(tester, 0, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        final after = await run(tester);
        expect(after.isNotWeighed('line-0'), isFalse);
        expect(takenItemIds(after.lineOf('line-0')!), ['jar']);
        expect(joined(tester, shown(0, how)), isNot(contains('nicht gewogen')));
        expect(grams(), once * 2);
      });

      testWidgets('K80: ${how.name}: "400 g Rinderhackfleisch", "nicht '
          'gewogen" on my 250 g pack, page closed since: no '
          'question; "wiegen"; no old rest comes back to the shopping list', (
        tester,
      ) async {
        await openJar(
          tester,
          how: how,
          lines: const ['400 g Rinderhackfleisch'],
          foods: const ['Rinderhackfleisch'],
          settlements: [
            assigned({'beef': 250}),
          ],
          stock: [stockItem('beef', 250).copyWith(name: 'Rinderhackfleisch')],
        );
        final shoppingWhile = (await run(tester)).shoppingCount;

        await choose(tester, 0, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        final after = await run(tester);
        expect(after.isNotWeighed('line-0'), isFalse);
        expect(takenItemIds(after.lineOf('line-0')!), ['beef']);
        expect(after.shoppingCount, shoppingWhile, reason: 'no old rest');
        expect(joined(tester, shown(0, how)), isNot(contains('nicht gewogen')));
      });

      testWidgets('K80: ${how.name}: "Nicht wiegen", the portions changed '
          'and changed back, "Doch wiegen": no question, the line is back '
          'on its food and reads "wiegen"; no old rest', (tester) async {
        await open(tester, mise: how == _How.mise);
        await tester.runAsync(
          () => harness.cook.runs.mutate(
            kochenRunId,
            (run) => kochmodusWithRest(run, 'line-2', '60 g Reis'),
          ),
        );
        await harness.idle(tester);
        final before = await run(tester);
        await choose(tester, 2, how, 'Nicht wiegen');
        final shoppingWhile = (await run(tester)).shoppingCount;
        for (final portions in [before.portions * 2, before.portions]) {
          await tester.runAsync(
            () => harness.cook.runs.mutate(
              kochenRunId,
              (run) => run.copyWith(portions: portions),
            ),
          );
          await harness.idle(tester);
        }

        await choose(tester, 2, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        final after = await run(tester);
        expect(after.isNotWeighed('line-2'), isFalse);
        expect(takenItemIds(after.lineOf('line-2')!), ['basmati']);
        expect(after.shoppingCount, shoppingWhile, reason: 'no old rest');
        expect(joined(tester, shown(2, how)), isNot(contains('nicht gewogen')));
      });

      testWidgets('K80: ${how.name}: a food scanned for this line counts as '
          'chosen: no question', (tester) async {
        await openJar(
          tester,
          how: how,
          edits: {
            0: (line) => line.copyWith(addedItemIds: const ['jar']),
          },
        );

        await choose(tester, 0, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        expect((await run(tester)).isNotWeighed('line-0'), isFalse);
      });

      testWidgets('K80: ${how.name}: "nicht gewogen" with only the '
          'estimated food: "Welches nimmst du?" opens, the app never picks; '
          'closing it leaves "nicht gewogen"; nothing old comes back', (
        tester,
      ) async {
        await openJar(
          tester,
          how: how,
          settlements: [
            assigned({'est': 5}),
          ],
          stock: [
            stockItem(
              'est',
              100,
            ).copyWith(name: 'Paprikapulver', neverStocked: true),
          ],
          edits: {
            0: (line) => line.copyWith(addedItemIds: const ['est']),
          },
        );
        final shoppingWhile = (await run(tester)).shoppingCount;

        await choose(tester, 0, how, 'Doch wiegen');

        expect(find.byKey(pickWindowKey), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await harness.idle(tester);
        final after = await run(tester);
        expect(after.isNotWeighed('line-0'), isTrue);
        expect(after.shoppingCount, shoppingWhile);
        expect(joined(tester, shown(0, how)), contains('nicht gewogen'));
      });
    }
  });

  testWidgets('K80: "Weglassen", the portions changed, "Doch dazugeben" '
      'behaves as before: the line is back with its food, nothing asked', (
    tester,
  ) async {
    await open(tester, mise: true);
    await choose(tester, 1, _How.mise, 'Weglassen');
    await tester.runAsync(
      () => harness.cook.runs.mutate(
        kochenRunId,
        (run) => run.copyWith(portions: run.portions * 2),
      ),
    );
    await harness.idle(tester);

    await choose(tester, 1, _How.mise, 'Doch dazugeben');
    await harness.idle(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    final settlement = (await run(tester)).lineOf('line-1')!.settlement;
    expect(settlement, isA<LineAssigned>());
    expect((settlement as LineAssigned).takes.single.itemId, 'onion');
    expect(joined(tester, prepTile(1)), isNot(contains('weggelassen')));
  });

  testWidgets('K80: "Nicht wiegen", "Weglassen", "Doch dazugeben" on my '
      'food: "nicht gewogen" again, with the food it had, nothing asked', (
    tester,
  ) async {
    await open(tester, mise: true);
    final held = (await run(tester)).reservations['onion'];
    await choose(tester, 1, _How.mise, 'Nicht wiegen');
    await choose(tester, 1, _How.mise, 'Weglassen');
    expect(joined(tester, prepTile(1)), contains('weggelassen'));

    await choose(tester, 1, _How.mise, 'Doch dazugeben');
    await harness.idle(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    expect(joined(tester, prepTile(1)), contains('nicht gewogen'));
    final line = (await run(tester)).lineOf('line-1')!;
    expect(takenItemIds(line), ['onion'], reason: 'the food it had');
    expect((await run(tester)).reservations['onion'], isNotNull);
    expect(held, isNotNull);
  });

  testWidgets('K80: the food I chose is never removed from the Vorrat by '
      '"Doch wiegen", and a discard or finish does not delete it', (
    tester,
  ) async {
    await open(tester, seams: const PickSeams());
    final foodsBefore = vorratIds();
    await choose(tester, 1, _How.step, 'Nicht wiegen');
    await harness.idle(tester);
    await choose(tester, 1, _How.step, 'Doch wiegen');
    await harness.idle(tester);

    final after = await run(tester);
    expect(vorratIds(), foodsBefore);
    expect(vorratIds(), contains('onion'));
    expect(after.droppedItemIds, isNot(contains('onion')));
    expect(
      untouchedAddedItemIds(
        after,
        harness.cook.inventory.items,
        used: const {},
        runs: [after],
      ),
      isNot(contains('onion')),
      reason: 'a discard or finish leaves my food',
    );
  });

  testWidgets('K80: "Doch wiegen" has the scale icon, like "Nicht wiegen", '
      'and a screen reader reads only the text', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, mise: true, notWeighed: {'line-0'});
    await openLineMenuOnMise(tester, harness, 'line-0');

    final icon = find.descendant(
      of: lineEntry('Doch wiegen'),
      matching: find.byIcon(Icons.scale_rounded),
    );
    expect(icon, findsOneWidget);
    expect(
      tester.getSemantics(lineEntry('Doch wiegen')).label,
      'Doch wiegen\nWieder wie vorher',
    );
    semantics.dispose();
  });

  testWidgets('K80: the estimate had landed and the cooking is discarded: '
      'the estimated food is not in the Vorrat either', (tester) async {
    await open(tester, seams: const PickSeams());
    final foodsBefore = vorratIds();
    await choose(tester, 4, _How.step, 'Nicht wiegen');
    await harness.idle(tester);
    expect((await run(tester)).lineOf('line-4')!.addedItemIds, isNotEmpty);
    await choose(tester, 4, _How.step, 'Doch wiegen');
    await harness.idle(tester);

    await tapDiscard(tester, harness);
    await tapDeed(tester);
    await harness.idle(tester);
    await tester.pumpAndSettle();

    expect(vorratIds(), foodsBefore, reason: 'nothing of the estimate');
  });

  group('K80: where the page cannot know the line as it was', () {
    testWidgets('K80: the cooking page was closed and opened since: "Doch '
        'wiegen" opens "Welches nimmst du?" and picks nothing itself', (
      tester,
    ) async {
      await open(tester, notWeighed: {'line-0'});
      expect((await run(tester)).isNotWeighed('line-0'), isTrue);

      await choose(tester, 0, _How.step, 'Doch wiegen');

      expect(find.byKey(pickWindowKey), findsOneWidget);
      final run0 = await run(tester);
      expect(run0.isNotWeighed('line-0'), isTrue, reason: 'nothing picked');
    });

    testWidgets('K80: closing "Welches nimmst du?" without a pick leaves the '
        'line "nicht gewogen"', (tester) async {
      await open(tester, notWeighed: {'line-0'});
      final before = await run(tester);
      await choose(tester, 0, _How.step, 'Doch wiegen');
      expect(find.byKey(pickWindowKey), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);

      expect(find.byKey(pickWindowKey), findsNothing);
      expect(_facets(await run(tester), 'line-0'), _facets(before, 'line-0'));
      expect(joined(tester, tile(0)), contains('nicht gewogen'));
    });

    testWidgets('K80: the same on "Bereitlegen"', (tester) async {
      await open(tester, mise: true, notWeighed: {'line-0'});

      await choose(tester, 0, _How.mise, 'Doch wiegen');

      expect(find.byKey(pickWindowKey), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);
      expect((await run(tester)).isNotWeighed('line-0'), isTrue);
      expect(joined(tester, prepTile(0)), contains('nicht gewogen'));
    });

    for (final how in _How.values) {
      testWidgets('K80: ${how.name}: the line changed since on another '
          'phone to another food I chose: "Doch wiegen" goes by that food '
          'without asking, and the first food is not taken again', (
        tester,
      ) async {
        await open(tester, mise: how == _How.mise);
        await choose(tester, 1, how, 'Nicht wiegen');
        // Elsewhere the line got another food and a swap (a visible
        // difference) and went on "Nicht wiegen".
        await tester.runAsync(
          () => harness.cook.runs.mutate(
            kochenRunId,
            (run) => run
                .settle('line-1', assigned({'onion2': 500}))
                .withSwap('line-1', 'Rote Zwiebeln')
                .withEstimateNotWeighed('line-1'),
          ),
        );
        await harness.idle(tester);

        await choose(tester, 1, how, 'Doch wiegen');
        await harness.idle(tester);

        expect(find.byKey(pickWindowKey), findsNothing);
        final run1 = await run(tester);
        expect(run1.isNotWeighed('line-1'), isFalse);
        expect(takenItemIds(run1.lineOf('line-1')!), ['onion2']);
        expect(joined(tester, shown(1, how)), isNot(contains('nicht gewogen')));
      });
    }

    testWidgets("K80: a pick in that window is the cook's own: the window "
        'offers the Vorrat foods', (tester) async {
      await open(tester, notWeighed: {'line-0'});

      await choose(tester, 0, _How.step, 'Doch wiegen');

      expect(pickOwn('paprika'), findsWidgets);
    });
  });

  group('K80: "Nicht wiegen", "Weglassen", "Doch dazugeben"', () {
    testWidgets('K80: a line that was "nicht gewogen", then "Weglassen", then '
        '"Doch dazugeben" is "nicht gewogen" again, and offers "Doch '
        'wiegen"; a left-out line shows none', (tester) async {
      await open(tester, mise: true);
      final before = await run(tester);
      await choose(tester, 1, _How.mise, 'Nicht wiegen');

      await choose(tester, 1, _How.mise, 'Weglassen');
      expect(joined(tester, prepTile(1)), contains('weggelassen'));
      await openLineMenuOnMise(tester, harness, 'line-1');
      expect(offers('Doch wiegen'), isFalse, reason: 'left out');
      expect(offers('Nicht wiegen'), isTrue);
      expect(offers('Doch dazugeben'), isTrue);
      await tapLineEntry(tester, harness, 'Doch dazugeben');

      expect(joined(tester, prepTile(1)), contains('nicht gewogen'));
      await openLineMenuOnMise(tester, harness, 'line-1');
      expect(offers('Doch wiegen'), isTrue);
      expect(offers('Nicht wiegen'), isFalse);
      await tapLineEntry(tester, harness, 'Doch wiegen');
      await harness.idle(tester);
      expect(find.byKey(pickWindowKey), findsNothing);
      expect(_facets(await run(tester), 'line-1'), _facets(before, 'line-1'));
    });

    testWidgets('K80: a line that is not on "Nicht wiegen" offers no "Doch '
        'wiegen"', (tester) async {
      await open(tester, mise: true);

      await openLineMenuOnMise(tester, harness, 'line-1');

      expect(offers('Doch wiegen'), isFalse);
      expect(offers('Nicht wiegen'), isTrue);
    });
  });

  group('K81: from "Optionen"', () {
    testWidgets('K81: a line on "Nicht wiegen" offers "Austauschen", "Doch '
        'wiegen" and "Weglassen" with their small lines, no "Menge '
        'ändern"', (tester) async {
      await open(tester, notWeighed: {'line-0'});
      await tester.tap(tile(0));
      await harness.idle(tester);

      await openWeighOptions(tester, harness);

      expect(offers('Menge ändern'), isFalse);
      expect(offers('Nicht wiegen'), isFalse);
      for (final (text, small) in [
        ('Austauschen', 'Etwas anderes nehmen'),
        ('Doch wiegen', 'Wieder wie vorher'),
        ('Weglassen', 'Kommt nicht rein'),
      ]) {
        expect(offers(text), isTrue, reason: text);
        expect(inLineMenu(find.text(small)), findsOneWidget, reason: small);
      }
    });

    testWidgets('K81: "Doch wiegen" closes the sheet "Wiegen" with it, and a '
        'number typed before is not taken over', (tester) async {
      await open(tester);
      await choose(tester, 1, _How.step, 'Nicht wiegen');
      final before = (await run(tester)).lineOf('line-1')!.weighed;
      await tester.tap(tile(1));
      await harness.idle(tester);
      await tester.tap(
        find.descendant(of: find.byType(BottomSheet), matching: find.text('5')),
      );
      await tester.pump();

      await tapLineEntry(tester, harness, 'Doch wiegen');

      expect(find.byType(BottomSheet), findsNothing);
      expect((await run(tester)).lineOf('line-1')!.weighed, before);
    });
  });
}
