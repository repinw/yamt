// P37: keeping a Fassung gives it a second last cooking with the same
// cooking (same `cookingId`, same meal). "Anders teilen" of that meal must
// change both records, or the Fassung and the one cooked show other portions.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../recipes/last_cook/last_cook_harness.dart';

void main() {
  late LastCookHarness h;
  final cookedAt = DateTime.utc(2026, 12, 20, 18);

  setUp(() async {
    h = await LastCookHarness.open();
  });

  PreparedMeal soup() => cookedMeal(
    'c1-m',
    portions: 4,
    foods: const [Food('a', 'A', kcal: 2800)],
  ).copyWith(finalNetWeight: 1400);

  test('P37: "Anders teilen" into 5 changes the portions of both last '
      'cookings of the meal', () async {
    await h.save(h.model('t1', cookedAt: cookedAt, kcal: 2800, portions: 4));
    await h.save(
      h.model(
        't1',
        versionId: 'v-kept',
        cookedAt: cookedAt,
        kcal: 2800,
        portions: 4,
      ),
    );
    final meals = FakePreparedMealRepository(meals: [soup()]);
    final vorrat = FakeInventoryItemRepository(const []);
    final service = PreparedMealMutationService(
      queue: SerializedMutationQueue(),
      meals: meals,
      inventory: vorrat,
      stock: FakeMealStockRepository(items: vorrat, meals: meals),
      actor: null,
      ingredientParser: const TemplateIngredientParser(),
      clock: () => DateTime.utc(2026, 12, 23, 12),
      lastCook: RecipeLastCookService(
        repository: h.repository,
        clock: () => h.now,
      ),
    );

    await service.splitPreparedMeal(mealId: 'c1-m', portions: 5);
    await h.settle();

    expect((await h.own('t1'))!.meals.single.portions, 5);
    expect((await h.own('t1', 'v-kept'))!.meals.single.portions, 5);
  });
}
