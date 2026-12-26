// Shared setup of the acceptance tests of K153 (lib/features/inventory/
// CRITERIA.md): the real providers on a fake Firestore of one household, so
// the tests do not depend on how the meal services write. They read the
// results back through the repositories. A meal change commits one batch in
// the background and fake_cloud_firestore applies it over several async
// steps, so each read waits for the event queue first.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_cooking_service.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/food_estimate_level_change.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

/// The id of "Linsen-Dal" in the Vorrat.
const dalId = 'linsen-dal';

/// The id of "Karotten" in the Vorrat.
const karottenId = 'karotten';

/// The id of a food added only for a meal in the pot.
const extraId = 'extra';

/// The estimate of "Linsen-Dal" at "normal": 120 kcal per 100 g, with every
/// other nutrient set, so that a lost nutrient shows. At "reichhaltig" the
/// estimate gives 160 kcal per 100 g (K153).
const _estimate = FoodEstimate(
  name: 'Linsen-Dal',
  portionGrams: 250,
  kcalLean: 225,
  kcalRich: 400,
  per100: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 120,
    per100Protein: 9,
    per100Carbs: 15,
    per100Fat: 6,
    per100Salt: 0.6,
    per100SaturatedFat: 1.2,
    per100PolyunsaturatedFat: 0.9,
    per100Sugar: 3,
    per100Fiber: 6,
  ),
  ingredients: [
    FoodEstimateIngredient(name: 'Linsen', grams: 200, kcal: 250),
    FoodEstimateIngredient(name: 'Öl', grams: 50, kcal: 50),
  ],
);

const _karottenNutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 40,
  per100Protein: 1,
  per100Carbs: 8,
  per100Fat: 0.2,
);

InventoryItem _pack({
  required String id,
  required String name,
  required GlobalFoodNutrition nutrition,
  int grams = 500,
}) => InventoryItem.create(
  id: id,
  name: name,
  entryDate: DateTime.utc(2026, 12, 20),
  storeName: 'Aldi',
  quantity: 1,
  initialAmount: grams,
  currentAmount: grams,
  amountUnit: InventoryAmountUnit.gram,
  nutrition: nutrition,
);

/// "Linsen-Dal" as the AI estimate at "normal" with [grams] in the Vorrat.
InventoryItem linsenDalAtNormal({int grams = 500}) {
  final item = _pack(
    id: dalId,
    name: 'Linsen-Dal',
    nutrition: _estimate.per100At(FoodEstimateLevel.normal),
    grams: grams,
  );
  return item.copyWith(
    aiEstimated: true,
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: _estimate,
        level: FoodEstimateLevel.normal,
        description: 'Linsen-Dal mit Öl',
      ),
    ),
  );
}

/// "Linsen-Dal" as the real change to "reichhaltig" makes it.
InventoryItem linsenDalAtRich({int grams = 500}) =>
    linsenDalAtNormal(grams: grams)
        .withFoodEstimateLevel(FoodEstimateLevel.rich);

/// The real stock repository that lets the fake Firestore finish the batch
/// before the mutation returns, as a pump after each mutation does.
class _SettledMealStock extends MealStockRepository {
  new({required super.scope});

  @override
  Future<void> saveStockChange({
    required List<InventoryItem> items,
    required List<String> deletedItemIds,
    required List<PreparedMeal> meals,
    required List<String> deletedMealIds,
    required List<InventoryActivityEvent> events,
  }) async {
    await super.saveStockChange(
      items: items,
      deletedItemIds: deletedItemIds,
      meals: meals,
      deletedMealIds: deletedMealIds,
      events: events,
    );
    await pumpEventQueue();
  }
}

/// What the Vorrat holds and the meal says after one scenario step.
class MealStage {
  /// Creates the stage.
  new _(this.container);

  /// The providers of the app over the fake Firestore.
  final ProviderContainer container;

  /// The meal services.
  PreparedMealMutationService get mutations =>
      container.read(preparedMealMutationServiceProvider);

  /// The cooking service of the pot.
  PreparedMealCookingService get cooking =>
      container.read(preparedMealCookingServiceProvider);

  InventoryItemRepository get _items =>
      container.read(inventoryItemRepositoryProvider);

  PreparedMealRepository get _meals =>
      container.read(preparedMealRepositoryProvider);

