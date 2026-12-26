// K153: a share given back keeps the values the food has in the Vorrat now.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';

import 'k153_harness.dart';

void main() {
  test('K153: "Auflösen" gives 200 g back and keeps "reichhaltig", the '
      'meal is gone', () async {
    final stage = await MealStage.open();
    await stage.cook();
    await stage.changeDalToRich();
    expectDalAtRich(await stage.item(dalId), 300);

    final meal = (await stage.meal())!;
    expect(await stage.mutations.unbundlePreparedMeal(meal.id), isTrue);

    expectDalAtRich(await stage.item(dalId), 500);
    expect(await stage.meal(), isNull);
  });

  test('K153: "Auflösen" after 2 of 4 portions were eaten gives 100 g back '
      'and keeps "reichhaltig"', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.eat(2);
    await stage.changeDalToRich();

    expect(await stage.mutations.unbundlePreparedMeal(meal.id), isTrue);

    expectDalAtRich(await stage.item(dalId), 400);
    expect(await stage.meal(), isNull);
  });

  test('K153: "Zuordnung entfernen" gives the share back, keeps '
      '"reichhaltig" and opens the row again', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.changeDalToRich();
    final dal = (await stage.component(dalId))!;

    expect(
      await stage.mutations.unassignPreparedMealComponent(
        mealId: meal.id,
        component: dal,
      ),
      isTrue,
    );

    expectDalAtRich(await stage.item(dalId), 500);
    final after = (await stage.meal())!;
    expect(await stage.component(dalId), isNull);
    expect(await stage.component(karottenId), isNotNull);
    expect(after.pendingRecipeIngredients, contains('200 g Linsen-Dal'));
  });

  test('K153: taking the x of "Linsen-Dal" in the editor gives the share '
      'back, keeps "reichhaltig" and opens the row again', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.changeDalToRich();

    expect(
      await stage.mutations.updatePreparedMealDetails(
        mealId: meal.id,
        name: 'Linsensuppe',
        totalPortions: 4,
        items: const [
          PreparedMealItemInput(itemId: karottenId, usedAmount: 100),
        ],
      ),
      isTrue,
    );

    expectDalAtRich(await stage.item(dalId), 500);
    final after = (await stage.meal())!;
    expect(await stage.component(dalId), isNull);
    expect(await stage.component(karottenId), isNotNull);
    expect(after.pendingRecipeIngredients, contains('200 g Linsen-Dal'));
  });

  test('K153: only renaming the meal leaves "Linsen-Dal" at 300 g, '
      '"reichhaltig", and the meal at 240 kcal', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.changeDalToRich();
    final before = (await stage.component(dalId))!;

    expect(
      await stage.mutations.updatePreparedMealDetails(
        mealId: meal.id,
        name: 'Linsensuppe scharf',
        totalPortions: 4,
        items: const [
          PreparedMealItemInput(itemId: dalId, usedAmount: 200),
          PreparedMealItemInput(itemId: karottenId, usedAmount: 100),
        ],
      ),
      isTrue,
    );

    expectDalAtRich(await stage.item(dalId), 300);
    expect((await stage.meal())!.name, 'Linsensuppe scharf');
    final food = (await stage.component(dalId))!;
    expectMealCountsDalAtNormal(food, 200);
    expect(food.totalKcal, closeTo(240, 1e-9));
    expect(food.toJson(), before.toJson());
  });

  test('K153: moving "Linsen-Dal" to 150 g takes 50 g back, keeps '
      '"reichhaltig" and counts the meal at 180 kcal', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.changeDalToRich();

    expect(
      await stage.mutations.updatePreparedMealDetails(
        mealId: meal.id,
        name: 'Linsensuppe',
        totalPortions: 4,
        items: const [
          PreparedMealItemInput(itemId: dalId, usedAmount: 150),
          PreparedMealItemInput(itemId: karottenId, usedAmount: 100),
        ],
      ),
      isTrue,
    );

    expectDalAtRich(await stage.item(dalId), 350);
    final food = (await stage.component(dalId))!;
    expectMealCountsDalAtNormal(food, 150);
    expect(food.totalKcal, closeTo(180, 1e-9));
  });

  test('K153: "Rückgängig" right after moving to 150 g puts "Linsen-Dal" '
      'back to 300 g, "reichhaltig", and the meal to 240 kcal', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.changeDalToRich();
    final before = (await stage.meal())!;
    final foodBefore = (await stage.component(dalId))!;

    await stage.mutations.updatePreparedMealDetails(
      mealId: meal.id,
      name: 'Linsensuppe',
      totalPortions: 4,
      items: const [
        PreparedMealItemInput(itemId: dalId, usedAmount: 150),
        PreparedMealItemInput(itemId: karottenId, usedAmount: 100),
      ],
    );
    expect(await stage.mutations.restorePreparedMeal(before), isTrue);

    expectDalAtRich(await stage.item(dalId), 300);
    final food = (await stage.component(dalId))!;
    expectMealCountsDalAtNormal(food, 200);
    expect(food.totalKcal, closeTo(240, 1e-9));
    expect(food.toJson(), foodBefore.toJson());
  });

  test('K153: discarding the meal in the pot gives 200 g back and keeps '
      '"reichhaltig"; a food added only for it is deleted', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook(inPot: true, extra: true);
    await stage.changeDalToRich();
    expect(await stage.item(extraId), isNotNull);

    await stage.cooking.discard(meal.id);

    expectDalAtRich(await stage.item(dalId), 500);
    expect(await stage.meal(), isNull);
    expect(await stage.item(extraId), isNull);
  });

  test('K153: "Linsen-Dal" taken out of the Vorrat comes back with 200 g '
      'and the values the meal holds', () async {
    final stage = await MealStage.open();
    final meal = await stage.cook();
    await stage.changeDalToRich();
    await stage.takeOutOfVorrat(dalId);
    expect(await stage.item(dalId), isNull);

    expect(await stage.mutations.unbundlePreparedMeal(meal.id), isTrue);

    expectDalAtNormal(await stage.item(dalId), 200);
    expect(await stage.meal(), isNull);
  });
}
