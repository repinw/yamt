import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/keyboard_back_scope.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_flow.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_detail_flow.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_eat_flow.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/system_back_test_utils.dart'
    show withKeyboardBackScope;
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'eat_dock_handles.dart';

/// A fixed "now" for every acceptance test.
final acceptanceNow = DateTime(2026, 11, 25, 12);

const _openKey = Key('inventory_acceptance_open_item');
const _openMealKey = Key('inventory_acceptance_open_meal');

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// A pack of "Magerquark" of 500 g with [grams] left.
InventoryItem pack(String id, int grams, {String name = 'Magerquark'}) =>
    InventoryItem.create(
      id: id,
      name: name,
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      weight: '500 g',
      initialAmount: 500,
      currentAmount: grams,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 67,
        per100Fat: 0.2,
        per100Carbs: 4,
        per100Sugar: 4,
        per100Protein: 12,
        per100Salt: 0.1,
      ),
    );

/// The Vorrat commit store of the app, as a fake: it saves the entry in the
/// fake diary and takes each pending amount out of the item in the fake
/// Vorrat, like the real one does.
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

/// The cooked-meal commit store of the app, as a fake: it saves the entry in
/// the fake diary and takes the eaten portions out of the fake meal.
class _FakeMealStore implements PreparedMealCalorieEntryCommitStore {
  const new(this._meals, this._diary);

  final FakePreparedMealRepository _meals;
  final FakeCalorieLogRepository _diary;

  @override
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry}) =>
      commitEntryAndPreparedMeal(entry: entry);

  @override
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry}) async {
    final stored = _meals.meals.where(
      (meal) => meal.id == entry.bundleSourcePreparedMealId,
    );
    if (stored.isEmpty) return false;
    final portions = entry.bundleConsumedPortions ?? 0;
    if (!stored.first.allowsPortions(PreparedMealAction.eat, portions)) {
      return false;
    }
    await _meals.save(
      stored.first.withPortionsEaten(
        portions,
        at: entry.loggedAt,
        eatenAt: entry.loggedAt,
      ),
    );
    await _diary.saveEntry(entry);
    return true;
  }

  @override
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  }) async => const CalorieEntryDeleteResult.success(restoredToInventory: true);
}

/// What an acceptance test looks at after the app ran.
class VorratAcceptance {
  const new _({
    required this.vorrat,
    required this.shopping,
    required this.diary,
    required this.plans,
    required this.meals,
  });

  /// The fake Vorrat.
  final FakeInventoryItemRepository vorrat;

  /// The fake shopping list.
  final FakeShoppingListRepository shopping;

  /// The fake diary.
  final FakeCalorieLogRepository diary;

  /// The fake store of plans (not yet eaten).
  final FakePlannedEntryRepository plans;

  /// The fake cooked meals.
  final FakePreparedMealRepository meals;

  /// The entries on the shopping list that are open.
  Future<List<ShoppingListItem>> openShoppingEntries() async => [
    for (final item in await shopping.readAll())
      if (item.isOpen) item,
  ];
}