  /// Opens a household with "Linsen-Dal" (500 g, "normal") and "Karotten"
  /// (500 g) in the Vorrat.
  static Future<MealStage> open() async {
    final firestore = FakeFirebaseFirestore();
    final cipher = PayloadCipher(await PayloadCipher.newDataKey());
    final container = ProviderContainer(
      overrides: [
        householdDataScopeProvider.overrideWithValue((
          householdId: 'household-1',
          firestore: firestore,
          cipher: cipher,
        )),
        inventoryActivityActorProvider.overrideWithValue(null),
        mealStockRepositoryProvider.overrideWith(
          (ref) =>
              _SettledMealStock(scope: ref.watch(householdDataScopeProvider)),
        ),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 26, 12)),
      ],
    );
    addTearDown(container.dispose);
    final stage = MealStage._(container);
    await stage._items.save(linsenDalAtNormal());
    await stage._items.save(
      _pack(id: karottenId, name: 'Karotten', nutrition: _karottenNutrition),
    );
    return stage;
  }

  /// Cooks "Linsensuppe": 4 portions from 200 g "Linsen-Dal" and 100 g
  /// "Karotten". With [inPot] the meal is still in the pot; [extra] adds a
  /// food that came to the Vorrat only for this meal.
  Future<PreparedMeal> cook({bool inPot = false, bool extra = false}) async {
    if (extra) {
      await _items.save(
        _pack(
          id: extraId,
          name: 'Zimt',
          nutrition: _karottenNutrition,
          grams: 50,
        ),
      );
    }
    final result = await mutations.createPreparedMeal(
      name: 'Linsensuppe',
      totalPortions: 4,
      startInPot: inPot,
      items: [
        const PreparedMealItemInput(itemId: dalId, usedAmount: 200),
        const PreparedMealItemInput(itemId: karottenId, usedAmount: 100),
        if (extra)
          const PreparedMealItemInput(
            itemId: extraId,
            usedAmount: 10,
            addedForMeal: true,
          ),
      ],
    );
    expect(result.isSuccess, isTrue, reason: 'the meal is cooked');
    await pumpEventQueue();
    return (await meal())!;
  }

  /// Changes "Linsen-Dal" from "normal" to "reichhaltig" with the real
  /// change, stored in the Vorrat, as its eat page does.
  Future<void> changeDalToRich() async {
    final dal = await item(dalId);
    await _items.save(dal!.withFoodEstimateLevel(FoodEstimateLevel.rich));
    await pumpEventQueue();
  }

  /// Eats [portions] portions of the meal.
  Future<void> eat(num portions) async {
    final current = (await meal())!;
    await _meals.save(
      current.withPortionsEaten(
        portions,
        at: DateTime.utc(2026, 12, 26, 13),
        eatenAt: DateTime.utc(2026, 12, 26, 13),
      ),
    );
  }

  /// Takes the whole stock of [id] out of the Vorrat.
  Future<void> takeOutOfVorrat(String id) async {
    expect(await _items.delete(id), isTrue);
  }

  /// The Vorrat item [id] as stored, or null.
  Future<InventoryItem?> item(String id) async {
    await pumpEventQueue();
    for (final item in await _items.readAll()) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// The meal "Linsensuppe" as stored, or null when it is gone.
  Future<PreparedMeal?> meal() async {
    await pumpEventQueue();
    final meals = await _meals.readAll();
    return meals.isEmpty ? null : meals.single;
  }

  /// The food of the meal that comes from [id], or null.
  Future<PreparedMealComponent?> component(String id) async {
    final meal = await this.meal();
    if (meal == null) return null;
    for (final component in meal.components) {
      if (component.inventoryItemId == id) return component;
    }
    return null;
  }
}

/// Expects that [item] is "Linsen-Dal" as the Vorrat holds it after the
/// change to "reichhaltig": [grams] in stock, every nutrient and the choice
/// of the real change.
void expectDalAtRich(InventoryItem? item, int grams) {
  expect(item, isNotNull, reason: 'Linsen-Dal is in the Vorrat');
  final rich = linsenDalAtRich();
  expect(item!.currentAmount, grams);
  expect(item.productSnapshot.aiEstimate?.level, FoodEstimateLevel.rich);
  expect(item.productSnapshot.aiEstimate, rich.productSnapshot.aiEstimate);
  // All nutrients, as the real change gives them.
  expect(item.nutrition, rich.nutrition);
  expect(item.nutrition!.per100Kcal, closeTo(160, 1e-9));
}

/// Expects that [item] is "Linsen-Dal" with the values that the meal holds
/// (the AI estimate at "normal").
void expectDalAtNormal(InventoryItem? item, int grams) {
  expect(item, isNotNull, reason: 'Linsen-Dal is in the Vorrat');
  final normal = linsenDalAtNormal();
  expect(item!.currentAmount, grams);
  expect(item.productSnapshot.aiEstimate?.level, FoodEstimateLevel.normal);
  expect(item.productSnapshot.aiEstimate, normal.productSnapshot.aiEstimate);
  expect(item.nutrition, normal.nutrition);
  expect(item.nutrition!.per100Kcal, closeTo(120, 1e-9));
}

/// Expects that the meal counts [grams] of "Linsen-Dal" at the values of
/// "normal" (120 kcal per 100 g), also in the food it keeps of the Vorrat
/// item.
void expectMealCountsDalAtNormal(PreparedMealComponent? food, int grams) {
  expect(food, isNotNull, reason: 'the meal keeps Linsen-Dal');
  final per100 = linsenDalAtNormal().nutrition!;
  final factor = grams / 100;
  expect(food!.usedAmount, grams);
  expect(food.totalKcal, closeTo(per100.per100Kcal! * factor, 1e-9));
  expect(food.totalProtein, closeTo(per100.per100Protein! * factor, 1e-9));
  expect(food.totalCarbs, closeTo(per100.per100Carbs! * factor, 1e-9));
  expect(food.totalFat, closeTo(per100.per100Fat! * factor, 1e-9));
  expect(food.sourceItemSnapshot.nutrition, per100);
}
