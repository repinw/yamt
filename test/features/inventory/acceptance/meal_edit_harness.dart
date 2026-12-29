import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar_pages.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_vorlage.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_detail_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';
import '../../../helpers/system_back_test_utils.dart'
    show withKeyboardBackScope;
import 'acceptance_harness.dart';

export 'meal_edit_steps.dart';

/// Key of the button that opens the meal's detail page.
const mealEditOpenKey = Key('meal_edit_acceptance_open');

/// The kitchen the criteria K17 to K21 start from.
class MealEditApp {
  const new _({
    required this.vorrat,
    required this.meals,
    required this.container,
  });

  /// The providers of the app.
  final ProviderContainer container;

  /// The fake Vorrat.
  final FakeInventoryItemRepository vorrat;

  /// The fake meals.
  final FakePreparedMealRepository meals;

  /// The one meal.
  PreparedMeal get meal => meals.meals.single;

  /// How many grams of [itemId] the Vorrat holds.
  int stock(String itemId) =>
      vorrat.items.firstWhere((item) => item.id == itemId).currentAmount;
}

/// One row of the recipe, cooked from the Vorrat items in `from`.
typedef CookedRow = ({String name, int grams, List<String> from});

/// Cooks a meal of `portions` from the recipe `rows`, like the cooking
/// of a recipe does: each row takes its grams from the Vorrat; a row without
/// an item stays open. `netWeight` is the weighed final weight in grams.
/// `openRows` are further recipe rows left open, such as "Salz" (no amount)
/// or "2 Zwiebeln". Then opens the app with a button that opens the meal's
/// detail page.
Future<MealEditApp> pumpMealEdit(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required List<CookedRow> rows,
  int portions = 4,
  List<String> openRows = const [],
  int? netWeight,
  String? imageUrl,
  List<Override> overrides = const [],
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  ThemeData? theme,
}) {
  final now = acceptanceNow;
  final built = buildPreparedMealFromVorlage(
    currentItems: items,
    preparedMealId: 'meal-1',
    now: now,
    vorlage: PreparedMeal(
      id: 'vorlage',
      name: 'Pfannkuchen',
      totalPortions: 4,
      remainingPortions: 4,
      totalKcal: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      createdAt: now,
      updatedAt: now,
      components: const [],
    ),
    totalPortions: portions,
    foods: [
      for (final row in rows)
        (
          name: row.name,
          unit: unit,
          amount: row.grams.toDouble(),
          itemIds: row.from,
        ),
    ],
  );
  final cooked = built.preparedMeal;
  return pumpMealEditOf(
    tester,
    vorratItems: built.nextItems,
    meal: cooked.copyWith(
      recipeIngredients: [...cooked.recipeIngredients, ...openRows],
      pendingRecipeIngredients: [
        ...cooked.pendingRecipeIngredients,
        ...openRows,
      ],
      finalNetWeight: netWeight,
      imageUrl: imageUrl ?? cooked.imageUrl,
    ),
    overrides: overrides,
    theme: theme,
  );
}

