import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_demand.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_shopping.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_plan_needs_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_plan_needs_dialog.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat_app;
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K113 in lib/features/shoppinglist/CRITERIA.md (user idea
// 2026-12-20; prototype 2026-12-22; the plan rows are proposals of
// 2026-12-22). One test per row of the table. "Chip" means the row of recipe
// chips of K112: the entry shows under the chip of its recipe, and under no
// other chip; without any recipe on the list there is no row of chips.
//
// The seam of every row is named in the test. Not testable now, for the
// builder: the row "the plan need ... under Geht aus" for a recipe needs a
// recipe on what the tray is given (a field of ShoppingSuggestion or of the
// plan need that the tray reads); it is left out until that seam exists.

const _lasagne = 'Lasagne';
const _chili = 'Chili con Carne';

CookRun _run(String name, {required String id}) => cookRunOf(name, id: id);

Future<FakeShoppingListRepository> _pauseCooking(
  WidgetTester tester,
  List<CookRun> runs,
) async {
  final list = FakeShoppingListRepository();
  addTearDown(list.dispose);
  await pauseCooking(tester, runs, onto: list);
  return list;
}

Future<FakeShoppingListRepository> _putMealRow(
  WidgetTester tester,
  String mealName,
  String row,
) async {
  final list = FakeShoppingListRepository();
  addTearDown(list.dispose);
  await putMealRowOnList(tester, mealName, row, onto: list);
  return list;
}

/// The needs of a plan: the planned recipe [recipe] lacks [ingredient]
/// (a recipe plan: the seam is `inventoryShoppingPlanNeeds`, as the dialog
/// after planning and the reminder build their needs).
List<ShoppingPlanNeed> _recipeNeeds(String recipe, String ingredient) {
  final day = DateTime(2026, 11, 18, 19);
  final plan = CalorieEntry.bundle(
    id: 'plan-1',
    userId: 'user-1',
    name: recipe,
    mealType: MealType.dinner,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    bundleSourcePreparedMealId: 'source',
    bundleConsumedPortions: 1,
    bundleTotalPortions: 2,
    bundleComponents: const [],
    loggedAt: day,
    createdAt: day,
    updatedAt: day,
  ).copyWith(bundleSourceTemplateId: 't1');
  return inventoryShoppingPlanNeeds(
    [plan],
    _demand(
      unstocked: {
        'plan-1': [(name: ingredient, amount: null, inMilliliters: false)],
      },
    ),
    const [],
  );
}

/// The needs of a plan of a food that is no recipe: [food] is short.
List<ShoppingPlanNeed> _foodNeeds(String food) {
  final day = DateTime(2026, 11, 18, 8);
  final plan = CalorieEntry.create(
    id: 'plan-2',
    userId: 'user-1',
    name: food,
    mealType: MealType.breakfast,
    consumedAmount: 400,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 100,
    per100Protein: 1,
    per100Carbs: 1,
    per100Fat: 1,
    sourceInventoryItemId: 'item',
    loggedAt: day,
    createdAt: day,
    updatedAt: day,
  );
  return inventoryShoppingPlanNeeds(
    [plan],
    _demand(missingShare: {'plan-2': 1}),
    const [],
  );
}

InventoryPlanDemand _demand({
  Map<String, double> missingShare = const {},
  Map<String, List<PlanUnstockedIngredient>> unstocked = const {},
}) => (
  plannedByItemId: const {},
  runReservedByItemId: const {},
  missingByItemId: const {},
  plannedPortionsByMealId: const {},
  missingShareByPlanId: missingShare,
  missingIngredientsByPlanId: const {},
  unstockedIngredientsByPlanId: unstocked,
);

/// Offers [needs] the way the dialog after planning does ([reminder] false)
/// or the reminder of a short plan does ([reminder] true), and answers yes:
/// the seam is `ShoppingPlanNeedsFlow.offer`.
Future<void> _offer(
  WidgetTester tester,
  List<ShoppingPlanNeed> needs, {
  required bool reminder,
}) async {
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(
    ShoppingPlanNeedsFlow.offer(
      context,
      needs,
      isCancelled: () => false,
      offerNeverAsk: reminder,
    ),
  );
  await settle(tester);
  await tester.tap(find.byKey(ShoppingPlanNeedsDialog.addKey));
  await settle(tester);
}

/// Imports the line "Zwiebeln" through the page "Liste importieren" and takes
/// the row over. The reading still returns a shelf, which the import ignores.
Future<void> _importOnions(WidgetTester tester) async {
  await tapAndSettle(tester, keyed('shopping_list_import_button'));
  await tester.enterText(
    find.byKey(ShoppingImportKeys.textField),
    '- 2 Zwiebeln',
  );
  await settle(tester);
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));
}