/// Opens a page with one button that opens the Vorrat item [openItemId] in
/// German, with only the data layer faked. [shoppingItems] are on the
/// shopping list before.
Future<VorratAcceptance> pumpVorrat(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required String openItemId,
  List<ShoppingListItem> shoppingItems = const [],
  List<Override> extraOverrides = const [],
  bool withRouter = false,
  DateTime? now,
  List<PreparedMeal> preparedMeals = const [],
  FakePreparedMealRepository? mealsStore,
  String? openMealId,
  List<CalorieEntry> existingPlans = const [],
  List<CalorieEntry> diaryEntries = const [],
  Locale locale = const Locale('de'),
}) async {
  final vorrat = FakeInventoryItemRepository(items);
  final shopping = FakeShoppingListRepository(initialItems: shoppingItems);
  final shelves = FakeShoppingShelfChoiceRepository();
  final diary = FakeCalorieLogRepository(initialEntries: [...diaryEntries]);
  final plans = FakePlannedEntryRepository(plans: [...existingPlans]);
  final meals = mealsStore ?? FakePreparedMealRepository(meals: preparedMeals);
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
        _FakeCommitStore(vorrat, diary),
      ),
      preparedMealCalorieEntryCommitStoreProvider.overrideWithValue(
        _FakeMealStore(meals, diary),
      ),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      preparedMealRepositoryProvider.overrideWithValue(meals),
      mealStockRepositoryProvider.overrideWithValue(
        FakeMealStockRepository(items: vorrat, meals: meals),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => now ?? acceptanceNow),
      ...extraOverrides,
    ],
  );
  addTearDown(container.dispose);
  addTearDown(diary.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  // The app keeps the Vorrat warm, so its writes outlive a tap.
  container
    ..listen(inventoryItemsControllerProvider, (_, _) {})
    ..listen(preparedMealsControllerProvider, (_, _) {});
  final home = Consumer(
    builder: (context, ref, _) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              key: _openKey,
              onPressed: () => InventoryItemHubFlow.open(
                context: context,
                ref: ref,
                item: items.firstWhere((item) => item.id == openItemId),
              ),
              child: const Text('open'),
            ),
            FilledButton(
              key: _openMealKey,
              onPressed: () => PreparedMealEatFlow.eat(
                context: context,
                meal: preparedMeals.firstWhere((meal) => meal.id == openMealId),
                actions: PreparedMealDetailFlow.actions(context, ref),
              ),
              child: const Text('open meal'),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: withRouter
          ? MaterialApp.router(
              theme: AppTheme.light(),
              locale: locale,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (_, child) => KeyboardBackScope(child: child!),
              routerConfig: GoRouter(
                routes: [
                  GoRoute(path: '/', builder: (_, _) => home),
                  GoRoute(
                    path: AppRoutes.homeProductSearchHub,
                    builder: (_, _) => const Scaffold(
                      body: Text('acceptance_product_search_hub'),
                    ),
                  ),
                ],
              ),
            )
          : withKeyboardBackScope(
              MaterialApp(
                theme: AppTheme.light(),
                locale: locale,
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: home,
              ),
            ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return VorratAcceptance._(
    vorrat: vorrat,
    shopping: shopping,
    diary: diary,
    plans: plans,
    meals: meals,
  );
}

/// Lets the asynchronous streams and the animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Opens the eat page of the Vorrat item and sets [grams] (planning tests).
Future<void> openEatPage(WidgetTester tester, {int? grams}) async {
  await tester.tap(find.byKey(_openKey));
  await settle(tester);
  if (grams != null) {
    await dockEnterAmount(tester, '$grams');
    await settle(tester);
  }
}

/// Opens the eat page of the cooked meal (planning tests).
Future<void> openMealEatPage(WidgetTester tester) async {
  await tester.tap(find.byKey(_openMealKey));
  await settle(tester);
}

/// Opens the item, picks [grams] to eat and taps "Ins Tagebuch".
Future<void> eatGrams(WidgetTester tester, int grams) async {
  await tester.tap(find.byKey(_openKey));
  await settle(tester);
  expectDock(tester);
  await dockEnterAmount(tester, '$grams');
  await settle(tester);
  final diaryButton = find.byKey(eatDockMainButtonKey);
  expect(diaryButton, findsOneWidget, reason: 'the eat page has its button');
  await tester.ensureVisible(diaryButton);
  await tester.tap(diaryButton);
  await settle(tester);
}

/// A text with the words [expected], whatever its letter case.
Finder textWords(String expected) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? '').toLowerCase() == expected.toLowerCase(),
  description: 'text "$expected" (any case)',
);

/// The question after eating (K1).
Finder get lowStockQuestion =>
    textWords('Vorrat ist bald leer, auf Einkaufsliste setzen?');

/// The button that puts the food on the list.
Finder get onTheListButton => textWords('Auf die Liste');

/// The button that does not.
Finder get notNowButton => textWords('Nicht jetzt');
