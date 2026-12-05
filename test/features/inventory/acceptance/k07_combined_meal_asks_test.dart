import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'acceptance_harness.dart';

// Source: K7 and the new row of K2 in lib/features/inventory/CRITERIA.md
// (phone test finding F13 of 2026-12-05, user decision 2026-12-05 "Ja, auch
// dort"). "Sauerkraut" is in the Vorrat (a pack of 500 g) and is eaten
// together with the catalog food "Apfelmus" from the search, the way "Mit
// anderem Lebensmittel kombinieren" and "Mahlzeit ins Tagebuch" do it
// (InventoryCombinedEatFlow.eat, which the item hub calls for that button).
//
// The amount of "Sauerkraut" eaten is [eat] grams of its 500 g.

ShoppingListItem _onTheList(String name) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
);

/// The Vorrat with one pack of Sauerkraut with [grams] left.
Future<DirectDiaryEatApp> _pump(
  WidgetTester tester, {
  int grams = 500,
  List<ShoppingListItem> onTheList = const [],
}) async {
  final app = await pumpDirectDiaryEat(
    tester,
    items: [pack('sauerkraut', grams, name: 'Sauerkraut')],
  );
  if (onTheList.isNotEmpty) await app.shopping.saveAll(onTheList);
  return app;
}

Future<void> _eatWithApfelmus(
  WidgetTester tester,
  DirectDiaryEatApp app,
  int sauerkraut, {
  String other = 'Apfelmus',
}) => eatCombinedWithFoundFood(
  tester,
  app,
  'sauerkraut',
  sauerkraut,
  foundFood(other),
  100,
);

Future<List<String>> _openNames(DirectDiaryEatApp app) async => [
  for (final item in await openShoppingEntries(app)) item.name,
];

