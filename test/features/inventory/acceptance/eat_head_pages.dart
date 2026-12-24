// How the tests of the head (#1062, K125 to K138, AM5) reach each head page,
// and the foods of the criteria. Expected values never come from here; they
// come from the criteria. Every page opens at 411 wide, 800 high, text size 1,
// in German.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_add_quick_eat_config.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_eat_flow.dart';
import 'package:yamt/features/product_search_hub/data/food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/data/product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart'
    as search;
import 'package:yamt/features/product_search_hub/presentation/product_ai_search_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_route_args.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';

import '../../../helpers/fake_inventory_item_repository.dart';

import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_page.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_flow.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/auth_user_data_key_session.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../../diary/acceptance/am_harness.dart'
    show haferflocken, openEntry, openPlan, plainEntry, plannedHaferflocken;
import '../../product_search_hub/acceptance/generic_scenario.dart'
    show serverFood;
import 'eat_dock_handles.dart';
import 'acceptance_harness.dart' show pumpVorrat;
import 'eat_dock_harness.dart';
import 'eat_memory.dart';
import 'eat_head_handles.dart';
import 'k58_k59_support.dart' show useScreen;

export '../../diary/acceptance/am_harness.dart'
    show
        haferflocken,
        kuchen,
        openEntry,
        openPlan,
        plainEntry,
        plannedHaferflocken;

/// The full label of "Speisequark Magerstufe" per 100 g: 68 kcal, 0,2 g Fett
/// (0,1 g saturated), 4,1 g Kohlenhydrate (4,0 g sugar), 12 g Eiweiß, fibre
/// 1 g and 0,1 g salt (K127, K132: the table has every row).
const quarkNutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 68,
  per100Fat: 0.2,
  per100SaturatedFat: 0.1,
  per100Carbs: 4.1,
  per100Sugar: 4,
  per100Fiber: 1,
  per100Protein: 12,
  per100Salt: 0.1,
);

/// "Speisequark Magerstufe" by "Gutes Land", [left] g of a pack of 500 g.
InventoryItem speisequark({int left = 500}) => stockFood(
  'Speisequark Magerstufe',
  id: 'quark',
  brand: 'Gutes Land',
  left: left,
  initial: 500,
  weight: '500 g',
  serving: 150,
).copyWith(nutrition: quarkNutrition);

/// "Bio Haferdrink ungesüßt mit Calcium": no photo, no drawn icon.
InventoryItem haferdrink() => stockFood(
  'Bio Haferdrink ungesüßt mit Calcium',
  id: 'haferdrink',
  left: 1000,
  initial: 1000,
  weight: '1000 ml',
  unit: InventoryAmountUnit.milliliter,
);

/// "Apfel" as the search server has it: per 100 g 0,5 g Fett, 11,7 g
/// Kohlenhydrate, 0,4 g Eiweiß, a portion "Klein" of 90 g.
final Map<String, Object?> serverApfelHead = serverFood(
  id: 'apfel',
  name: 'Apfel',
  note: null,
  icon: 'apfel',
  kcal: 52,
  fat: 0.5,
  carbs: 11.7,
  protein: 0.4,
  portions: const [('klein', 'Klein', 90.0, false)],
);

/// A page that has a head, and what it shows.
typedef HeadPage = ({
  String label,
  Future<void> Function(WidgetTester tester) open,
  String name,
  String? line,
});

/// A phone of 411 × 800, text size [scale].
void phone(WidgetTester tester, {double scale = 1, double width = 411}) =>
    useScreen(tester, scale, width: width);

/// The page "In den Vorrat" of [item] (K125, K38) in German.
Future<void> openStockAddPage(
  WidgetTester tester,
  InventoryItem item, {
  int packages = 1,
}) async {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 12, 12)),
        // The real line watches the shopping list controller: fake the
        // repository below it, not the line itself.
        shoppingListRepositoryProvider.overrideWithValue(
          FakeShoppingListRepository(),
        ),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showInventoryStockAddPage(
              context: context,
              item: item,
              initialPackages: packages,
              offersEat: true,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await dockSettle(tester);
}

