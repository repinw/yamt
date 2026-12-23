import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_plan_needs_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_plan_needs_dialog.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat_app;
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K124 in lib/features/shoppinglist/CRITERIA.md (user decisions
// 2026-12-20 (#1068); K75; the table is a proposal of 2026-12-22, user may
// object). "Milch", quantity 2, note "1 l", was ticked and stands under
// "Zuletzt verwendet"; "Eier" is open. Every way onto the list brings "Milch"
// back as the newest entry with what the new way brings, not with the old
// amount and note, and takes it out of "Zuletzt verwendet". One test per row.
//
// Seam of each row (the way the feature itself puts something on the list):
//  typed:                 the input of the tray, OK on the keyboard
//  import:                the page "Liste importieren" and its review page
//  Vorrat action:         the item page of the Vorrat (acceptance harness of
//                         the inventory), its action for the shopping list
//  low-stock question:    an eat from the Vorrat, answer "Auf die Liste"
//  dialog after planning: ShoppingPlanNeedsFlow.offer
//  reminder:              ShoppingPlanNeedsFlow.offer with offerNeverAsk
//  cooking mode:          CookRunShoppingService.pause
//  prepared meal:         PreparedMealsController
//                         .putPendingIngredientOnShoppingList
//  standing order:        a ticked entry with a past next date, page opens
//  favorites:             the tile under "Favoriten"

Map<String, dynamic> _milk({
  bool isFavorite = false,
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  DateTime? nextDueDate,
}) => storedEntry(
  'Milch',
  isDone: true,
  doneAt: past(5),
  quantity: 2,
  note: '1 l',
  isFavorite: isFavorite,
  repeatEveryDays: repeatEveryDays,
  repeatQuantity: repeatQuantity,
  nextDueDate: nextDueDate,
);

/// Eier (open) and Brot (ticked) next to the ticked Milch.
List<Map<String, dynamic>> _stored([Map<String, dynamic>? milk]) => [
  storedEntry('Eier', addedAt: past(1)),
  storedEntry('Brot', isDone: true, doneAt: past(4)),
  milk ?? _milk(),
];

List<ShoppingListItem> _storedItems([Map<String, dynamic>? milk]) => [
  for (final json in _stored(milk)) ShoppingListItem.fromJson(json),
];

final _wednesdayBreakfast = ShoppingPlanNeed(
  name: 'Milch',
  day: DateTime(2026, 11, 18),
  mealType: MealType.breakfast,
  amount: null,
  inMilliliters: false,
  isPartial: false,
);

/// "Milch" is open as the newest entry, with [quantity] and what the new way
/// brings, one entry only, and is gone from "Zuletzt verwendet".
Future<void> _expectBackAsNewest(
  WidgetTester tester,
  ShoppingAcceptance app, {
  required int quantity,
  String? amountLine,
  String? note,
  String? plan,
  Set<String> chips = const {},
}) async {
  expect(homeNames(tester), [
    'Eier',
    'Milch',
  ], reason: '"Milch" stands after "Eier": the newest');
  expect(
    tileLines(tester, 'Milch'),
    amountLine == null ? isEmpty : [amountLine],
    reason: 'the tile shows the new amount, not "2 × 1 l"',
  );
  final milk = (await app.stored()).where((item) => item.name == 'Milch');
  expect(milk, hasLength(1), reason: 'never two entries "Milch"');
  expect(milk.single.isDone, isFalse);
  expect(milk.single.quantity, quantity);
  expect(milk.single.note, note, reason: 'not the old note "1 l"');
  expect(keyed('shopping_list_tray_tiles'), findsOneWidget);
  await pickTrayWord(tester, TrayWord.recent);
  expect(trayNames(tester), [
    'Brot',
  ], reason: '"Milch" left "Zuletzt verwendet", "Brot" is still there');
  await showShop(tester);
  expect(shopNames(tester), ['Eier', 'Milch']);
  final shown = paragraphTexts(tester, shopRow('Milch')).join(' | ');
  if (plan != null) {
    expect(shown, contains(plan), reason: 'the row shows the new plan note');
  } else {
    expect(shown, isNot(contains('Für ')), reason: 'no plan on the row');
  }
  await showHome(tester);
  await expectUnderChips(tester, 'Milch', under: chips, pageChips: chips);
}

Future<ShoppingAcceptance> _openOnVorratFlow(
  WidgetTester tester,
  vorrat_app.VorratAcceptance app,
) => openListOn(tester, app.shopping);

Future<void> _offer(WidgetTester tester, {required bool reminder}) async {
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(
    ShoppingPlanNeedsFlow.offer(
      context,
      [_wednesdayBreakfast],
      isCancelled: () => false,
      offerNeverAsk: reminder,
    ),
  );
  await settle(tester);
  await tester.tap(find.byKey(ShoppingPlanNeedsDialog.addKey));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  const openItemKey = Key('inventory_acceptance_open_item');
  const shoppingActionKey = Key('eat_item_action_shopping_list');

  testWidgets('K124: typed "Milch 3" -> open, newest, 3, no note', (
    tester,
  ) async {
    final app = await pumpListPage(tester, stored: _stored());
    expect(trayNames(tester), contains('Milch'));

    await addInTray(tester, 'Milch 3');

    await _expectBackAsNewest(tester, app, quantity: 3, amountLine: '3×');
  });

  testWidgets('K124: the import, row "Milch" taken over with 2 -> open, '
      'newest, 2', (tester) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: _storedItems(),
      appTheme: true,
      aiAnswer: jsonEncode({
        'items': [
          {'name': 'Milch', 'quantity': 2, 'shelf': 'chilled'},
        ],
        'skipped': <String>[],
      }),
    );
    await tapAndSettle(tester, keyed('shopping_list_import_button'));
    await tester.enterText(
      find.byKey(ShoppingImportKeys.textField),
      '- 2 Milch',
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));

    await _expectBackAsNewest(tester, app, quantity: 2, amountLine: '2×');
  });

  testWidgets('K124: the action of the Vorrat item "Milch" -> open, newest, '
      '1', (tester) async {
    final item = vorrat_app.pack('milk', 500, name: 'Milch');
    final vorrat = await vorrat_app.pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      shoppingItems: _storedItems(),
    );
    await tester.tap(find.byKey(openItemKey));
    await vorrat_app.settle(tester);
    final action = find.byKey(shoppingActionKey);
    expect(action, findsOneWidget, reason: 'the item page offers the action');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await vorrat_app.settle(tester);

    final app = await _openOnVorratFlow(tester, vorrat);

    await _expectBackAsNewest(tester, app, quantity: 1);
  });

  testWidgets('K124: "Auf die Liste" in the low-stock question -> open, '
      'newest, 1', (tester) async {
    final item = vorrat_app.pack('milk', 325, name: 'Milch');
    final vorrat = await vorrat_app.pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      shoppingItems: _storedItems(),
    );
    await vorrat_app.eatGrams(tester, 200);
    expect(vorrat_app.lowStockQuestion, findsOneWidget);
    await tester.tap(vorrat_app.onTheListButton);
    await vorrat_app.settle(tester);

    final app = await _openOnVorratFlow(tester, vorrat);

    await _expectBackAsNewest(tester, app, quantity: 1);
  });

  testWidgets('K124: the dialog of missing ingredients after planning, need '
      'for Wednesday breakfast -> open, newest, 1, "Für Mi · Frühstück"', (
    tester,
  ) async {
    final app = await pumpListPage(tester, stored: _stored());

    await _offer(tester, reminder: false);

    await _expectBackAsNewest(
      tester,
      app,
      quantity: 1,
      plan: 'Für Mi · Frühstück',
    );
  });

  testWidgets('K124: the reminder of a short plan, same need -> open, '
      'newest, 1, "Für Mi · Frühstück"', (tester) async {
    final app = await pumpListPage(tester, stored: _stored());

    await _offer(tester, reminder: true);

    await _expectBackAsNewest(
      tester,
      app,
      quantity: 1,
      plan: 'Für Mi · Frühstück',
    );
  });

  testWidgets('K124: the cooking mode of "Milchreis-Rezept" pauses, line '
      '"500 ml Milch" -> open, newest, 1, note "500 ml", chip', (tester) async {
    final list = FakeShoppingListRepository(initialItems: _storedItems());
    addTearDown(list.dispose);
    await pauseCooking(tester, [
      cookRunOf('Milchreis-Rezept', id: 'run-1', line: '500 ml Milch'),
    ], onto: list);

    final app = await openListOn(tester, list);

    await _expectBackAsNewest(
      tester,
      app,
      quantity: 1,
      amountLine: '500 ml',
      note: '500 ml',
      chips: {'Milchreis-Rezept'},
    );
  });

  testWidgets('K124: the missing row "Milch" of a prepared meal -> open, '
      'newest, 1, its recipe chip', (tester) async {
    final list = FakeShoppingListRepository(initialItems: _storedItems());
    addTearDown(list.dispose);
    await putMealRowOnList(tester, 'Reisbrei', 'Milch', onto: list);

    final app = await openListOn(tester, list);

    await _expectBackAsNewest(tester, app, quantity: 1, chips: {'Reisbrei'});
  });

  testWidgets('K124: a standing order of "Milch" comes due (2 every 7 days) '
      '-> open, newest, 2', (tester) async {
    final app = await pumpListPage(
      tester,
      stored: _stored(
        _milk(
          repeatEveryDays: 7,
          repeatQuantity: 2,
          nextDueDate: acceptanceNow.subtract(const Duration(days: 1)),
        ),
      ),
    );

    await _expectBackAsNewest(tester, app, quantity: 2, amountLine: '2×');
  });

  testWidgets('K124: its tile under "Favoriten" (a favorite) -> open, '
      'newest, 1', (tester) async {
    final app = await pumpListPage(
      tester,
      stored: _stored(_milk(isFavorite: true)),
    );
    await pickTrayWord(tester, TrayWord.favorites);
    expect(trayNames(tester), ['Milch']);

    await tapAndSettle(tester, trayTile('Milch'));

    await _expectBackAsNewest(tester, app, quantity: 1);
  });
  group('K124: the brand of the ticked entry', () {
    // "Milch" by Weihenstephan, quantity 2, note "1 l", is ticked and stands
    // under "Zuletzt verwendet" only; "Eier" is open, "Brot" is ticked.
    List<Map<String, dynamic>> ticked() => _stored(
      storedEntry(
        'Milch',
        brand: 'Weihenstephan',
        isDone: true,
        doneAt: past(5),
        quantity: 2,
        note: '1 l',
      ),
    );

    Future<void> addByName(
      WidgetTester tester,
      ShoppingAcceptance app,
      String brand,
    ) async {
      await app.container
          .read(shoppingListNamesServiceProvider)
          .add('Milch', brand: brand);
      await settle(tester);
    }

    Future<void> expectBackWithBrand(
      WidgetTester tester,
      ShoppingAcceptance app,
    ) async {
      final milk = (await app.stored()).where((item) => item.name == 'Milch');
      expect(milk, hasLength(1), reason: 'never two entries "Milch"');
      expect(milk.single.isDone, isFalse);
      expect(milk.single.brand, 'Weihenstephan', reason: 'it keeps its brand');
      expect(milk.single.quantity, 1);
      expect(milk.single.note, isNull, reason: 'not the old note "1 l"');
      expect(homeNames(tester), ['Eier', 'Milch'], reason: 'the newest');
      await pickTrayWord(tester, TrayWord.recent);
      expect(trayNames(tester), ['Brot'], reason: 'Milch left the tray');
    }

    testWidgets('K124: ticked Milch by Weihenstephan, I type "Milch" -> '
        'Milch by Weihenstephan comes back, open, newest, keeps its brand', (
      tester,
    ) async {
      final app = await pumpListPage(tester, stored: ticked());

      await addInTray(tester, 'Milch');

      await expectBackWithBrand(tester, app);
    });

    testWidgets('K124: ticked Milch by Weihenstephan, I add Milch by '
        'Weihenstephan -> it comes back, open, newest', (tester) async {
      final app = await pumpListPage(tester, stored: ticked());

      await addByName(tester, app, 'Weihenstephan');

      await expectBackWithBrand(tester, app);
    });

    testWidgets('K124: ticked Milch by Weihenstephan, I add Milch by Alpro '
        '-> a new open entry Milch by Alpro, newest; the ticked one stays '
        'ticked and does not show under "Zuletzt verwendet"', (tester) async {
      final app = await pumpListPage(tester, stored: ticked());

      await addByName(tester, app, 'Alpro');

      final milk = [
        for (final item in await app.stored())
          if (item.name == 'Milch') (item.brand, item.isDone),
      ];
      expect(
        milk,
        unorderedEquals([('Alpro', false), ('Weihenstephan', true)]),
      );
      expect(homeNames(tester), ['Eier', 'Milch']);
      await pickTrayWord(tester, TrayWord.recent);
      expect(trayNames(tester), [
        'Brot',
      ], reason: '"Milch" is on the list, so it is missing in the tray (K115)');
    });

    testWidgets('K124: Milch by Weihenstephan open as well as ticked, I add '
        'anything named Milch -> the open entry is raised (K87); the ticked '
        'one stays ticked', (tester) async {
      final app = await pumpListPage(
        tester,
        stored: [
          storedEntry('Eier', addedAt: past(1)),
          storedEntry(
            'Milch',
            id: 'milch-open',
            brand: 'Weihenstephan',
            addedAt: past(2),
          ),
          storedEntry(
            'Milch',
            id: 'milch-ticked',
            brand: 'Weihenstephan',
            isDone: true,
            doneAt: past(5),
          ),
        ],
      );

      await addInTray(tester, 'Milch');

      final milk = {
        for (final item in await app.stored())
          if (item.name == 'Milch') item.id: item,
      };
      expect(milk['milch-open']!.isDone, isFalse);
      expect(milk['milch-open']!.quantity, 2, reason: 'raised by K87');
      expect(milk['milch-ticked']!.isDone, isTrue, reason: 'stays ticked');
      expect(homeNames(tester), [
        'Eier',
        'Milch',
      ], reason: 'the raised entry keeps its place');
    });
  });
}