void main() {
  group('K7: the question after a combined meal', () {
    final rows = <(String, int, bool)>[
      ('nothing left', 500, true),
      ('at most a quarter of one pack left (125 g)', 375, true),
      ('more than a quarter of one pack left (300 g)', 200, false),
    ];
    for (final (label, eat, asks) in rows) {
      testWidgets('K7: $label: ${asks ? 'asks' : 'does not ask'}', (
        tester,
      ) async {
        final app = await _pump(tester);

        await _eatWithApfelmus(tester, app, eat);

        expect(app.diary.entries, hasLength(1), reason: 'the entry is saved');
        if (asks) {
          expect(lowStockQuestion, findsOneWidget);
          expect(onTheListButton, findsOneWidget);
          expect(notNowButton, findsOneWidget);
        } else {
          expect(lowStockQuestion, findsNothing);
        }
        expect(await _openNames(app), isEmpty, reason: 'nothing added yet');
      });
    }
  });

  // Source: the new row of K2 ("which would leave the Vorrat running low")
  // and K3 (the question comes once; a food that was low before the meal
  // asks nothing new). So the eat takes Sauerkraut from 325 g, above the mark
  // of K4, down to 125 g.
  testWidgets('K2: from its Vorrat item, combined with another food, '
      '"Mahlzeit ins Tagebuch": the question comes', (tester) async {
    final app = await _pump(tester, grams: 325);

    await _eatWithApfelmus(tester, app, 200);

    expect(lowStockQuestion, findsOneWidget);
  });

  testWidgets('K7: "Auf die Liste" puts Sauerkraut with quantity 1 on the '
      'list and no Apfelmus', (tester) async {
    final app = await _pump(tester);
    await _eatWithApfelmus(tester, app, 500);
    expect(lowStockQuestion, findsOneWidget);

    await tester.tap(onTheListButton);
    await settleDirectEat(tester);

    final open = await openShoppingEntries(app);
    expect(open.map((item) => item.name), ['Sauerkraut']);
    expect(open.single.quantity, 1);
    expect(lowStockQuestion, findsNothing);
  });

  testWidgets('K7 must not: no question and no entry for Apfelmus, which '
      'never lay in the Vorrat', (tester) async {
    // Sauerkraut stays above the mark, so any question or entry would be
    // about Apfelmus (eaten completely: 100 of its 100 g would leave 0).
    final app = await _pump(tester);

    await eatCombinedWithFoundFood(
      tester,
      app,
      'sauerkraut',
      200,
      foundFood('Apfelmus').copyWith(initialAmount: 100, currentAmount: 100),
      100,
    );

    expect(app.diary.entries, hasLength(1));
    expect(lowStockQuestion, findsNothing);
    expect(await _openNames(app), isEmpty);
  });

  testWidgets('K3 holds the same way: the question comes once until the '
      'food is restocked', (tester) async {
    final app = await _pump(tester);
    await _eatWithApfelmus(tester, app, 400);
    expect(lowStockQuestion, findsOneWidget);
    await tester.tap(notNowButton);
    await settleDirectEat(tester);
    expect(lowStockQuestion, findsNothing);

    await _eatWithApfelmus(tester, app, 50, other: 'Kompott');

    expect(app.diary.entries, hasLength(2));
    expect(lowStockQuestion, findsNothing, reason: 'asked once already');
  });

  testWidgets('K5 holds the same way: Sauerkraut is on the list already, '
      'no question', (tester) async {
    final app = await _pump(tester, onTheList: [_onTheList('Sauerkraut')]);

    await _eatWithApfelmus(tester, app, 500);

    expect(app.diary.entries, hasLength(1));
    expect(lowStockQuestion, findsNothing);
    expect(await _openNames(app), ['Sauerkraut'], reason: 'still one entry');
  });

  // Source: K7 with K4 (packs of one food count together) and K5 ("Auf die
  // Liste" puts the food on the list once, quantity 1); reviewer finding of
  // 2026-12-05. Two packs of "Milch" (A 300 g, B 275 g, 575 g together, not
  // low); the meal eats all of A and 150 g of B and leaves 125 g (a quarter
  // of one pack).
  testWidgets('K7: two packs of one food in one meal: one question, one '
      'entry with quantity 1', (tester) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [
        pack('milk-a', 300, name: 'Milch'),
        pack('milk-b', 275, name: 'Milch'),
      ],
    );

    await eatCombinedWithStockItem(tester, app, 'milk-a', 300, 'milk-b', 150);

    expect(app.diary.entries, hasLength(1));
    expect(lowStockQuestion, findsOneWidget, reason: 'one question');
    await tester.tap(onTheListButton);
    await settleDirectEat(tester);
    expect(lowStockQuestion, findsNothing, reason: 'not asked twice');
    final open = await openShoppingEntries(app);
    expect(open.map((item) => item.name), ['Milch']);
    expect(open.single.quantity, 1);
  });

  // Source: K7 with K4 and the PR review of 2026-12-05. Two packs of 1000 g
  // "Milch" with 150 g left in each (300 g together = 0.3 packs, above the
  // mark of K4); the meal takes 100 g from each (0.1 packs left).
  testWidgets('K7: two packs, each eaten from: before the meal the food is '
      'not low, after it is: one question, one entry with quantity 1', (
    tester,
  ) async {
    InventoryItem milk(String id) => pack(
      id,
      150,
      name: 'Milch',
    ).copyWith(initialAmount: 1000, weight: '1000 g');
    final app = await pumpDirectDiaryEat(
      tester,
      items: [milk('milk-a'), milk('milk-b')],
    );

    await eatCombinedWithStockItem(tester, app, 'milk-a', 100, 'milk-b', 100);

    expect(app.diary.entries, hasLength(1));
    expect(lowStockQuestion, findsOneWidget, reason: 'one question');
    await tester.tap(onTheListButton);
    await settleDirectEat(tester);
    final open = await openShoppingEntries(app);
    expect(open.map((item) => item.name), ['Milch']);
    expect(open.single.quantity, 1);
  });
}
