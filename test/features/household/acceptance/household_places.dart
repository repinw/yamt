import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_plan_demand_provider.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_open_count.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import 'offline_start_harness.dart';

// The places of the common setup of OS1 to OS10
// (lib/features/household/CRITERIA.md): what the Vorrat, the Kochbuch, the
// Einkaufsliste, the cart and the diary tag "Fehlt im Vorrat" are drawn from,
// over the real repositories of [OfflineStartWorld]. The diary's plans are
// private data and not part of the household, so they are faked.

final _now = DateTime(2026, 12, 10, 12);

CalorieEntry _skyrPlan(String id, double grams) => CalorieEntry.create(
  id: id,
  userId: me,
  name: 'Skyr',
  mealType: MealType.breakfast,
  consumedAmount: grams,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 60,
  per100Protein: 10,
  per100Carbs: 4,
  per100Fat: 0,
  sourceInventoryItemId: 'skyr',
  loggedAt: _now,
  createdAt: _now,
  updatedAt: _now,
);

/// What the app needs next to the household to show the places. Today has a
/// plan of 100 g "Skyr".
List<Override> placeOverrides() => [
  appVersionProvider.overrideWith((ref) async => '3.12.0'),
  appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
  clockProvider.overrideWithValue(() => _now),
  cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
  plannedEntryRepositoryProvider.overrideWithValue(
    FakePlannedEntryRepository(plans: [_skyrPlan('plan', 100)]),
  ),
];

/// Seeds the rest of the common setup.
extension SeedPlaces on OfflineStartWorld {
  /// Seeds "Skyr" and the meal "Linsensuppe" in the Vorrat, the recipe
  /// "Linsensuppe", and "Hafermilch" on the Einkaufsliste, on the server.
  Future<void> serverPlaces() async {
    await serverSkyr();
    final cipher = PayloadCipher(householdKey);
    final suppe = preparedMealTestData(id: 'linsensuppe', name: 'Linsensuppe');
    await FirestorePreparedMealRepository(
      household: (
        householdId: home,
        store: FirestorePreparedMealStore(
          firestore: phone.server,
          cipher: cipher,
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
    ).save(suppe);
    await FirestorePreparedMealTemplateRepository(
      household: (
        householdId: home,
        store: FirestorePreparedMealTemplateStore(
          firestore: phone.server,
          cipher: cipher,
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
    ).save(suppe);
    await ShoppingListRepository(
      firestore: phone.server,
      householdCipher: (householdId: home, key: householdKey, cipher: cipher),
    ).saveAll([
      const ShoppingListItem(
        id: 'hafermilch',
        name: 'Hafermilch',
        normalizedName: 'hafermilch',
        normalizedBrand: '',
        quantity: 1,
        estimatedUnitPrice: 0,
      ),
    ]);
  }
}

/// The places of a running app, all open.
class HouseholdPlaces {
  /// Opens the places of [_app].
  new(this._app) {
    for (final provider in <ProviderListenable<Object?>>[
      inventoryItemsProvider,
      preparedMealsProvider,
      preparedMealTemplatesProvider,
      shoppingListControllerProvider,
      openShoppingListCountProvider,
      openPlanDemandProvider,
    ]) {
      _app.container.listen(provider, (_, _) {});
    }
  }

  final OfflineStartApp _app;

  /// The foods of the Vorrat with their grams.
  Map<String, num> get foods => {
    for (final item
        in _app.container.read(inventoryItemsProvider).value ??
            const <InventoryItem>[])
      item.name: item.currentAmount,
  };

  /// Whether the Vorrat, the Kochbuch, the Einkaufsliste and the cart show
  /// nothing of the household.
  bool get showNoContent {
    final read = _app.container.read;
    return foods.isEmpty &&
        (read(preparedMealsProvider).value ?? const []).isEmpty &&
        (read(preparedMealTemplatesProvider).value ?? const []).isEmpty &&
        (read(shoppingListControllerProvider).value ?? const []).isEmpty &&
        (read(openShoppingListCountProvider).value ?? 0) == 0;
  }

  /// Whether every place shows the common setup, with [moreFoods] in the
  /// Vorrat too.
  bool shows({Map<String, num> moreFoods = const {}}) =>
      mismatch(moreFoods: moreFoods) == null;

  /// The first place that does not show the common setup, or null.
  String? mismatch({Map<String, num> moreFoods = const {}}) {
    final read = _app.container.read;
    final shown = <String, Object?>{
      'Vorrat foods': foods,
      'Vorrat meals': [
        for (final meal
            in read(preparedMealsProvider).value ?? const <PreparedMeal>[])
          meal.name,
      ],
      'Kochbuch': [
        for (final recipe
            in read(preparedMealTemplatesProvider).value ??
                const <PreparedMeal>[])
          recipe.name,
      ],
      'Einkaufsliste': [
        for (final item
            in read(shoppingListControllerProvider).value ??
                const <ShoppingListItem>[])
          item.name,
      ],
      'cart': read(openShoppingListCountProvider).value,
      'Fehlt im Vorrat': read(openPlanDemandProvider)
          .value
          ?.missingShareByPlanId
          .keys
          .toList(),
    };
    final expected = <String, Object?>{
      'Vorrat foods': {'Skyr': 300, ...moreFoods},
      'Vorrat meals': ['Linsensuppe'],
      'Kochbuch': ['Linsensuppe'],
      'Einkaufsliste': ['Hafermilch'],
      'cart': 1,
      'Fehlt im Vorrat': <String>[],
    };
    for (final place in expected.keys) {
      if (!equals(expected[place]).matches(shown[place], {})) {
        return '$place shows ${shown[place]}, not ${expected[place]}';
      }
    }
    return null;
  }
}
