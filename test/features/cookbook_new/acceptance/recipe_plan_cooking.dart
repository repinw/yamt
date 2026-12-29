// The cooking side of the plan world: what "Fertig" writes, and what
// happens to the meals in the Vorrat afterwards. See recipe_plan_harness.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../recipes/last_cook/last_cook_harness.dart' as cooks;
import 'recipe_plan_harness.dart';

extension PlanCooking on PlanWorld {
  /// A cooking that ends with "Fertig": its [pots] go into the Vorrat (a pot
  /// with `left` of 0 is eaten at once and leaves no meal), the last cooking
  /// is recorded. With [notWeighed] its first line is "Nicht wiegen". Returns
  /// the ids of the meals.
  Future<List<String>> cook(
    WidgetTester tester, {
    String? recipeId = 'shakshuka',
    List<Pot> pots = const [shakshukaPot],
    int runPortions = 4,
    String name = 'Shakshuka',
    bool notWeighed = false,
  }) async {
    final cookedAt = DateTime.utc(2026, 12, 23, 15, cookings++);
    final started = recipeId == null
        ? cooks.freeRun(toCookbook: false, startedAt: cookedAt)
        : cooks.recipeRun(
            portions: runPortions,
            recipeId: recipeId,
            startedAt: cookedAt,
          );
    final run = notWeighed
        ? started.withNotWeighed(started.lines.first.id)
        : started;
    final meals = [
      for (final pot in pots)
        cooks
            .cookedMeal(
              cooks.mealIdOf(run, pot.id),
              portions: pot.count,
              inPieces: pot.inPieces,
              foods: [
                cooks.Food(
                  'item-${pot.id}',
                  'Zutat ${pot.id}',
                  kcal: pot.kcal,
                  fat: pot.fat,
                  carbs: pot.carbs,
                  protein: pot.protein,
                ),
              ],
            )
            .copyWith(name: name, remainingPortions: pot.left ?? pot.count),
    ];
    final scope = (
      householdId: 'h1',
      firestore: app.kitchen.firestore,
      cipher: app.kitchen.cipher,
    );
    await tester.runAsync(() async {
      await app.kitchen.start(run);
      await app.kitchen.meals.addCookedMeals(
        meals: [
          for (final meal in meals)
            if (meal.remainingPortions > 0) meal,
        ],
        changes: const [],
        deleteItemIds: const [],
        happenedAt: now,
        endedRun: run,
      );
      await RecipeLastCookService(
        repository: RecipeLastCookRepository(scope: scope),
        clock: () => cookedAt,
      ).record(recipeId: recipeId ?? 'free', run: run, meals: meals);
      await app.kitchen.settle();
    });
    await app.settle(tester);
    return [for (final meal in meals) meal.id];
  }

  SealedCollection get _mealDocs => SealedCollection(
    app.kitchen.firestore.collection('households/h1/prepared_meals'),
    cipher: app.kitchen.cipher,
  );

  /// The ids of every meal in the Vorrat.
  Future<List<String>> mealIds() => real(
    () async => [
      for (final doc
          in (await app.kitchen.firestore
                  .collection('households/h1/prepared_meals')
                  .get())
              .docs)
        doc.id,
    ],
  );

  /// The meal [id] as the Vorrat holds it, or null when it is gone.
  Future<PreparedMeal?> meal(String id) =>
      real(() => app.kitchen.storedMeal(id));

  /// Shares the meal [id], with nothing eaten, anew into [portions] portions
  /// ("Anders teilen"): the same food, more or fewer portions.
  Future<void> reshare(WidgetTester tester, String id, int portions) async {
    final stored = await meal(id);
    await tester.runAsync(() async {
      final changed = stored!.copyWith(
        totalPortions: portions,
        remainingPortions: portions,
      );
      await _mealDocs.reference
          .doc(id)
          .set(await _mealDocs.seal(id, changed.toJson()));
    });
    await app.settle(tester);
  }

  /// Sets what is left of the meal [id], as eating it another way would.
  Future<void> setLeft(WidgetTester tester, String id, num left) async {
    final stored = await meal(id);
    await tester.runAsync(() async {
      final changed = stored!.copyWith(remainingPortions: left);
      await _mealDocs.reference
          .doc(id)
          .set(await _mealDocs.seal(id, changed.toJson()));
    });
    await app.settle(tester);
  }

  /// Throws the meal [id] away, as "Wegwerfen" does.
  Future<void> discard(WidgetTester tester, String id) async {
    await tester.runAsync(() => _mealDocs.reference.doc(id).delete());
    await app.settle(tester);
  }
}
