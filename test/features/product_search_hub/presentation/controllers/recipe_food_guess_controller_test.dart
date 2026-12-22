import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_guess_item.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'recipe_food_guess_controller.dart';

import '../../acceptance/recipe_plain_food_harness.dart';

typedef _Rig = ({
  ProviderContainer container,
  List<AsyncValue<void>> states,
  FakeGenericFoods foods,
  FakeEstimates estimates,
});

_Rig _setUp(ServerWord server, {double? portionGrams}) {
  final foods = FakeGenericFoods(server);
  final estimates = FakeEstimates(
    portionGrams == null
        ? null
        : aiEstimate('Pandanblatt', portionGrams: portionGrams),
  );
  final container = ProviderContainer(
    overrides: [
      genericFoodRepositoryProvider.overrideWithValue(foods),
      foodEstimateRepositoryProvider.overrideWithValue(estimates),
    ],
  );
  addTearDown(container.dispose);
  final states = <AsyncValue<void>>[];
  container.listen(
    recipeFoodGuessControllerProvider,
    (_, next) => states.add(next),
  );
  return (
    container: container,
    states: states,
    foods: foods,
    estimates: estimates,
  );
}

Future<RecipeFoodGuess?> _guess(
  _Rig rig,
  String ingredient, {
  required String food,
  required InventoryAmountUnit unit,
  required int need,
  int? pieceWeight,
}) => rig.container
    .read(recipeFoodGuessControllerProvider.notifier)
    .guess(
      food: food,
      description: food,
      ingredient: ingredient,
      unit: unit,
      need: need,
      pieceWeight: pieceWeight,
    );

void main() {
  test('a plain food with a weight from the line: the AI is not asked, '
      'loading then data', () async {
    final rig = _setUp(const ServerWord.knows({'Reis': serverReisRoh}));

    final guess = await _guess(
      rig,
      '240 g Reis',
      food: 'Reis',
      unit: InventoryAmountUnit.gram,
      need: 240,
    );

    expect(guess, isA<RecipePlainFoodGuess>());
    final plain = guess! as RecipePlainFoodGuess;
    expect(plain.food.id, 'reis_roh');
    expect((plain.amount as GenericFoodMeasure).value, 240);
    expect(rig.estimates.descriptions, isEmpty);
    expect(rig.foods.requests, hasLength(1));
    expect(rig.states.map((state) => state.isLoading), [true, false]);
  });

  test('a plain food in pieces without a weight: the AI only gives the '
      'weight of one piece', () async {
    final rig = _setUp(
      const ServerWord.knows({'Knoblauch': serverKnoblauch}),
      portionGrams: 4,
    );

    final guess = await _guess(
      rig,
      '3 Zehen Knoblauch',
      food: 'Knoblauch',
      unit: InventoryAmountUnit.piece,
      need: 3,
    );

    final plain = guess! as RecipePlainFoodGuess;
    expect(plain.food.id, 'knoblauch');
    final amount = plain.amount as GenericFoodPieces;
    expect(amount.count, 3);
    expect(amount.pieceWeight, 4);
    expect(rig.estimates.descriptions, hasLength(1));
    expect(rig.states.map((state) => state.isLoading), [true, false]);
  });

  test('a food that is not in the list: the AI estimate', () async {
    final rig = _setUp(const ServerWord.knowsNothing(), portionGrams: 20);

    final guess = await _guess(
      rig,
      '1 Pandanblatt',
      food: 'Pandanblatt',
      unit: InventoryAmountUnit.piece,
      need: 1,
    );

    expect(guess, isA<RecipeEstimatedFoodGuess>());
    expect(rig.estimates.descriptions, hasLength(1));
  });

  test('a lookup that throws: the AI estimate, no error', () async {
    final rig = _setUp(const ServerWord.fails(), portionGrams: 150);

    final guess = await _guess(
      rig,
      '240 g Reis',
      food: 'Reis',
      unit: InventoryAmountUnit.gram,
      need: 240,
    );

    expect(guess, isA<RecipeEstimatedFoodGuess>());
    expect(rig.states.last.hasError, isFalse);
    expect(rig.states.map((state) => state.isLoading), [true, false]);
  });

  test('a failed AI ends in an error and returns null', () async {
    final rig = _setUp(const ServerWord.knowsNothing());

    final guess = await _guess(
      rig,
      '1 Pandanblatt',
      food: 'Pandanblatt',
      unit: InventoryAmountUnit.piece,
      need: 1,
    );

    expect(guess, isNull);
    expect(
      rig.container.read(recipeFoodGuessControllerProvider).hasError,
      true,
    );
  });

  test('a double tap makes one request: the second guess is ignored', () async {
    final rig = _setUp(const ServerWord.knows({'Reis': serverReisRoh}));

    final first = _guess(
      rig,
      '240 g Reis',
      food: 'Reis',
      unit: InventoryAmountUnit.gram,
      need: 240,
    );
    final second = await _guess(
      rig,
      '240 g Reis',
      food: 'Reis',
      unit: InventoryAmountUnit.gram,
      need: 240,
    );
    await first;

    expect(second, isNull);
    expect(rig.foods.requests, hasLength(1));
  });
}