/// Opens the app with the Vorrat [vorratItems] and the one ready-made [meal],
/// as pumpMealEdit does after it cooked a meal. For meals that came into
/// being another way than the cooking of a recipe.
Future<MealEditApp> pumpMealEditOf(
  WidgetTester tester, {
  required List<InventoryItem> vorratItems,
  required PreparedMeal meal,
  List<Override> overrides = const [],
  ThemeData? theme,
}) async {
  final now = acceptanceNow;
  final vorrat = FakeInventoryItemRepository(vorratItems);
  final meals = _StreamingMeals([meal]);
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      preparedMealRepositoryProvider.overrideWithValue(meals),
      mealStockRepositoryProvider.overrideWithValue(
        FakeMealStockRepository(items: vorrat, meals: meals),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        NoActivityEvents(),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      // A one-time migration of stored data waits for a known update status.
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => now),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(inventoryItemsProvider, (_, _) {})
    ..listen(preparedMealsProvider, (_, _) {})
    // The writers keep their undo state, as the app keeps them warm.
    ..listen(inventoryItemsControllerProvider, (_, _) {})
    ..listen(preparedMealsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      // As the app has it: the scope sits above the app, so the first system
      // back closes an open keyboard.
      child: withKeyboardBackScope(
        MaterialApp(
          // As in the app: the message goes when a page or a sheet opens.
          navigatorObservers: [AppSnackBarPages()],
          locale: const Locale('de'),
          theme: theme,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: mealEditOpenKey,
                  onPressed: () => PreparedMealDetailFlow.open(
                    context: context,
                    ref: ref,
                    meal: ref.read(preparedMealsProvider).requireValue.single,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await settle(tester);
  // The fake Firestore of the household answers in real time.
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settle(tester);
  addTearDown(() async {
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return MealEditApp._(vorrat: vorrat, meals: meals, container: container);
}

/// The fake meals, with a stream that reports every write like Firestore.
class _StreamingMeals extends FakePreparedMealRepository {
  new(List<PreparedMeal> meals) : super(meals: meals);

  final _changes = StreamController<List<PreparedMeal>>.broadcast();

  @override
  Stream<List<PreparedMeal>> watchAll() async* {
    yield List.of(meals);
    yield* _changes.stream;
  }

  @override
  Future<bool> save(PreparedMeal meal) async {
    final saved = await super.save(meal);
    _changes.add(List.of(meals));
    return saved;
  }

  @override
  Future<bool> delete(String mealId) async {
    final deleted = await super.delete(mealId);
    _changes.add(List.of(meals));
    return deleted;
  }
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// A Vorrat pack of [name] in grams.
InventoryItem flour(String id, int grams, {String name = 'Mehl'}) =>
    pack(id, grams, name: name);

/// A Vorrat item "Zwiebel" kept in pieces, [pieces] of 5 left, stored the
/// way the app stores pieces: thousandths (`amountScale` 1000).
InventoryItem onion(num pieces) => pack('zwiebel', 0, name: 'Zwiebel').copyWith(
  amountUnit: InventoryAmountUnit.piece,
  amountScale: inventoryPieceAmountScale,
  initialAmount: 5 * inventoryPieceAmountScale,
  currentAmount: (pieces * inventoryPieceAmountScale).round(),
  weight: '5 Stk',
);

/// Cooks a meal from the foods [foods] (units and fractions allowed) with the
/// builder that the cooking mode and the cookbook use for a finished meal
/// (`buildPreparedMealFromVorlage`), then opens the app.
Future<MealEditApp> pumpMealEditFromFoods(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required List<VorlageFood> foods,
  List<String> openRows = const [],
}) {
  final now = acceptanceNow;
  final built = buildPreparedMealFromVorlage(
    currentItems: items,
    preparedMealId: 'meal-1',
    now: now,
    vorlage: PreparedMeal(
      id: 'vorlage',
      name: 'Gulasch',
      totalPortions: 4,
      remainingPortions: 4,
      totalKcal: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      createdAt: now,
      updatedAt: now,
      components: const [],
    ),
    totalPortions: 4,
    foods: foods,
  );
  return pumpMealEditOf(
    tester,
    vorratItems: built.nextItems,
    meal: built.preparedMeal.copyWith(
      recipeIngredients: [...built.preparedMeal.recipeIngredients, ...openRows],
      pendingRecipeIngredients: [
        ...built.preparedMeal.pendingRecipeIngredients,
        ...openRows,
      ],
    ),
  );
}

/// Cooks a meal of [inputs] with the builder of "In Vorrat" in Kombinieren
/// and of the meal editor (`buildPreparedMealCreationResult`), then opens the
/// app.
Future<MealEditApp> pumpMealEditFromInputs(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required List<PreparedMealItemInput> inputs,
}) {
  final built = buildPreparedMealCreationResult(
    currentItems: items,
    preparedMealId: 'meal-1',
    now: acceptanceNow,
    name: 'Gulasch',
    imageAssetId: null,
    totalPortions: 4,
    inputs: inputs,
  );
  return pumpMealEditOf(
    tester,
    vorratItems: built.nextItems,
    meal: built.preparedMeal,
  );
}