/// The page "Kombinieren": the eat page of [item] with the foods [picks]
/// added (K125, K134, K135).
Future<void> openKombinieren(
  WidgetTester tester,
  InventoryItem item,
  List<InventoryItem> picks, {
  ThemeData? theme,
}) async {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 12, 12)),
      appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                key: const Key('open_kombinieren'),
                onPressed: () => Navigator.of(context).push<Object?>(
                  MaterialPageRoute<Object?>(
                    fullscreenDialog: true,
                    builder: (_) => InventoryItemHubPage(
                      item: item,
                      initialPicks: picks,
                      onAction: (_, _) async => false,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open_kombinieren')));
  await dockSettle(tester);
}

/// A food of a Kombinieren meal: [grams] g in a pack, nutrition per 100 g.
InventoryItem mealFood(
  String id,
  String name, {
  double kcal = 100,
  double? fat = 1,
  double? carbs = 10,
  double? protein = 5,
  int grams = 500,
}) => stockFood(name, id: id, left: grams, initial: grams, kcal: kcal).copyWith(
  nutrition: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: kcal,
    per100Fat: fat,
    per100Carbs: carbs,
    per100Protein: protein,
  ),
);

/// Sets the amount of the Kombinieren row [id] to [grams] by a tap on its
/// amount and the field under it (K135: as today).
Future<void> setRowAmount(WidgetTester tester, String id, String grams) async {
  await tester.ensureVisible(find.byKey(eatIngredientAmountKey(id)));
  await tester.tap(find.byKey(eatIngredientAmountKey(id)));
  await dockSettle(tester);
  await tester.enterText(find.byKey(eatIngredientAmountFieldKey(id)), grams);
  await dockSettle(tester);
}

/// The head pages of K125, each with the name and the small line the
/// criterion gives. Kombinieren and the diary pages are in [headPages] too.
List<HeadPage> headPages() => [
  (
    label: 'eat page of "Speisequark Magerstufe" from the Vorrat',
    open: (tester) => openItemPage(tester, speisequark()),
    name: 'Speisequark Magerstufe',
    line: 'Gutes Land · 500 g im Vorrat',
  ),
  (
    label: 'eat page of "Apfel" from the search',
    open: (tester) async {
      await openApfelPage(tester, server: serverApfelHead);
    },
    name: 'Apfel',
    line: null,
  ),
  (
    label: 'eat page of "Bio Haferdrink ungesüßt mit Calcium"',
    open: (tester) => openItemPage(tester, haferdrink()),
    name: 'Bio Haferdrink ungesüßt mit Calcium',
    line: '1000 ml im Vorrat',
  ),
  (
    label: 'eat page of the cooked meal "Chili sin Carne"',
    open: (tester) => openMealPage(tester, chili()),
    name: 'Chili sin Carne',
    line: '3 Portionen im Vorrat',
  ),
  (
    label: '"In den Vorrat" for "Speisequark Magerstufe"',
    open: (tester) => openStockAddPage(tester, speisequark()),
    name: 'Speisequark Magerstufe',
    line: 'Gutes Land · Packung: 500 g',
  ),
  (
    label: 'diary entry "Banane"',
    open: (tester) =>
        openEntry(tester, plainEntry('Banane', amount: 120, per100Kcal: 89)),
    name: 'Banane',
    line: null,
  ),
  (
    label: 'plan of "Haferflocken" for tomorrow',
    open: (tester) async {
      await openPlan(tester, plannedHaferflocken());
    },
    name: 'Haferflocken',
    line: null,
  ),
  (
    label: 'Kombinieren: "Gouda" with "Brot" added',
    open: (tester) => openKombinieren(tester, mealFood('gouda', 'Gouda'), [
      mealFood('brot', 'Brot'),
    ]),
    name: 'Gouda + Brot',
    line: null,
  ),
];

/// The cooked meal opened only to eat, the way the diary's "Essen" opens it:
/// no meal actions, no list of the Vorrat page (K132, K135).
Future<void> openMealOnlyToEat(WidgetTester tester, PreparedMeal meal) async {
  await pumpVorrat(
    tester,
    items: const [],
    openItemId: 'none',
    preparedMeals: [meal],
    openMealId: meal.id,
    extraOverrides: [
      EatMemory().provide,
      appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
    ],
  );
  unawaited(
    PreparedMealEatFlow.eat(
      context: tester.element(
        find.byKey(const Key('inventory_acceptance_open_meal')),
      ),
      meal: meal,
    ),
  );
  await dockSettle(tester);
}

const _estimate = FoodEstimate(
  name: 'Rice bowl',
  portionGrams: 200,
  kcalLean: 150,
  kcalRich: 300,
  per100: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 100,
    per100Protein: 4,
    per100Carbs: 18,
    per100Fat: 2,
  ),
  ingredients: [
    FoodEstimateIngredient(name: 'Rice', grams: 150, kcal: 120),
    FoodEstimateIngredient(name: 'Oil', grams: 50, kcal: 80),
  ],
);

