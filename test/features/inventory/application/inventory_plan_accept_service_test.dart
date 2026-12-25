import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/application/inventory_calorie_bridge_flow.dart';
import 'package:yamt/features/inventory/application/inventory_eat_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_entry_delete_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_application.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_exceptions.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

import '../../calories/support/fake_planned_entry_repository.dart';

class _MockEatService extends Mock implements InventoryEatService;

class _MockQuickEat extends Mock implements InventoryQuickEatApplication;

class _MockDeleteService extends Mock implements InventoryEntryDeleteService;

class _MockTemplates extends Mock implements PreparedMealTemplateRepository;

final _planDay = DateTime(2026, 10, 6, 8);

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 400,
  per100Protein: 10,
  per100Carbs: 60,
  per100Fat: 12,
);

InventoryItem _oats({
  required String id,
  int currentAmount = 500,
  DateTime? entryDate,
}) => InventoryItem.create(
  id: id,
  name: 'Oats',
  brand: 'Kölln',
  nutrition: _nutrition,
  entryDate: entryDate ?? DateTime(2026, 9),
  storeName: 'Rewe',
  quantity: 1,
  initialAmount: 500,
  currentAmount: currentAmount,
  amountUnit: InventoryAmountUnit.gram,
);

CalorieEntry _itemPlan({String itemId = 'oats-1', int? amount = 60}) =>
    CalorieEntry.create(
      id: 'plan-1',
      userId: 'user-1',
      name: 'Oats',
      brand: 'Kölln',
      mealType: MealType.breakfast,
      consumedAmount: 60,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 400,
      per100Protein: 10,
      per100Carbs: 60,
      per100Fat: 12,
      sourceInventoryItemId: itemId,
      sourceInventoryAmountToRestore: amount,
      loggedAt: _planDay,
      createdAt: _planDay,
      updatedAt: _planDay,
    );

PreparedMeal _meal({num remaining = 2}) => PreparedMeal(
  id: 'meal-1',
  name: 'Chili',
  totalPortions: 4,
  remainingPortions: remaining,
  totalKcal: 2000,
  totalProtein: 100,
  totalCarbs: 200,
  totalFat: 80,
  createdAt: DateTime(2026, 10, 5),
  updatedAt: DateTime(2026, 10, 5),
  components: const <PreparedMealComponent>[],
);

CalorieEntry _mealPlan() => CalorieEntry.bundle(
  id: 'plan-2',
  userId: '',
  name: 'Chili',
  mealType: MealType.dinner,
  totalKcal: 500,
  totalProtein: 25,
  totalCarbs: 50,
  totalFat: 20,
  bundleSourcePreparedMealId: 'meal-1',
  bundleConsumedPortions: 1,
  bundleTotalPortions: 4,
  bundleComponents: const [],
  loggedAt: _planDay,
  createdAt: _planDay,
  updatedAt: _planDay,
);

/// A recipe of two portions with 200 g oats.
PreparedMeal _recipe({Map<String, List<String>> assignments = const {}}) =>
    PreparedMeal(
      id: 'recipe-1',
      name: 'Porridge',
      totalPortions: 2,
      remainingPortions: 2,
      totalKcal: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      createdAt: DateTime(2026, 10, 5),
      updatedAt: DateTime(2026, 10, 5),
      components: const <PreparedMealComponent>[],
      recipeIngredients: const ['200 g Oats'],
      recipeIngredientAssignments: assignments,
    );

/// [_recipe] with the AI's estimate of 450 kcal per portion, made for its
/// lines and two portions.
PreparedMeal _estimatedRecipe({
  Map<String, List<String>> assignments = const {},
  List<String> lines = const ['200 g Oats'],
}) => _recipe(assignments: assignments).copyWith(
  recipeEstimate: RecipeEstimate(
    kcal: 450,
    protein: 20,
    carbs: 60,
    fat: 10,
    portions: 2,
    linesKey: recipeLinesKey(lines),
    createdAt: DateTime(2026, 10, 6),
  ),
);

/// A plan of one of four portions of [_recipe] that counts its estimate.
CalorieEntry _recipeEstimatePlan() => _recipeReminder().copyWith(
  nutritionPending: false,
  nutritionEstimated: true,
  totalKcal: 450,
);

