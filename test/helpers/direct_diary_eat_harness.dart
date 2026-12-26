import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/eat_selection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_combined_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_completion_flow.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../features/calories/support/fake_calories_repositories.dart';
import '../features/calories/support/fake_planned_entry_repository.dart';
import '../features/inventory/acceptance/eat_dock_handles.dart';
import '../features/product_search_hub/support/fake_product_search_sources.dart';
import '../features/shoppinglist/support/fake_shopping_list_repository.dart';
import 'fake_barcode_sources.dart';
import 'fake_inventory_item_repository.dart';
import 'fake_meal_stock_repository.dart';
import 'fake_prepared_meal_repository.dart';
import 'fake_rest_to_stock_question_repository.dart';
import 'fake_shopping_shelf_choice_repository.dart';
import 'household_members_overrides.dart';
import 'memory_app_preferences.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// The Vorrat commit store of the app as a fake: it saves the entry in the
/// fake diary and takes each pending amount out of the fake Vorrat.
class _FakeCommitStore implements InventoryCalorieEntryCommitStore {
  new(this._vorrat, this._diary);

  final FakeInventoryItemRepository _vorrat;
  final FakeCalorieLogRepository _diary;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    final results = <InventoryCalorieEntryCommitResult>[];
    final items = List<InventoryItem>.of(_vorrat.items);
    for (final pending in pendingConsumptions) {
      final index = items.indexWhere((item) => item.id == pending.itemId);
      final reduced = items[index].reducedBy(
        pending.amount,
        consumedAt: entry.loggedAt,
      )!;
      items[index] = reduced;
      results.add(
        InventoryCalorieEntryCommitResult(
          itemId: reduced.id,
          quantity: reduced.quantity,
          currentAmount: reduced.currentAmount,
        ),
      );
    }
    await _vorrat.replaceItems(items);
    await _diary.saveEntry(entry);
    return results;
  }

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> saveEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async => null;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> deleteEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async => null;
}

/// The app with a button "run" that runs the completion of the product search
/// hub, the way every food from an AI photo, an AI text, the search or a
/// barcode scan is eaten into the diary. Only the data layer is faked.
class DirectDiaryEatApp {
  const new _({
    required this.vorrat,
    required this.shopping,
    required this.diary,
    required this.meals,
    required this.container,
  });

  /// The fake Vorrat.
  final FakeInventoryItemRepository vorrat;

  /// The fake shopping list.
  final FakeShoppingListRepository shopping;

  /// The fake diary.
  final FakeCalorieLogRepository diary;

  /// The fake prepared meals.
  final FakePreparedMealRepository meals;

  /// The providers of the app.
  final ProviderContainer container;
}

/// A food of [name] with nutrition and a package of 500 g, as the editor of
/// a found product hands it over.
InventoryItem foundFood(String name) => InventoryItem.create(
  id: 'found-${name.toLowerCase()}',
  name: name,
  entryDate: DateTime.now(),
  storeName: 'Manual',
  quantity: 1,
  weight: '500 g',
  initialAmount: 500,
  currentAmount: 500,
  amountUnit: InventoryAmountUnit.gram,
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 150,
    per100Protein: 8,
    per100Carbs: 15,
    per100Fat: 6,
  ),
);

/// The result of the editor for [item] with the wish to eat [grams] now.
InventoryReceiptManualProductResult eatNowResult(
  InventoryItem item,
  int grams,
) => InventoryReceiptManualProductResult(
  item: item,
  action: InventoryReceiptManualProductAction.eatNow,
  requiresGlobalPersistence: false,
  skipMissingBarcodePrompt: true,
  eatSelection: EatSelection(
    inventoryAmount: grams,
    loggedAt: DateTime.now(),
    mealType: MealType.lunch,
  ),
);

/// The result of the editor for [item] to put it into the Vorrat.
InventoryReceiptManualProductResult toVorratResult(InventoryItem item) =>
    InventoryReceiptManualProductResult(
      item: item,
      action: InventoryReceiptManualProductAction.addToInventory,
      requiresGlobalPersistence: false,
      skipMissingBarcodePrompt: true,
    );

