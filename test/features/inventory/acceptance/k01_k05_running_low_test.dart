import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import 'acceptance_harness.dart';

ShoppingListItem _onTheList(String name, {bool isDone = false}) =>
    ShoppingListItem(
      id: name,
      name: name,
      normalizedName: name.toLowerCase(),
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      isDone: isDone,
    );

void main() {
  testWidgets('K1: the question comes after Ins Tagebuch, Nicht jetzt skips', (
    tester,
  ) async {
    final app = await pumpVorrat(
      tester,
      items: [pack('skyr', 325, name: 'Skyr')],
      openItemId: 'skyr',
    );

    await eatGrams(tester, 200);

    expect(app.diary.entries, hasLength(1), reason: 'the entry is saved');
    expect(lowStockQuestion, findsOneWidget);
    expect(onTheListButton, findsOneWidget);
    expect(notNowButton, findsOneWidget);

    await tester.tap(notNowButton);
    await settle(tester);

    expect(lowStockQuestion, findsNothing);
    expect(await app.openShoppingEntries(), isEmpty);
  });

  group('K4: bald leer means at most a quarter of one pack is left', () {
    // Each row: the packs before the eat, 200 g are eaten from the first.
    final rows = <(String, List<int>, bool)>[
      ('one pack, 125 g left', [325], true),
      ('one pack, 100 g left', [300], true),
      ('one pack, 300 g left', [500], false),
      ('nothing left, the eat used the Vorrat up', [200], true),
      ('one full pack left of four (three used up)', [200, 500], false),
      ('two opened packs, 60 g left in each', [260, 60], true),
      ('100 g left and two new full packs', [300, 500, 500], false),
    ];
    for (final (label, packs, asks) in rows) {
      testWidgets('K4: $label: ${asks ? 'asks' : 'does not ask'}', (
        tester,
      ) async {
        final app = await pumpVorrat(
          tester,
          items: [for (var i = 0; i < packs.length; i++) pack('p$i', packs[i])],
          openItemId: 'p0',
        );

        await eatGrams(tester, 200);

        expect(app.diary.entries, hasLength(1));
        expect(lowStockQuestion, asks ? findsOneWidget : findsNothing);
      });
    }
  });

  testWidgets('K5: Auf die Liste puts the food on the list once', (
    tester,
  ) async {
    final app = await pumpVorrat(
      tester,
      items: [pack('quark', 325)],
      openItemId: 'quark',
    );
    await eatGrams(tester, 200);
    expect(lowStockQuestion, findsOneWidget);

    await tester.tap(onTheListButton);
    await settle(tester);

    expect(lowStockQuestion, findsNothing);
    final open = await app.openShoppingEntries();
    expect(open.map((item) => item.name), ['Magerquark']);
    expect(open.single.quantity, 1);
  });

  testWidgets('K5: food already on the list is not asked about', (
    tester,
  ) async {
    final app = await pumpVorrat(
      tester,
      items: [pack('quark', 325)],
      openItemId: 'quark',
      shoppingItems: [_onTheList('Magerquark')],
    );

    await eatGrams(tester, 200);

    expect(app.diary.entries, hasLength(1));
    expect(lowStockQuestion, findsNothing);
  });

  testWidgets('K5: food ticked off, standing only under "Zuletzt verwendet", '
      'is asked about', (tester) async {
    await pumpVorrat(
      tester,
      items: [pack('quark', 325)],
      openItemId: 'quark',
      shoppingItems: [_onTheList('Magerquark', isDone: true)],
    );

    await eatGrams(tester, 200);

    expect(lowStockQuestion, findsOneWidget);
  });

  testWidgets('K3: the question comes once, not at the next eat', (
    tester,
  ) async {
    final app = await pumpVorrat(
      tester,
      items: [pack('quark', 400)],
      openItemId: 'quark',
    );
    await eatGrams(tester, 275);
    expect(lowStockQuestion, findsOneWidget);
    await tester.tap(notNowButton);
    await settle(tester);

    await eatGrams(tester, 50);

    expect(app.diary.entries, hasLength(2));
    expect(lowStockQuestion, findsNothing);
  });
}