/// A Vorrat item that holds an AI estimate with the ingredient lines "Rice"
/// (120 kcal) and "Oil" (80 kcal), which have kcal only.
InventoryItem estimateBowl() {
  final item = InventoryItem.create(
    id: 'item-bowl',
    name: 'Rice bowl',
    entryDate: DateTime.utc(2026, 10, 2),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 400,
    currentAmount: 400,
    amountUnit: InventoryAmountUnit.gram,
    weight: '400 g',
    nutrition: _estimate.per100,
    aiEstimated: true,
  );
  return item.copyWith(
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: _estimate,
        level: FoodEstimateLevel.normal,
        description: 'with chili oil',
        photoUrls: ['gs://yamt/users/u1/food_photos/p1.jpg'],
      ),
    ),
  );
}

/// The AI estimate on the Vorrat item's page (K132, K135).
Future<void> openEstimateOnVorratPage(WidgetTester tester) async {
  final item = estimateBowl();
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 12, 12)),
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
      firebaseFirestoreProvider.overrideWith((ref) => null),
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository([item]),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.listen(inventoryItemsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<Object?>(
              MaterialPageRoute(
                builder: (_) => InventoryItemHubPage(
                  item: item,
                  onAction: (_, _) => Future.value(false),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await dockSettle(tester);
}

class _Voice extends Fake implements VoiceSearchService {
  @override
  bool get isListening => false;

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}

class _Photos extends Fake implements ProductPhotoRepository {}

class _Estimates implements FoodEstimateRepository {
  @override
  Future<List<search.FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => const [];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<search.FoodEstimatePhoto> photos,
  }) async => const FoodEstimate(
    name: 'Linsensuppe',
    portionGrams: 400,
    kcalLean: 300,
    kcalRich: 400,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 80,
      per100Fat: 2,
      per100Carbs: 10,
      per100Protein: 5,
    ),
    ingredients: [
      FoodEstimateIngredient(name: 'Linsen', grams: 100, kcal: 100),
    ],
  );
}

/// The estimate page of the search: "Linsensuppe" with the ingredient line
/// "Linsen" (100 kcal, kcal only) (K125, K132, K135).
Future<void> openEstimateSearchPage(WidgetTester tester) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => unawaited(
                pushManualProductSearchPage<Object>(
                  context: context,
                  args: ManualProductSearchRouteArgs.aiSearch(
                    item: InventoryItem.create(
                      id: 'item-1',
                      name: 'Placeholder',
                      entryDate: DateTime.utc(2026, 12, 12),
                      storeName: 'Rewe',
                      quantity: 1,
                    ),
                    initialPrompt: 'Linsensuppe',
                    showEatImmediatelyOption: true,
                    initialAction:
                        InventoryReceiptManualProductAction.addToInventory,
                    quickEatConfig: const InventoryManualAddQuickEatConfig(
                      quickEatOnly: true,
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.productSearchChildFlow,
        pageBuilder: buildManualProductSearchRoutePage,
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        foodEstimateRepositoryProvider.overrideWithValue(_Estimates()),
        productPhotoRepositoryProvider.overrideWithValue(_Photos()),
        voiceSearchServiceProvider.overrideWithValue(_Voice()),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
  await tester.pumpAndSettle();
}
