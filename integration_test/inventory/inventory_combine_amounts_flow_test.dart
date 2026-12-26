import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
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
  Future<List<PreparedMeal>> readAllForChange() async =>
      const <PreparedMeal>[];

  @override
  Future<bool> save(PreparedMeal meal) async => true;

  @override
  Future<bool> delete(String mealId) async => true;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await _settle(tester);
  await tester.tap(finder);
  await _settle(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('200 g entered on the eat page come into Kombinieren', (
    tester,
  ) async {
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
    await _settle(tester);

    await _tap(tester, find.byKey(const ValueKey('inventory_entry_row_skyr')));
    await dockEnterAmount(tester, '200');
    await _tap(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tap(tester, find.byKey(const ValueKey('inventory_entry_row_hafer')));
    await _tap(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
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
  });
}