final String _importAnswer = jsonEncode({
  'items': [
    {'name': 'Zwiebeln', 'quantity': 2, 'shelf': 'produce'},
  ],
  'skipped': <String>[],
});

void main() {
  setUpAll(loadAppFonts);

  group('K113: the cooking mode and the prepared meal', () {
    testWidgets('K113: the cooking mode of "Lasagne" pauses because Zwiebeln '
        'is missing -> Lasagne', (tester) async {
      final list = await _pauseCooking(tester, [_run(_lasagne, id: 'run-1')]);

      await openListOn(tester, list);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne},
        pageChips: {_lasagne},
      );
    });

    testWidgets('K113: the missing row "Zwiebeln" of the prepared meal '
        '"Lasagne" -> Lasagne', (tester) async {
      final list = await _putMealRow(tester, _lasagne, 'Zwiebeln');

      await openListOn(tester, list);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne},
        pageChips: {_lasagne},
      );
    });

    testWidgets('K113: the cooking mode of "Lasagne", then of "Chili con '
        'Carne", both missing Zwiebeln -> both chips', (tester) async {
      final list = await _pauseCooking(tester, [
        _run(_lasagne, id: 'run-1'),
        _run(_chili, id: 'run-2'),
      ]);

      await openListOn(tester, list);

      expect(
        (await storedMapsOf(list)).where((item) => item['name'] == 'Zwiebeln'),
        hasLength(1),
        reason: 'one entry for both recipes (K59)',
      );
      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne, _chili},
        pageChips: {_lasagne, _chili},
      );
    });
  });

  group('K113: by hand, from the tray and back from the shop', () {
    testWidgets('K113: typed by hand while it was open for "Lasagne" (raised) '
        '-> Lasagne', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Zwiebeln', addedAt: past(1), recipes: [_lasagne]),
        ],
      );

      await addInTray(tester, 'Zwiebeln');

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne},
        pageChips: {_lasagne},
      );
    });

    testWidgets('K113: typed in the tray -> none', (tester) async {
      await pumpListPage(tester, stored: [storedEntry('Milch')]);

      await addInTray(tester, 'Zwiebeln');

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });

    testWidgets('K113: picked from a tile of the tray -> none', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: past(1)),
          storedEntry('Zwiebeln', isFavorite: true, isArchived: true),
        ],
      );
      await pickTrayWord(tester, TrayWord.favorites);

      await tapAndSettle(tester, trayTile('Zwiebeln'));

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });

    testWidgets('K113: put back from "Zuletzt verwendet", also when it was '
        'for "Lasagne" -> none', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: past(1)),
          storedEntry(
            'Zwiebeln',
            isDone: true,
            doneAt: past(2),
            recipes: [_lasagne],
          ),
        ],
      );

      await tapAndSettle(tester, trayTile('Zwiebeln'));

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });

    testWidgets('K113: taken back with "Zurückholen" when it was for '
        '"Lasagne" -> Lasagne', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: past(1)),
          storedEntry('Zwiebeln', addedAt: past(2), recipes: [_lasagne]),
        ],
      );
      await showShop(tester);
      await tickOff(tester, 'Zwiebeln');

      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));
      await showHome(tester);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne},
        pageChips: {_lasagne},
      );
    });

    testWidgets('K113: the import -> none', (tester) async {
      await pumpShoppingPage(
        tester,
        items: [entry('Milch')],
        aiAnswer: _importAnswer,
        appTheme: true,
      );

      await _importOnions(tester);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });

    testWidgets('K113: a standing order that comes due -> none', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: past(1)),
          storedEntry(
            'Zwiebeln',
            isDone: true,
            doneAt: past(2),
            recipes: [_lasagne],
            repeatEveryDays: 7,
            nextDueDate: acceptanceNow.subtract(const Duration(days: 1)),
          ),
        ],
      );

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });
  });

  group('K113: from the Vorrat', () {
    const openItemKey = Key('inventory_acceptance_open_item');
    const shoppingActionKey = Key('eat_item_action_shopping_list');

    testWidgets('K113: the action of a Vorrat item -> none', (tester) async {
      final item = vorrat_app.pack('onion', 500, name: 'Zwiebeln');
      final app = await vorrat_app.pumpVorrat(
        tester,
        items: [item],
        openItemId: item.id,
      );
      await tester.tap(find.byKey(openItemKey));
      await vorrat_app.settle(tester);
      final action = find.byKey(shoppingActionKey);
      expect(action, findsOneWidget, reason: 'the item page offers the action');
      await tester.ensureVisible(action);
      await tester.tap(action);
      await vorrat_app.settle(tester);

      await openListOn(tester, app.shopping);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });

    testWidgets('K113: "Auf die Liste" in the low-stock question -> none', (
      tester,
    ) async {
      final item = vorrat_app.pack('onion', 325, name: 'Zwiebeln');
      final app = await vorrat_app.pumpVorrat(
        tester,
        items: [item],
        openItemId: item.id,
      );
      await vorrat_app.eatGrams(tester, 200);
      expect(vorrat_app.lowStockQuestion, findsOneWidget);
      await tester.tap(vorrat_app.onTheListButton);
      await vorrat_app.settle(tester);

      await openListOn(tester, app.shopping);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: const {},
        pageChips: const {},
      );
    });
  });

  group('K113: from the plan', () {
    testWidgets('K113: the dialog of missing ingredients after I plan the '
        'recipe "Lasagne" -> Lasagne', (tester) async {
      await pumpListPage(tester, stored: [storedEntry('Milch')]);

      await _offer(tester, _recipeNeeds(_lasagne, 'Zwiebeln'), reminder: false);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne},
        pageChips: {_lasagne},
      );
    });

    testWidgets('K113: the reminder of a short plan, for the planned recipe '
        '"Lasagne" -> Lasagne', (tester) async {
      await pumpListPage(tester, stored: [storedEntry('Milch')]);

      await _offer(tester, _recipeNeeds(_lasagne, 'Zwiebeln'), reminder: true);

      await expectUnderChips(
        tester,
        'Zwiebeln',
        under: {_lasagne},
        pageChips: {_lasagne},
      );
    });

    testWidgets('K113: the dialog for a planned food that is no recipe, '
        '"Skyr" for breakfast -> none', (tester) async {
      await pumpListPage(tester, stored: [storedEntry('Milch')]);

      await _offer(tester, _foodNeeds('Skyr'), reminder: false);

      await expectUnderChips(
        tester,
        'Skyr',
        under: const {},
        pageChips: const {},
      );
    });

    testWidgets('K113: the reminder for a planned food that is no recipe, '
        '"Skyr" -> none', (tester) async {
      await pumpListPage(tester, stored: [storedEntry('Milch')]);

      await _offer(tester, _foodNeeds('Skyr'), reminder: true);

      await expectUnderChips(
        tester,
        'Skyr',
        under: const {},
        pageChips: const {},
      );
    });
  });
}
