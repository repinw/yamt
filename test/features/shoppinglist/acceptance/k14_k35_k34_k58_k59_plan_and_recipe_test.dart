import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_plan_needs_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_plan_needs_dialog.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

/// Offers [need] the way the planner does and adds it on the dialog's yes.
Future<void> _addFromPlan(WidgetTester tester, ShoppingPlanNeed need) async {
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(
    ShoppingPlanNeedsFlow.offer(context, [need], isCancelled: () => false),
  );
  await settle(tester);
  await tester.tap(find.byKey(ShoppingPlanNeedsDialog.addKey));
  await settle(tester);
}

ShoppingPlanNeed _need(String name, DateTime day, MealType meal) =>
    ShoppingPlanNeed(
      name: name,
      day: day,
      mealType: meal,
      amount: null,
      inMilliliters: false,
      isPartial: false,
    );

Future<List<String>> _namesOnList(ShoppingAcceptance app) async => [
  for (final item in await app.stored())
    if (!item.isArchived) item.name,
];

void main() {
  setUpAll(loadAppFonts);

  // K14 (the plan note "Im Laden") is tested with the rows of "Im Laden" in
  // k107_k111_in_the_shop_test.dart.
  testWidgets('K35: an entry from a Monday lunch carries the plan note '
      '"Im Laden"', (tester) async {
    await pumpListPage(tester, stored: [storedEntry('Eier')]);

    await _addFromPlan(
      tester,
      _need('Linsen', DateTime(2026, 11, 16), MealType.lunch),
    );
    await showShop(tester);

    expect(shopRow('Linsen'), findsOneWidget);
    expect(
      paragraphTexts(tester, shopRow('Linsen')),
      contains('Für Mo · Mittagessen'),
    );
  });

  testWidgets('K58: Zwiebeln 2x, ticked, under "Zuletzt verwendet" with note '
      '"500 g": the recipe line brings it back as the newest, 1x, note '
      '"1 mittlere"', (tester) async {
    final app = await pumpListPage(
      tester,
      stored: [
        storedEntry('Eier', addedAt: past(1)),
        storedEntry(
          'Zwiebeln',
          quantity: 2,
          note: '500 g',
          isDone: true,
          doneAt: past(2),
        ),
        storedEntry('Brot', isDone: true, doneAt: past(3)),
      ],
    );
    expect(trayNames(tester), contains('Zwiebeln'));

    await app.container.read(shoppingListNamesServiceProvider).addMissing([
      '1 mittlere Zwiebel',
    ]);
    await app.leaveAndReopen(tester);

    final onions = (await app.stored()).where(
      (item) => item.name.startsWith('Zwiebel'),
    );
    expect(onions, hasLength(1), reason: 'no second entry, no "Zwiebel"');
    expect(onions.single.name, 'Zwiebeln');
    expect(onions.single.isDone, isFalse);
    expect(onions.single.quantity, 1, reason: 'not the old 2x');
    expect(onions.single.note, '1 mittlere', reason: 'not the old "500 g"');
    expect(homeNames(tester), ['Eier', 'Zwiebeln'], reason: 'the newest');
    expect(trayNames(tester), [
      'Brot',
    ], reason: 'gone from "Zuletzt verwendet"');
  });

  const recipeLines = <(String, String, String?, int)>[
    ('1 mittlere Zwiebel', 'Zwiebeln', '1 mittlere', 1),
    ('200 g Karotten', 'Karotten', '200 g', 1),
    // The pinch row of K34 (phone test finding F16, user decision
    // 2026-12-05): the recipe shows "1 Prise Salz · 1 g" and hands the list
    // the text "1 g 1 Prise Salz" (amount "1 g", name "1 Prise Salz"). The
    // note keeps both amounts (user decision 2026-12-05 on the open question
    // of PR #1022).
    ('1 g 1 Prise Salz', 'Salz', '1 g, 1 Prise', 1),
    ('200 g 1 Packung Spaghetti', 'Spaghetti', '200 g, 1 Packung', 1),
    ('1 1/2 EL 1 Dose Mais', 'Mais', '1 1/2 EL, 1 Dose', 1),
    // Reviewer finding of 2026-12-05 on the second-amount rule: a mixed
    // number is one amount, the note is the whole amount of the line (K34).
    // Before 8948dd2bc "1 1/2 TL Zucker" gave the name "1/2 TL Zucker" and
    // "2 ½ Tassen Mehl" the name "½ Tassen Mehl" (quantity 2).
    ('1 1/2 TL Zucker', 'Zucker', '1 1/2 TL', 1),
    ('2 ½ Tassen Mehl', 'Mehl', '2 ½ Tassen', 1),
    // Changed 2026-12-23: an amount written without a space.
    ('200g Mehl', 'Mehl', '200 g', 1),
  ];
  for (final (line, name, note, quantity) in recipeLines) {
    testWidgets(
      'K34: "$line" lands as $name, note "$note", quantity $quantity',
      (tester) async {
        final app = await pumpShoppingPage(tester);

        await app.container.read(shoppingListNamesServiceProvider).addMissing([
          line,
        ]);

        final stored = await app.storedNamed(name);
        expect(stored, isNotNull, reason: 'the entry is called $name');
        expect(stored!.note, note);
        expect(stored.quantity, quantity);
      },
    );
  }

  testWidgets('K34 must not: the amount "1 Prise" stays in the name', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);

    await app.container.read(shoppingListNamesServiceProvider).addMissing([
      '1 g 1 Prise Salz',
    ]);

    final names = await _namesOnList(app);
    expect(names, ['Salz'], reason: 'one clean entry, no "1 Prise Salz"');
  });

  testWidgets('K34: "2 Zwiebeln" lands as Zwiebeln with quantity 2', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);

    await app.container.read(shoppingListNamesServiceProvider).addMissing([
      '2 Zwiebeln',
    ]);

    final onion = await app.storedNamed('Zwiebeln');
    expect(onion, isNotNull);
    expect(onion!.quantity, 2);
  });

  testWidgets(
    'K58: a recipe ingredient takes the catalog name, no second Zwiebel',
    (tester) async {
      final app = await pumpShoppingPage(tester);

      await app.container.read(shoppingListNamesServiceProvider).addMissing([
        '1 mittlere Zwiebel',
      ]);

      final names = await _namesOnList(app);
      expect(names.where((name) => name == 'Zwiebeln'), hasLength(1));
      expect(names, isNot(contains('Zwiebel')));
      final onion = await app.storedNamed('Zwiebeln');
      expect(onion!.note, '1 mittlere');
      expect(onion.quantity, 1);
    },
  );

  testWidgets(
    'K58: Zwiebeln 2x from a manual add takes the recipe line in, 3x',
    (tester) async {
      final app = await pumpShoppingPage(
        tester,
        items: [entry('Zwiebeln', quantity: 2)],
      );

      await app.container.read(shoppingListNamesServiceProvider).addMissing([
        '1 mittlere Zwiebel',
      ]);

      final names = await _namesOnList(app);
      expect(names.where((name) => name == 'Zwiebeln'), hasLength(1));
      expect(names, isNot(contains('Zwiebel')));
      final onion = await app.storedNamed('Zwiebeln');
      expect(onion!.note, '1 mittlere');
      expect(onion.quantity, 3);
    },
  );

  // Source: K34 and K58 in lib/features/shoppinglist/CRITERIA.md: the note
  // of a line with two amounts joins an open entry without naming an amount
  // twice.
  testWidgets(
    'K58: "1 g 1 Prise Salz" from two recipes names each amount once',
    (tester) async {
      final app = await pumpShoppingPage(tester);
      final names = app.container.read(shoppingListNamesServiceProvider);

      await names.addMissing(['1 g 1 Prise Salz'], source: 'meal-1');
      await names.addMissing(['1 g 1 Prise Salz'], source: 'meal-2');

      final salt = await app.storedNamed('Salz');
      expect(salt!.note, '1 g, 1 Prise');
    },
  );

  testWidgets('K58: Spaghetti with "200 g" takes only the new amount in', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    final names = app.container.read(shoppingListNamesServiceProvider);

    await names.addMissing(['200 g Spaghetti'], source: 'meal-1');
    await names.addMissing(['200 g 1 Packung Spaghetti'], source: 'meal-2');

    final pasta = await app.storedNamed('Spaghetti');
    expect(pasta!.note, '200 g, 1 Packung');
  });

  // Source: K58 in lib/features/shoppinglist/CRITERIA.md, user decision
  // 2026-11-25 ("Ja, erhöhen"): a recipe line without an addition raises the
  // quantity of an item that is open on the list already.
  testWidgets('K58: "2 Zwiebeln" raises Zwiebeln 2x by hand to 4x, no note', (
    tester,
  ) async {
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Zwiebeln', quantity: 2)],
    );

    await app.container.read(shoppingListNamesServiceProvider).addMissing([
      '2 Zwiebeln',
    ], source: 'meal-1');

    final names = await _namesOnList(app);
    expect(names.where((name) => name == 'Zwiebeln'), hasLength(1));
    final onion = await app.storedNamed('Zwiebeln');
    expect(onion!.quantity, 4, reason: 'the line is not skipped');
    expect(onion.note, isNull);
  });

  testWidgets('K58: "2 Zwiebeln" from the same meal twice stays 2x', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    final service = app.container.read(shoppingListNamesServiceProvider);

    await service.addMissing(['2 Zwiebeln'], source: 'meal-1');
    await service.addMissing(['2 Zwiebeln'], source: 'meal-1');

    final onion = await app.storedNamed('Zwiebeln');
    expect(onion!.quantity, 2, reason: 'the same source does not double');
    expect(onion.note, isNull);
  });

  testWidgets('K58: raised once by a meal, asking again does not raise more', (
    tester,
  ) async {
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Zwiebeln', quantity: 2)],
    );
    final service = app.container.read(shoppingListNamesServiceProvider);

    await service.addMissing(['2 Zwiebeln'], source: 'meal-1');
    await service.addMissing(['2 Zwiebeln'], source: 'meal-1');

    expect((await app.storedNamed('Zwiebeln'))!.quantity, 4);
  });

  // Source: K59 in lib/features/shoppinglist/CRITERIA.md, made precise
  // 2026-11-25: the count of pieces comes from the structured recipe line
  // (amount with the unit "Stück"), not from its text. Each recipe is one
  // source. The recipe lines pass their structure to addMissingLines.
  testWidgets('K59: two recipes with onions add up to one entry of 3', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    final service = app.container.read(shoppingListNamesServiceProvider);

    await service.addMissingLines([
      (text: '1 mittlere Zwiebel', pieces: 1),
    ], source: 'recipe-1');
    await service.addMissingLines([
      (text: '2 kleine Zwiebeln', pieces: 2),
    ], source: 'recipe-2');

    final onions = [
      for (final item in await app.stored())
        if (!item.isArchived && item.name.startsWith('Zwiebel')) item,
    ];
    expect(onions, hasLength(1));
    expect(onions.single.name, 'Zwiebeln');
    expect(onions.single.note, '1 mittlere, 2 kleine');
    expect(onions.single.quantity, 3);
  });

  // Source: K59/K34 in lib/features/shoppinglist/CRITERIA.md: lines in g or
  // ml (no pieces) stay as before, "200 g Karotten" is 1x with the note
  // "200 g".
  testWidgets('K59: a line in grams stays 1x with its amount as the note', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    final service = app.container.read(shoppingListNamesServiceProvider);

    await service.addMissingLines([
      (text: '200 g Karotten', pieces: null),
    ], source: 'recipe-1');

    final carrots = await app.storedNamed('Karotten');
    expect(carrots, isNotNull);
    expect(carrots!.note, '200 g');
    expect(carrots.quantity, 1);
  });
}
