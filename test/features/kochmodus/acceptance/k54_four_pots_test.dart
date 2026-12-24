import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/kitchen_utensil_tile.dart';
import 'package:yamt/features/kochmodus/application/cook_run_discard_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_counted_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pots_step.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K54: "Worin kochst du?" shows four pots, then "Alle zeigen". With more
// than four utensils the short view shows the last used first (each utensil
// remembers when a cooking in it landed in the Vorrat), and a chosen pot
// always shows.
const _names = [
  ('pan', 'Große Pfanne'),
  ('topf', 'Großer Topf'),
  ('box', 'Großer Plastikbehälter'),
  ('bowl', 'Weiße Schüssel'),
  ('small', 'Kleiner Topf'),
  ('wok', 'Wok'),
];

const _showAll = 'Alle zeigen';

List<KitchenUtensil> _utensils(int count) => [
  for (final (id, name) in _names.take(count)) utensil(id, name, weight: 900),
];

CookPot _pot(String id) => CookPot(
  id: id,
  name: _names.firstWhere((entry) => entry.$1 == id).$2,
  emptyWeight: 900,
  imageStoragePath: null,
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // Opens the cooking on "Worin kochst du?" with [count] utensils, of which
  // [chosen] are chosen in this cooking.
  Future<void> openUtensils(
    WidgetTester tester,
    KochmodusCookingHarness page, {
    int count = 6,
    List<String> chosen = const [],
    List<KitchenUtensil>? utensils,
  }) async {
    page.utensils.utensils = utensils ?? _utensils(count);
    final recipe = kochenRecipe();
    addRecipe(page, recipe);
    await page.stock(tester, noodleStock());
    var run = kochenRun(recipe, step: CookRunStep.pots, pots: KochenPots.none);
    if (chosen.isNotEmpty) {
      run = run.copyWith(
        pots: CookPotsChosen(
          pots: [for (final id in chosen) _pot(id)],
          inCans: false,
        ),
      );
    }
    await page.store(tester, run);
    await page.pumpRun(tester, run.id, locale: const Locale('de'));
    await tapPlace(tester, page, 'Utensilien');
    expect(onUtensils, findsOneWidget);
  }

  // The names on the tiles, top to bottom.
  List<String?> tiles(WidgetTester tester) => [
    for (final tile in tester.widgetList<KitchenUtensilTile>(
      find.byType(KitchenUtensilTile),
    ))
      tile.utensil.name,
  ];

  group('K54: the short view', () {
    testWidgets('K54: 4 utensils: all 4 tiles, no "Alle zeigen"', (
      tester,
    ) async {
      await openUtensils(tester, harness, count: 4);

      expect(tiles(tester), hasLength(4));
      expect(find.text(_showAll), findsNothing);
    });

    testWidgets('K54: 3 utensils: all 3 tiles, no "Alle zeigen"', (
      tester,
    ) async {
      await openUtensils(tester, harness, count: 3);

      expect(tiles(tester), hasLength(3));
      expect(find.text(_showAll), findsNothing);
    });

    testWidgets('K54: 6 utensils, none chosen: 4 tiles, then "Alle zeigen"', (
      tester,
    ) async {
      await openUtensils(tester, harness);

      expect(tiles(tester), [
        'Große Pfanne',
        'Großer Topf',
        'Großer Plastikbehälter',
        'Weiße Schüssel',
      ]);
      expect(find.text(_showAll), findsOneWidget);
    });

    testWidgets('K54: 6 utensils, a chosen one that is not among the first '
        'four takes the place of the last unchosen one of the four', (
      tester,
    ) async {
      await openUtensils(tester, harness, chosen: const ['wok']);

      expect(tiles(tester), [
        'Große Pfanne',
        'Großer Topf',
        'Großer Plastikbehälter',
        'Wok',
      ]);
      expect(find.text(_showAll), findsOneWidget);
    });

    testWidgets('K54: 6 utensils, 5 of them chosen: all 5 chosen tiles, then '
        '"Alle zeigen"', (tester) async {
      await openUtensils(
        tester,
        harness,
        chosen: const ['pan', 'topf', 'box', 'small', 'wok'],
      );

      expect(
        tiles(tester),
        unorderedEquals([
          'Große Pfanne',
          'Großer Topf',
          'Großer Plastikbehälter',
          'Kleiner Topf',
          'Wok',
        ]),
      );
      expect(find.text(_showAll), findsOneWidget);
    });

    testWidgets('K54: a chosen pot shows as chosen in the short view', (
      tester,
    ) async {
      await openUtensils(tester, harness, chosen: const ['wok']);

      final wok = tester
          .widgetList<KitchenUtensilTile>(find.byType(KitchenUtensilTile))
          .singleWhere((tile) => tile.utensil.id == 'wok');
      expect(wok.selected, isTrue);
    });
  });

  group('K54: "Alle zeigen"', () {
    testWidgets('K54: a tap shows all six tiles, "Alle zeigen" is gone, and '
        '"Ohne Topf" and "Hinzufügen" stand under the last tile', (
      tester,
    ) async {
      await openUtensils(tester, harness);

      await tapText(tester, harness, _showAll);

      expect(tiles(tester), hasLength(6));
      expect(find.text(_showAll), findsNothing);
      final lastTile = tester.getBottomLeft(
        find.byType(KitchenUtensilTile).last,
      );
      expect(
        tester.getTopLeft(find.byKey(KochmodusPotsStep.addKey)).dy,
        greaterThanOrEqualTo(lastTile.dy),
      );
      expect(
        tester.getTopLeft(find.byKey(KochmodusCountedRow.tileKey)).dy,
        greaterThanOrEqualTo(lastTile.dy),
      );
      expect(find.byKey(KochmodusPotsStep.nextKey), findsOneWidget);
    });

    testWidgets('K54: un-choosing a pot in the long view does not hide its '
        'tile', (tester) async {
      await openUtensils(tester, harness, chosen: const ['wok']);
      await tapText(tester, harness, _showAll);

      await tapText(tester, harness, 'Wok');

      expect(tiles(tester), hasLength(6));
      expect(find.text(_showAll), findsNothing);
    });

    testWidgets('K54: leaving "Worin kochst du?" and coming back shows the '
        'short view again', (tester) async {
      await openUtensils(tester, harness);
      await tapText(tester, harness, _showAll);
      expect(tiles(tester), hasLength(6));

      await tapPlace(tester, harness, 'Bereitlegen');
      await tapPlace(tester, harness, 'Utensilien');

      expect(tiles(tester), hasLength(4));
      expect(find.text(_showAll), findsOneWidget);
    });
  });

  group('K54: the last used first', () {
    final monday = DateTime.utc(2026, 12, 21, 12);
    final tuesday = DateTime.utc(2026, 12, 22, 12);

    // A cooking in [pots] that lands in the Vorrat at [when] ("In den Vorrat
    // legen"), or is discarded when [discard].
    Future<void> cookIn(
      WidgetTester tester,
      KochmodusCookingHarness cooked,
      List<String> pots,
      DateTime when, {
      bool discard = false,
    }) async {
      cooked.now = when;
      await cooked.stock(tester, [stockItem('rice', 9000)]);
      final run = buildCookRun(
        id: 'recipe-t1',
        step: CookRunStep.portion,
        startedAt: when,
        pots: CookPotsChosen(
          pots: [for (final id in pots) _pot(id)],
          inCans: false,
        ),
        meals: [
          for (final id in pots)
            CookMealDraft(
              potId: id,
              name: 'Essen in $id',
              count: 2,
              inPieces: false,
              grossWeight: 1800,
            ),
        ],
        lines: [
          for (final (index, id) in pots.indexed)
            textLine(
              'line-$index',
              '100 g Reis',
              settlement: assigned({'rice': 100}),
              potId: pots.length > 1 ? id : null,
            ),
        ],
      );
      await cooked.store(tester, run);
      final container = ProviderContainer(overrides: cooked.overrides);
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        if (discard) {
          await container.read(cookRunDiscardServiceProvider).discard(run.id);
        } else {
          await container.read(cookRunFinishServiceProvider).finish(run.id);
        }
        await cooked.cook.settle();
      });
    }

    // Opens a new cooking on the utensils as the earlier cookings left them.
    Future<void> openAfter(
      WidgetTester tester,
      KochmodusCookingHarness before, {
      int count = 6,
    }) async {
      final left = before.utensils.utensils;
      final again = await KochmodusCookingHarness.open();
      await tester.pumpWidget(const SizedBox.shrink());
      await openUtensils(
        tester,
        again,
        utensils: [
          for (final utensil in left)
            if (_names.take(count).any((entry) => entry.$1 == utensil.id))
              utensil,
        ],
      );
    }

    const firstFour = [
      'Große Pfanne',
      'Großer Topf',
      'Großer Plastikbehälter',
      'Weiße Schüssel',
    ];

    testWidgets('K54: nothing cooked before: today\'s order', (tester) async {
      await openUtensils(tester, harness);

      expect(tiles(tester), firstFour);
    });

    testWidgets('K54: Monday in "Wok", landed: "Wok" first', (tester) async {
      harness.utensils.utensils = _utensils(6);
      await cookIn(tester, harness, ['wok'], monday);

      await openAfter(tester, harness);

      expect(tiles(tester), [
        'Wok',
        'Große Pfanne',
        'Großer Topf',
        'Großer Plastikbehälter',
      ]);
    });

    testWidgets('K54: Monday in "Wok", Tuesday in "Kleiner Topf", both '
        'landed: the newer first', (tester) async {
      harness.utensils.utensils = _utensils(6);
      await cookIn(tester, harness, ['wok'], monday);
      await cookIn(tester, harness, ['small'], tuesday);

      await openAfter(tester, harness);

      expect(tiles(tester), [
        'Kleiner Topf',
        'Wok',
        'Große Pfanne',
        'Großer Topf',
      ]);
    });

    testWidgets('K54: Monday in "Wok" and "Weiße Schüssel", landed: both '
        'first', (tester) async {
      harness.utensils.utensils = _utensils(6);
      await cookIn(tester, harness, ['wok', 'bowl'], monday);

      await openAfter(tester, harness);

      final shown = tiles(tester);
      expect(shown.take(2), unorderedEquals(['Wok', 'Weiße Schüssel']));
      expect(shown.skip(2), ['Große Pfanne', 'Großer Topf']);
    });

    testWidgets('K54: Monday in "Wok", the cooking discarded: "Wok" does not '
        'count as used', (tester) async {
      harness.utensils.utensils = _utensils(6);
      await cookIn(tester, harness, ['wok'], monday, discard: true);

      await openAfter(tester, harness);

      expect(tiles(tester), firstFour);
    });

    testWidgets('K54: under "Alle zeigen" the last used stand first, then '
        'the never used in today\'s order', (tester) async {
      harness.utensils.utensils = _utensils(6);
      await cookIn(tester, harness, ['wok'], monday);
      await cookIn(tester, harness, ['small'], tuesday);
      await openAfter(tester, harness);

      await tapText(tester, harness, _showAll);

      expect(tiles(tester), [
        'Kleiner Topf',
        'Wok',
        'Große Pfanne',
        'Großer Topf',
        'Großer Plastikbehälter',
        'Weiße Schüssel',
      ]);
    });

    testWidgets('K54: choosing a pot without landing the cooking does not '
        'change the order', (tester) async {
      await openUtensils(tester, harness);
      await tapText(tester, harness, _showAll);
      await tapText(tester, harness, 'Wok');
      await tapPlace(tester, harness, 'Bereitlegen');

      await openAfter(tester, harness);

      expect(tiles(tester), firstFour);
    });

    testWidgets('K54: Monday in "Wok", landed; now only four utensils '
        'remain, "Wok" among them: all four in today\'s order', (tester) async {
      harness.utensils.utensils = _utensils(6);
      await cookIn(tester, harness, ['wok'], monday);
      final left = [
        for (final utensil in harness.utensils.utensils)
          if (const ['pan', 'topf', 'bowl', 'wok'].contains(utensil.id))
            utensil,
      ];
      final again = await KochmodusCookingHarness.open();
      await tester.pumpWidget(const SizedBox.shrink());

      await openUtensils(tester, again, utensils: left);

      expect(tiles(tester), [
        'Große Pfanne',
        'Großer Topf',
        'Weiße Schüssel',
        'Wok',
      ]);
      expect(find.text(_showAll), findsNothing);
    });
  });
}
