import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_plan_demand_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_list_view_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_item_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_home_shell_top_chrome.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/inventory/acceptance/eat_dock_handles.dart';
import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_inventory_item_repository.dart';
import '../../test/helpers/fake_meal_stock_repository.dart';
import '../../test/helpers/soft_keyboard_test_utils.dart';

// K157: the amount entered on the eat page goes through the Vorrat selection
// into Kombinieren.

InventoryItem _food(String id, String name) => InventoryItem.create(
  id: id,
  name: name,
  entryDate: DateTime(2026, 9, 27),
  storeName: 'Store',
  quantity: 1,
  initialAmount: 500,
  currentAmount: 500,
  amountUnit: InventoryAmountUnit.gram,
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 100,
    per100Protein: 10,
    per100Carbs: 10,
    per100Fat: 1,
  ),
);

/// The household's meals: none, kept in memory and streamed.
class _NoMeals implements PreparedMealRepository {
  @override
  Stream<List<PreparedMeal>> watchAll() async* {
    yield const <PreparedMeal>[];
  }

  @override
  Future<List<PreparedMeal>> readAll() async => const <PreparedMeal>[];

  @override
  Future<List<PreparedMeal>> readAllForChange() async => const <PreparedMeal>[];

  @override
  Future<bool> save(PreparedMeal meal) async => true;

  @override
  Future<bool> delete(String mealId) async => true;
}

/// Pumps until [finder] matches, at most ten seconds on the clock.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final end = tester.binding.clock.fromNowBy(const Duration(seconds: 10));
  while (finder.evaluate().isEmpty &&
      tester.binding.clock.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsOneWidget, reason: 'it shows up');
}

/// Pumps until the Vorrat page has finished loading. The list shows at once,
/// then the plans arrive and the list is built anew a moment later (the rows
/// are gone for a few frames, about 0.4 s on flutter-tester, longer on the
/// emulator). A row tapped in that gap opens an eat page whose caller is gone
/// when it closes, so "Kombinieren" would start no selection.
Future<void> _waitForLoadedPage(
  WidgetTester tester,
  ProviderContainer container,
) async {
  bool loaded() =>
      container.read(openPlanDemandProvider).hasValue &&
      container.read(inventoryListContentProvider).hasValue &&
      !container.read(inventoryListContentProvider).isLoading;
  final end = tester.binding.clock.fromNowBy(const Duration(seconds: 10));
  while (!loaded() && tester.binding.clock.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(loaded(), isTrue, reason: 'the page has loaded its list');
  // The new list is built with the next frame.
  await tester.pump();
}

/// Taps [finder] and, when given, waits until [then] has shown up: the
/// state the tap leads to, not a guessed time.
Future<void> _tap(WidgetTester tester, Finder finder, {Finder? then}) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  if (then != null) {
    await _waitFor(tester, then);
  }
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgetsKeyboardClosed(
    '200 g entered on the eat page come into Kombinieren',
    (tester) async {
      final items = FakeInventoryItemRepository([
        _food('skyr', 'Skyr'),
        _food('hafer', 'Haferflocken'),
      ]);
      final meals = _NoMeals();
      final shoppingList = FakeShoppingListRepository();
      addTearDown(shoppingList.dispose);
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 10, 12)),
          inventoryItemRepositoryProvider.overrideWithValue(items),
          preparedMealRepositoryProvider.overrideWithValue(meals),
          mealStockRepositoryProvider.overrideWithValue(
            FakeMealStockRepository(items: items, meals: meals),
          ),
          shoppingListRepositoryProvider.overrideWithValue(shoppingList),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: InventoryPage(includeHomeShellChrome: true)),
          ),
        ),
      );
      final skyrRow = find.byKey(const ValueKey('inventory_entry_row_skyr'));
      final haferRow = find.byKey(const ValueKey('inventory_entry_row_hafer'));
      await _waitForLoadedPage(tester, container);
      await _waitFor(tester, skyrRow);
      await _waitFor(tester, haferRow);

      await _tap(tester, skyrRow, then: find.byKey(eatDockKey));
      await dockEnterAmount(tester, '200');
      // The page closes and the Vorrat starts its selection with Skyr: the
      // check button of the selection is the sign. Tapping Haferflocken before
      // that would open its eat page, and a tap that lands on Skyr ends the
      // selection again.
      await _tap(
        tester,
        find.byKey(EatItemActionsCard.combineKey),
        then: find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
      );
      await _tap(tester, haferRow);
      await _tap(
        tester,
        find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
        then: find.byKey(EatCombineSection.addKey),
      );

      expect(
        find.descendant(
          of: find.byKey(const Key('eat_ingredient_row_skyr')),
          matching: find.text('200 g'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(EatCombineSection.addKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