/// Opens the app in German over [items] in the Vorrat.
Future<DirectDiaryEatApp> pumpDirectDiaryEat(
  WidgetTester tester, {
  List<InventoryItem> items = const [],
  List<Override> extraOverrides = const [],
  InventoryCalorieEntryCommitStore Function(
    FakeInventoryItemRepository vorrat,
    FakeCalorieLogRepository diary,
  )?
  commitStore,
}) async {
  final vorrat = FakeInventoryItemRepository(items);
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  final diary = FakeCalorieLogRepository();
  final meals = FakePreparedMealRepository();
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
        commitStore?.call(vorrat, diary) ?? _FakeCommitStore(vorrat, diary),
      ),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      preparedMealRepositoryProvider.overrideWithValue(meals),
      mealStockRepositoryProvider.overrideWithValue(
        FakeMealStockRepository(items: vorrat, meals: meals),
      ),
      restToStockQuestionRepositoryProvider.overrideWithValue(
        FakeRestToStockQuestionRepository(),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(
        FakeGlobalBarcodeCandidateRepository(),
      ),
      globalFoodItemRepositoryProvider.overrideWithValue(
        FakeGlobalFoodItemRepository(),
      ),
      // A one-time migration of stored data waits for a known update status.
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(DateTime.now),
      ...extraOverrides,
    ],
  );
  addTearDown(diary.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  // Disposed first of the three, so that nothing listens when they stop.
  addTearDown(container.dispose);
  // The app keeps the Vorrat warm, so its writes outlive a tap.
  container.listen(inventoryItemsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => Column(
                    children: [
                      FilledButton(
                        key: const Key('direct_eat_run'),
                        onPressed: () => unawaited(_pending(context, ref)),
                        child: const Text('run'),
                      ),
                      FilledButton(
                        key: const Key('direct_eat_shopping'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const InventoryShoppingListPage(),
                          ),
                        ),
                        child: const Text('shopping'),
                      ),
                      FilledButton(
                        key: const Key('direct_eat_settings'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const Scaffold(body: SettingsPage()),
                          ),
                        ),
                        child: const Text('settings'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/home/cooked/:id',
              builder: (_, _) => const Scaffold(),
            ),
          ],
        ),
      ),
    ),
  );
  await settleDirectEat(tester);
  addTearDown(() async {
    // Lets the timers of the snack bars and the sheets run out.
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
  return DirectDiaryEatApp._(
    vorrat: vorrat,
    shopping: shopping,
    diary: diary,
    meals: meals,
    container: container,
  );
}

Future<void> Function(BuildContext, WidgetRef) _pending = (_, _) async {};

/// Lets the asynchronous streams and the animations finish.
Future<void> settleDirectEat(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    // The fake Firestore answers after a real moment.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Eats [result] straight into the diary, the way the product search hub
/// does after a photo, a text, a search or a scan. A question about keeping
/// the rest of the package is answered with "Nein".
Future<void> eatStraightIntoDiary(
  WidgetTester tester,
  InventoryReceiptManualProductResult result,
) async {
  _pending = (context, _) async {
    await completeProductSearchHubResult(
      context: context,
      args: const ProductSearchHubRouteArgs.diary(),
      sourceKey: 'direct-eat',
      result: result,
    );
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
  final no = find.text('Nein');
  if (no.evaluate().isNotEmpty) {
    await tester.tap(no);
    await settleDirectEat(tester);
  }
}

/// Eats [result] straight into the diary like [eatStraightIntoDiary], but
/// answers no question: a dialog that comes up stays open for the test.
Future<void> startEatingStraightIntoDiary(
  WidgetTester tester,
  InventoryReceiptManualProductResult result,
) async {
  _pending = (context, _) async {
    await completeProductSearchHubResult(
      context: context,
      args: const ProductSearchHubRouteArgs.diary(),
      sourceKey: 'direct-eat',
      result: result,
    );
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
}

/// Puts [result] into the Vorrat, the way "In den Vorrat" does.
Future<void> putIntoVorrat(
  WidgetTester tester,
  InventoryReceiptManualProductResult result,
) async {
  _pending = (context, _) async {
    await completeProductSearchHubResult(
      context: context,
      args: const ProductSearchHubRouteArgs.inventory(),
      sourceKey: 'to-vorrat',
      result: result,
    );
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
}

/// The open entries on the shopping list.
Future<List<ShoppingListItem>> openShoppingEntries(
  DirectDiaryEatApp app,
) async => [
  for (final item in await app.shopping.readAll())
    if (item.isOpen) item,
];

/// Opens the shopping list page of the app (with the suggestions of the
/// Vorrat).
Future<void> openShoppingPage(WidgetTester tester) async {
  // The question "Vorrat ist bald leer ..." is not what these tests look at.
  final notNow = find.text('Nicht jetzt');
  if (notNow.evaluate().isNotEmpty) {
    await tester.tap(notNow);
    await settleDirectEat(tester);
  }
  // The snack bar "Ins Tagebuch eingetragen" covers the button until it has
  // run out (K6: the question no longer stands in its way).
  await tester.pump(const Duration(seconds: 10));
  await tester.pump(const Duration(seconds: 1));
  await tester.tap(find.byKey(const Key('direct_eat_shopping')));
  await settleDirectEat(tester);
}

/// Opens the Vorrat item [itemId] and eats [grams] of it, then taps "Ins
/// Tagebuch": the way the Vorrat is eaten.
Future<void> eatFromVorrat(
  WidgetTester tester,
  DirectDiaryEatApp app,
  String itemId,
  int grams,
) async {
  final item = (await app.vorrat.readAll()).firstWhere(
    (item) => item.id == itemId,
  );
  _pending = (context, ref) async {
    await InventoryItemHubFlow.open(context: context, ref: ref, item: item);
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
  await dockEnterAmount(tester, '$grams');
  await settleDirectEat(tester);
  final confirm = find.byKey(eatDockMainButtonKey);
  await tester.ensureVisible(confirm);
  await tester.tap(confirm);
  await settleDirectEat(tester);
}

/// Eats the Vorrat item [itemId] ([grams]) together with the catalog food
/// [found] ([foundGrams], not a Vorrat item): "Kombinieren" in the item hub
/// and then eating the meal into the diary, the way the combined eat flow
/// is run.
Future<void> eatCombinedWithFoundFood(
  WidgetTester tester,
  DirectDiaryEatApp app,
  String itemId,
  int grams,
  InventoryItem found,
  int foundGrams, {
  bool keepInStock = false,
}) async {
  final item = (await app.vorrat.readAll()).firstWhere(
    (item) => item.id == itemId,
  );
  InventoryItemEatRequest request(int amount) => InventoryItemEatRequest(
    inventoryAmount: amount,
    loggedAt: DateTime.now(),
    mealType: MealType.lunch,
  );
  final pick = (
    item: found,
    request: request(foundGrams),
    component: CalorieEntryBundleComponent(
      name: found.name,
      amountLabel: '$foundGrams g',
      totalKcal: 150,
      totalProtein: 8,
      totalCarbs: 15,
      totalFat: 6,
    ),
    searchResult: eatNowResult(found, foundGrams),
  );
  _pending = (context, ref) async {
    final run = keepInStock
        ? InventoryCombinedEatFlow.storeAsMeal
        : InventoryCombinedEatFlow.eat;
    await run(
      context: context,
      ref: ref,
      item: item,
      request: request(grams),
      picks: [pick],
    );
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
}

/// Eats the Vorrat item [itemId] ([grams]) together with another Vorrat item
/// [otherItemId] ([otherGrams]): "Kombinieren" with a second stock item, then
/// "Mahlzeit ins Tagebuch".
Future<void> eatCombinedWithStockItem(
  WidgetTester tester,
  DirectDiaryEatApp app,
  String itemId,
  int grams,
  String otherItemId,
  int otherGrams,
) async {
  final items = await app.vorrat.readAll();
  final item = items.firstWhere((item) => item.id == itemId);
  final other = items.firstWhere((item) => item.id == otherItemId);
  InventoryItemEatRequest request(int amount) => InventoryItemEatRequest(
    inventoryAmount: amount,
    loggedAt: DateTime.now(),
    mealType: MealType.lunch,
  );
  final pick = (
    item: other,
    request: request(otherGrams),
    component: CalorieEntryBundleComponent(
      name: other.name,
      amountLabel: '$otherGrams g',
      totalKcal: 150,
      totalProtein: 8,
      totalCarbs: 15,
      totalFat: 6,
    ),
    searchResult: null,
  );
  _pending = (context, ref) async {
    await InventoryCombinedEatFlow.eat(
      context: context,
      ref: ref,
      item: item,
      request: request(grams),
      picks: [pick],
    );
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
}

/// The fixed moment [eatCombinedWithMissingItem] logs its meal at.
final directEatLoggedAt = DateTime(2026, 3, 4, 12);

/// Eats [item], which the Vorrat list does not show, together with the
/// found food [found] ("Kombinieren").
Future<void> eatCombinedWithMissingItem(
  WidgetTester tester,
  InventoryItem item,
  InventoryItem found,
) async {
  InventoryItemEatRequest request(int amount) => InventoryItemEatRequest(
    inventoryAmount: amount,
    loggedAt: directEatLoggedAt,
    mealType: MealType.lunch,
  );
  final pick = (
    item: found,
    request: request(50),
    component: CalorieEntryBundleComponent(
      name: found.name,
      amountLabel: '50 g',
      totalKcal: 150,
      totalProtein: 8,
      totalCarbs: 15,
      totalFat: 6,
    ),
    searchResult: eatNowResult(found, 50),
  );
  _pending = (context, ref) async {
    await InventoryCombinedEatFlow.eat(
      context: context,
      ref: ref,
      item: item,
      request: request(200),
      picks: [pick],
    );
  };
  await tester.tap(find.byKey(const Key('direct_eat_run')));
  await settleDirectEat(tester);
}