/// A reminder of one of four portions of [_recipe].
CalorieEntry _recipeReminder() => _mealPlan().copyWith(
  bundleSourcePreparedMealId: null,
  bundleSourceTemplateId: 'recipe-1',
  nutritionPending: true,
  totalKcal: 0,
);

void main() {
  late FakePlannedEntryRepository plans;
  late _MockTemplates templates;
  late _MockEatService eatService;
  late _MockQuickEat quickEat;
  late _MockDeleteService deleter;
  late List<CalorieEntry> saved;
  late InventoryPlanAcceptService service;

  setUpAll(() {
    registerFallbackValue(_oats(id: 'fallback'));
    registerFallbackValue(_itemPlan());
    registerFallbackValue(
      InventoryItemEatRequest(
        inventoryAmount: 1,
        loggedAt: _planDay,
        mealType: MealType.snack,
      ),
    );
    registerFallbackValue(_meal());
    registerFallbackValue(MealType.snack);
  });

  setUp(() {
    eatService = _MockEatService();
    quickEat = _MockQuickEat();
    deleter = _MockDeleteService();
    templates = _MockTemplates();
    saved = [];
    final container = ProviderContainer(
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(
          plans = FakePlannedEntryRepository(plans: [_itemPlan(), _mealPlan()]),
        ),
        inventoryEatServiceProvider.overrideWithValue(eatService),
        inventoryQuickEatApplicationProvider.overrideWithValue(quickEat),
        inventoryEntryDeleteServiceProvider.overrideWithValue(deleter),
        preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
        calorieEntrySaverProvider.overrideWithValue((
          entry, {
          scannedSourceRef,
          persistEntry,
        }) async {
          saved.add(entry);
          return true;
        }),
      ],
    );
    addTearDown(container.dispose);
    service = container.read(inventoryPlanAcceptServiceProvider);
  });

  /// The eat service logs what is asked, or only [taken] of it when the
  /// stock runs low.
  void logsWithStock({int? taken}) {
    when(
      () => eatService.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    ).thenAnswer((invocation) async {
      final request =
          invocation.namedArguments[#request] as InventoryItemEatRequest;
      return InventoryEatLogged(
        _itemPlan().copyWith(id: 'entry-1'),
        takenAmount: taken ?? request.inventoryAmount,
      );
    });
  }

  test('eats an item plan from the opened pack and drops the plan', () async {
    logsWithStock();
    final opened = _oats(id: 'oats-2', currentAmount: 300);

    final result = await service.accept(
      _itemPlan(),
      items: [
        _oats(id: 'oats-1', entryDate: DateTime(2026, 8)),
        opened,
      ],
      meals: const [],
    );

    expect(result.entry.id, 'entry-1');
    expect(result.missedStock, isFalse);
    expect(plans.plans.map((plan) => plan.id), ['plan-2']);
    final request =
        verify(
              () => eatService.eat(
                item: opened,
                request: captureAny(named: 'request'),
              ),
            ).captured.single
            as InventoryItemEatRequest;
    expect(request.inventoryAmount, 60);
    expect(request.loggedAt, _planDay);
    expect(request.mealType, MealType.breakfast);
    expect(request.isPlan, isFalse);
  });

  test('logs without stock when the Vorrat has the food no more', () async {
    final result = await service.accept(
      _itemPlan(),
      items: [_oats(id: 'other', currentAmount: 0)],
      meals: const [],
    );

    expect(result.missedStock, isTrue);
    expect(saved.single.sourceInventoryItemId, isNull);
    expect(saved.single.sourceInventoryAmountToRestore, isNull);
    expect(plans.plans.map((plan) => plan.id), ['plan-2']);
    verifyNever(
      () => eatService.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    );
  });

  test('an older plan without its amount takes the eaten grams', () async {
    logsWithStock();

    await service.accept(
      _itemPlan(amount: null),
      items: [_oats(id: 'oats-1')],
      meals: const [],
    );

    final request =
        verify(
              () => eatService.eat(
                item: any(named: 'item'),
                request: captureAny(named: 'request'),
              ),
            ).captured.single
            as InventoryItemEatRequest;
    expect(request.inventoryAmount, 60);
  });

  test('eats a meal plan from the meal portions', () async {
    final meal = _meal();
    when(
      () => quickEat.consumePreparedMeal(
        meal: any(named: 'meal'),
        consumedPortions: any(named: 'consumedPortions'),
        mealType: any(named: 'mealType'),
        loggedDay: any(named: 'loggedDay'),
      ),
    ).thenAnswer((_) async => (entry: _mealPlan(), isPlan: false));

    final result = await service.accept(
      _mealPlan(),
      items: const [],
      meals: [meal],
    );

    expect(result.missedStock, isFalse);
    verify(
      () => quickEat.consumePreparedMeal(
        meal: meal,
        consumedPortions: 1,
        mealType: MealType.dinner,
        loggedDay: _planDay,
      ),
    ).called(1);
  });

  test('an eaten up meal logs the plan without portions', () async {
    final result = await service.accept(
      _mealPlan(),
      items: const [],
      meals: [_meal(remaining: 0)],
    );

    expect(result.missedStock, isTrue);
    expect(saved.single.bundleSourcePreparedMealId, isNull);
  });

  group('the values of a cooked meal plan', () {
    const details = CalorieNutrientDetails(
      per100SaturatedFat: 0.7,
      per100Sugar: 4.5,
      per100Fiber: 5,
      per100Salt: 0.1,
      atLeast: {Nutrient.fiber},
    );
    final valued = _mealPlan().copyWith(nutrientDetails: details);

    void expectKept(CalorieEntry entry) {
      final kept = entry.nutrientDetails!;
      expect(kept.per100SaturatedFat, 0.7);
      expect(kept.per100Sugar, 4.5);
      expect(kept.per100Fiber, 5);
      expect(kept.per100Salt, 0.1);
      expect(kept.atLeast, {Nutrient.fiber});
    }

    test('stay with the entry when the meal is gone', () async {
      final result = await service.accept(
        valued,
        items: const [],
        meals: const [],
      );

      expectKept(result.entry);
      expectKept(saved.single);
    });

    test('stay with the entry when the meal has no portions left', () async {
      final result = await service.accept(
        valued,
        items: const [],
        meals: [_meal(remaining: 0)],
      );

      expectKept(result.entry);
    });

    test('undo brings the plan back with them', () async {
      final entry = valued.copyWith(id: 'entry-1');
      when(() => deleter.delete(entry, restoreToInventory: true)).thenAnswer(
        (_) async =>
            const CalorieEntryDeleteResult.success(restoredToInventory: true),
      );
      await plans.deletePlannedEntry('plan-2');

      await service.undo(entry, valued);

      expectKept(plans.plans.singleWhere((plan) => plan.id == 'plan-2'));
    });
  });

  test('a meal with open rows logs the plan without portions', () async {
    final result = await service.accept(
      _mealPlan(),
      items: const [],
      meals: [
        _meal().copyWith(pendingRecipeIngredients: ['Salz']),
      ],
    );

    expect(result.missedStock, isTrue);
    expect(saved.single.bundleSourcePreparedMealId, isNull);
  });

  test('a reminder waits until its meal has no open row', () async {
    await expectLater(
      service.accept(
        _mealPlan().copyWith(nutritionPending: true, totalKcal: 0),
        items: const [],
        meals: [
          _meal().copyWith(pendingRecipeIngredients: ['Salz']),
        ],
      ),
      throwsA(isA<PlanNutritionPendingException>()),
    );
    // No entry without kcal; the plan stays.
    expect(saved, isEmpty);
    expect(plans.plans.map((plan) => plan.id), contains('plan-2'));
  });

  test('a reminder of a meal filled elsewhere takes its values without '
      'portions left', () async {
    final result = await service.accept(
      _mealPlan().copyWith(nutritionPending: true, totalKcal: 0),
      items: const [],
      meals: [_meal(remaining: 0)],
    );

    expect(result.missedStock, isTrue);
    final entry = saved.single;
    // 1 of 4 portions of 2,000 kcal.
    expect(entry.totalKcal, 500);
    expect(entry.nutritionPending, isFalse);
    expect(entry.bundleSourcePreparedMealId, isNull);
  });

  test('a reminder of a meal that is gone cannot be eaten', () async {
    await expectLater(
      service.accept(
        _mealPlan().copyWith(nutritionPending: true, totalKcal: 0),
        items: const [],
        meals: const [],
      ),
      throwsA(isA<PlanSourceGoneException>()),
    );
    expect(saved, isEmpty);
  });

  test('a recipe reminder takes the values of its matched recipe without '
      'stock', () async {
    when(() => templates.readAll()).thenAnswer(
      (_) async => [
        _recipe(
          assignments: const {
            '200 g Oats': ['oats-1'],
          },
        ),
      ],
    );

    final result = await service.accept(
      _recipeReminder(),
      items: [_oats(id: 'oats-1')],
      meals: const [],
    );

    expect(result.missedStock, isFalse);
    final entry = saved.single;
    // 400 g oats for four portions, one of them: 100 g at 400 kcal.
    expect(entry.totalKcal, closeTo(400, 0.01));
    expect(entry.nutritionPending, isFalse);
    expect(entry.bundleSourceTemplateId, 'recipe-1');
    expect(entry.loggedAt, _planDay);
    verifyNever(
      () => eatService.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    );
  });

  test('a recipe reminder takes the best match of an ingredient without a '
      'saved item and its planned portions', () async {
    when(() => templates.readAll()).thenAnswer((_) async => [_recipe()]);

    await service.accept(
      _recipeReminder().copyWith(bundleConsumedPortions: 2),
      items: [_oats(id: 'oats-2', currentAmount: 100)],
      meals: const [],
    );

    // Two of four portions of 400 g oats, though the pack holds 100 g.
    expect(saved.single.totalKcal, closeTo(800, 0.01));
  });

  test('a recipe reminder waits while an ingredient has no item', () async {
    when(() => templates.readAll()).thenAnswer((_) async => [_recipe()]);

    await expectLater(
      service.accept(_recipeReminder(), items: const [], meals: const []),
      throwsA(isA<PlanNutritionPendingException>()),
    );
    expect(saved, isEmpty);
    expect(plans.plans.map((plan) => plan.id), contains('plan-2'));
  });

  test('a recipe reminder takes the recipe estimate while an ingredient '
      'has no item', () async {
    when(() => templates.readAll())
        .thenAnswer((_) async => [_estimatedRecipe()]);

    final result = await service.accept(
      _recipeReminder(),
      items: const [],
      meals: const [],
    );

    expect(result.missedStock, isFalse);
    final entry = saved.single;
    expect(entry.totalKcal, 450);
    expect(entry.nutritionPending, isFalse);
    expect(entry.nutritionEstimated, isTrue);
    expect(entry.bundleSourceTemplateId, 'recipe-1');
    verifyNever(
      () => eatService.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    );
  });

  test('an estimated plan takes the Vorrat values once its ingredients have '
      'items', () async {
    when(() => templates.readAll()).thenAnswer(
      (_) async => [
        _estimatedRecipe(
          assignments: const {
            '200 g Oats': ['oats-1'],
          },
        ),
      ],
    );

    await service.accept(
      _recipeEstimatePlan(),
      items: [_oats(id: 'oats-1')],
      meals: const [],
    );

    final entry = saved.single;
    // 400 g oats for four portions, one of them: 100 g at 400 kcal.
    expect(entry.totalKcal, closeTo(400, 0.01));
    expect(entry.nutritionEstimated, isFalse);
    expect(entry.nutritionPending, isFalse);
  });

  test('an estimated plan keeps its own values while the estimate no longer '
      'fits and no item counts', () async {
    when(() => templates.readAll()).thenAnswer(
      (_) async => [
        _estimatedRecipe(lines: const ['300 g Oats']),
      ],
    );

    await service.accept(
      _recipeEstimatePlan(),
      items: const [],
      meals: const [],
    );

    final entry = saved.single;
    expect(entry.totalKcal, 450);
    expect(entry.nutritionEstimated, isTrue);
    expect(entry.nutritionPending, isFalse);
    expect(entry.bundleSourceTemplateId, 'recipe-1');
  });

  test('an estimated plan keeps its own values while the estimate no longer '
      'fits and its items give no kcal', () async {
    when(() => templates.readAll()).thenAnswer(
      // The line names no amount, so its item takes nothing.
      (_) async => [
        _estimatedRecipe().copyWith(recipeIngredients: const ['Oats']),
      ],
    );

    await service.accept(
      _recipeEstimatePlan(),
      items: [_oats(id: 'oats-1')],
      meals: const [],
    );

    final entry = saved.single;
    expect(entry.totalKcal, 450);
    expect(entry.nutritionEstimated, isTrue);
    expect(entry.nutritionPending, isFalse);
  });

  test('an estimated plan of a removed recipe keeps its own values', () async {
    when(() => templates.readAll()).thenAnswer((_) async => const []);

    await service.accept(
      _recipeEstimatePlan(),
      items: const [],
      meals: const [],
    );

    final entry = saved.single;
    expect(entry.totalKcal, 450);
    expect(entry.nutritionEstimated, isTrue);
  });

  test('an estimated plan of a recipe with nothing to eat keeps its own '
      'values', () async {
    when(() => templates.readAll()).thenAnswer(
      (_) async => [
        _recipe().copyWith(ignoredRecipeIngredients: const ['200 g Oats']),
      ],
    );

    await service.accept(
      _recipeEstimatePlan(),
      items: const [],
      meals: const [],
    );

    final entry = saved.single;
    expect(entry.totalKcal, 450);
    expect(entry.nutritionEstimated, isTrue);
  });

  test('a reminder of a recipe with nothing to eat cannot be eaten', () async {
    when(() => templates.readAll()).thenAnswer(
      (_) async => [
        _recipe().copyWith(ignoredRecipeIngredients: const ['200 g Oats']),
      ],
    );

    await expectLater(
      service.accept(_recipeReminder(), items: const [], meals: const []),
      throwsA(isA<PlanAcceptFailedException>()),
    );
    expect(saved, isEmpty);
  });

  test('a reminder of a removed recipe cannot be eaten', () async {
    when(() => templates.readAll()).thenAnswer((_) async => const []);

    await expectLater(
      service.accept(_recipeReminder(), items: const [], meals: const []),
      throwsA(isA<PlanSourceGoneException>()),
    );
    expect(saved, isEmpty);
  });

  test('a failed eat keeps the plan', () async {
    when(
      () => eatService.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    ).thenAnswer(
      (_) async => const InventoryEatFailed(InventoryEatFailure.notSaved),
    );

    await expectLater(
      service.accept(
        _itemPlan(),
        items: [_oats(id: 'oats-1')],
        meals: const [],
      ),
      throwsA(isA<PlanAcceptFailedException>()),
    );

    expect(plans.plans.map((plan) => plan.id), contains('plan-1'));
  });

  test('a pack that has no stock left when it is eaten logs without stock '
      'and says so', () async {
    when(
      () => eatService.eat(
        item: any(named: 'item'),
        request: any(named: 'request'),
      ),
    ).thenAnswer(
      (_) async => const InventoryEatFailed(InventoryEatFailure.noStock),
    );

    final result = await service.accept(
      _itemPlan(),
      items: [_oats(id: 'oats-1')],
      meals: const [],
    );

    expect(result.missedStock, isTrue);
    expect(saved.single.sourceInventoryItemId, isNull);
    expect(saved.single.sourceInventoryAmountToRestore, isNull);
    expect(plans.plans.map((plan) => plan.id), ['plan-2']);
  });

  test(
    'an eat that needs the editor is cancelled and keeps the plan',
    () async {
      var cancelled = 0;
      final oats = _oats(id: 'oats-1');
      final request = InventoryItemEatRequest(
        inventoryAmount: 60,
        loggedAt: _planDay,
        mealType: MealType.breakfast,
      );
      when(
        () => eatService.eat(
          item: any(named: 'item'),
          request: any(named: 'request'),
        ),
      ).thenAnswer(
        (_) async => InventoryEatNeedsEditor(
          profile: InventoryCalorieBridgeFlow.buildProfileFromInventoryItem(
            oats,
          )!,
          inventoryContext: InventoryCalorieBridgeFlow.buildInventoryContext(
            item: oats,
            request: request,
          ),
          confirm: (_) => throw UnimplementedError(),
          cancel: () async => cancelled++,
        ),
      );

      await expectLater(
        service.accept(
          _itemPlan(),
          items: [_oats(id: 'oats-1')],
          meals: const [],
        ),
        throwsA(isA<PlanAcceptFailedException>()),
      );

      expect(cancelled, 1);
      expect(plans.plans.map((plan) => plan.id), contains('plan-1'));
    },
  );

  test(
    'undo deletes the entry with its stock and brings the plan back',
    () async {
      final entry = _itemPlan().copyWith(id: 'entry-1');
      when(() => deleter.delete(entry, restoreToInventory: true)).thenAnswer(
        (_) async =>
            const CalorieEntryDeleteResult.success(restoredToInventory: true),
      );
      await plans.deletePlannedEntry('plan-1');

      await service.undo(entry, _itemPlan());
      expect(plans.plans.map((plan) => plan.id), contains('plan-1'));
    },
  );

  test('undo of a plan logged without stock gives nothing back', () async {
    final entry = _itemPlan().copyWith(
      id: 'entry-1',
      sourceInventoryItemId: null,
      sourceInventoryAmountToRestore: null,
    );
    when(() => deleter.delete(entry, restoreToInventory: false)).thenAnswer(
      (_) async =>
          const CalorieEntryDeleteResult.success(restoredToInventory: false),
    );

    await service.undo(entry, _itemPlan());

    verify(() => deleter.delete(entry, restoreToInventory: false)).called(1);
  });

  test('another pack of the food takes the eaten grams', () async {
    logsWithStock();

    await service.accept(
      _itemPlan(amount: 80),
      items: [_oats(id: 'oats-9')],
      meals: const [],
    );

    final request =
        verify(
              () => eatService.eat(
                item: any(named: 'item'),
                request: captureAny(named: 'request'),
              ),
            ).captured.single
            as InventoryItemEatRequest;
    expect(request.inventoryAmount, 60);
  });

  test('a meal planned in the pot eats the same share once cooked', () async {
    when(
      () => quickEat.consumePreparedMeal(
        meal: any(named: 'meal'),
        consumedPortions: any(named: 'consumedPortions'),
        mealType: any(named: 'mealType'),
        loggedDay: any(named: 'loggedDay'),
      ),
    ).thenAnswer((_) async => (entry: _mealPlan(), isPlan: false));
    // Half of the pot, which was one portion when it was planned.
    final plan = _mealPlan().copyWith(
      bundleConsumedPortions: 0.5,
      bundleTotalPortions: 1,
    );
    final cooked = _meal(remaining: 4);

    await service.accept(plan, items: const [], meals: [cooked]);

    verify(
      () => quickEat.consumePreparedMeal(
        meal: cooked,
        consumedPortions: 2,
        mealType: MealType.dinner,
        loggedDay: _planDay,
      ),
    ).called(1);
  });

  test('a meal still in the pot cannot be eaten yet', () async {
    await expectLater(
      service.accept(
        _mealPlan(),
        items: const [],
        meals: [_meal().copyWith(inPot: true)],
      ),
      throwsA(isA<PlanMealInPotException>()),
    );
    expect(plans.plans.map((plan) => plan.id), contains('plan-2'));
  });

  test('a piece pack gives the pieces the eaten grams weigh', () async {
    logsWithStock();
    final eggs = InventoryItem.create(
      id: 'eggs',
      name: 'Eggs',
      nutrition: _nutrition,
      entryDate: DateTime(2026, 9),
      storeName: 'Rewe',
      quantity: 6,
      amountUnit: InventoryAmountUnit.piece,
      servingQuantity: 60,
      servingQuantityUnit: 'g',
    );
    final plan = _itemPlan(
      itemId: 'eggs',
      amount: null,
    ).copyWith(name: 'Eggs', consumedAmount: 120);

    final result = await service.accept(plan, items: [eggs], meals: const []);

    expect(result.missedStock, isFalse);
    final request =
        verify(
              () => eatService.eat(
                item: eggs,
                request: captureAny(named: 'request'),
              ),
            ).captured.single
            as InventoryItemEatRequest;
    expect(request.inventoryAmount, 2);
  });

  test('a pack with less stock than planned eats it and says so', () async {
    // The reservation takes at most what the pack has left.
    logsWithStock(taken: 20);

    final result = await service.accept(
      _itemPlan(),
      items: [_oats(id: 'oats-1', currentAmount: 20)],
      meals: const [],
    );

    expect(result.missedStock, isTrue);
  });

  // Source: G15 / E52 (lib/core/widgets/CRITERIA.md): a plan keeps its icon
  // when it is accepted.
  test('G15: an accepted plan keeps its icon when the stock is gone', () async {
    const banane = ItemIcon(name: 'banane', generation: 1);

    final result = await service.accept(
      _itemPlan().copyWith(icon: banane),
      items: [_oats(id: 'other', currentAmount: 0)],
      meals: const [],
    );

    expect(result.entry.icon, banane);
    expect(saved.single.icon, banane);
  });
}
