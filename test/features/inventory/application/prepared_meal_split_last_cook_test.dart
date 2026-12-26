// LK2 (the row "Anders teilen into 5 before anything was eaten") and LK5
// (saving never fails or delays): "Anders teilen" takes the new number of
// portions over into the last cooking of the meal.
//
// Seam named for the builder: PreparedMealMutationService takes
// `lastCook: RecipeLastCookService` and calls `changePortions` after the
// split was stored.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../recipes/last_cook/last_cook_harness.dart';

// The repository whose writes fail, as when the server refuses.
class _RefusingRepository extends RecipeLastCookRepository {
  new(LastCookHarness harness)
    : super(
        scope: (
          householdId: 'h1',
          firestore: harness.firestore,
          cipher: harness.cipher,
        ),
      );

  @override
  Future<void> save(RecipeLastCook last) => Future.error(StateError('refused'));
}

void main() {
  late LastCookHarness h;
  final cookedAt = DateTime.utc(2026, 12, 20, 18);

  setUp(() async {
    h = await LastCookHarness.open();
  });

  // One meal of 4 portions, every portion there, cooked as "linsensuppe".
  PreparedMeal soup() => cookedMeal(
    'c1-m',
    portions: 4,
    foods: const [Food('a', 'A', kcal: 2800)],
  ).copyWith(finalNetWeight: 1400);

  Future<void> cooked({double kcal = 2800}) => h.save(
    h.model('linsensuppe', cookedAt: cookedAt, kcal: kcal, portions: 4),
  );

  PreparedMealMutationService mutations(
    FakePreparedMealRepository meals, {
    RecipeLastCookRepository? repository,
  }) {
    final vorrat = FakeInventoryItemRepository(const []);
    return PreparedMealMutationService(
      queue: SerializedMutationQueue(),
      meals: meals,
      inventory: vorrat,
      stock: FakeMealStockRepository(items: vorrat, meals: meals),
      actor: null,
      ingredientParser: const TemplateIngredientParser(),
      clock: () => DateTime.utc(2026, 12, 23, 12),
      lastCook: RecipeLastCookService(
        repository: repository ?? h.repository,
        clock: () => h.now,
      ),
    );
  }

  test('LK2: "Anders teilen" into 5 changes the portions of the last '
      'cooking, the sum stays', () async {
    await cooked();
    final meals = FakePreparedMealRepository(meals: [soup()]);

    await mutations(meals).splitPreparedMeal(mealId: 'c1-m', portions: 5);
    await h.settle();

    final last = (await h.own('linsensuppe'))!;
    expect(last.meals.single.portions, 5);
    expect(perPortion(last)['kcal'], 560);
    expect(last.total.kcal, 2800);
  });

  test('LK2: a split that is refused changes nothing', () async {
    await cooked();
    final meals = FakePreparedMealRepository(meals: [soup()]);

    await expectLater(
      mutations(meals).splitPreparedMeal(mealId: 'c1-m', portions: 0),
      throwsStateError,
    );
    await h.settle();

    expect((await h.own('linsensuppe'))!.meals.single.portions, 4);
  });

  test('LK2: a split whose write fails changes nothing', () async {
    await cooked();
    final meals = FakePreparedMealRepository(
      meals: [soup()],
      writeResults: const [false],
    );

    await expectLater(
      mutations(meals).splitPreparedMeal(mealId: 'c1-m', portions: 5),
      throwsStateError,
    );
    await h.settle();

    expect((await h.own('linsensuppe'))!.meals.single.portions, 4);
    expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 700);
  });

  test('LK2: a meal that no cooking made leaves the last cookings '
      'alone', () async {
    await cooked();
    final meals = FakePreparedMealRepository(
      meals: [
        cookedMeal(
          'other',
          portions: 4,
          foods: const [Food('a', 'A', kcal: 100)],
        ).copyWith(finalNetWeight: 1400),
      ],
    );

    await mutations(meals).splitPreparedMeal(mealId: 'other', portions: 5);
    await h.settle();

    expect((await h.own('linsensuppe'))!.meals.single.portions, 4);
  });

  test('LK2: the record of the recipe holds another cooking (meal-2): a '
      'split of meal-1 writes nothing', () async {
    final server = ServerFirestore();
    h = await LastCookHarness.open(firestore: server);
    // Anna cooked the recipe again; Ben's meal-1 is the older cooking.
    await h.save(
      h.model('linsensuppe', cookedAt: cookedAt, portions: 4, cookingId: 'c2'),
    );
    final commits = server.commits;
    final meals = FakePreparedMealRepository(meals: [soup()]);

    await mutations(meals).splitPreparedMeal(mealId: 'c1-m', portions: 5);
    await h.settle();

    expect(meals.meals.single.totalPortions, 5);
    final last = (await h.own('linsensuppe'))!;
    expect(last.meals.single.mealId, 'c2-m');
    expect(last.meals.single.portions, 4);
    expect(server.commits, commits, reason: 'nothing written');
  });

  test('LK5: a failing record does not fail the split', () async {
    await cooked();
    final meals = FakePreparedMealRepository(meals: [soup()]);

    await mutations(
      meals,
      repository: _RefusingRepository(h),
    ).splitPreparedMeal(mealId: 'c1-m', portions: 5);

    expect(meals.meals.single.totalPortions, 5);
  });

  test('LK5: no network: the split does not wait for the server', () async {
    final server = ServerFirestore();
    h = await LastCookHarness.open(firestore: server);
    await cooked();
    server.gate = Completer<void>();
    final meals = FakePreparedMealRepository(meals: [soup()]);

    await mutations(meals)
        .splitPreparedMeal(mealId: 'c1-m', portions: 5)
        .timeout(
          const Duration(seconds: 2),
          onTimeout: () => fail('"Anders teilen" waited for the server'),
        );

    expect(meals.meals.single.totalPortions, 5);
    server.gate!.complete();
  });
}
