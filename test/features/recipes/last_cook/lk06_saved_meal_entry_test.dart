// LK6 / Paket 1 at the "Gekocht" page (no cook run): the entry takes steps and
// base portions from the saved recipe, or leaves them empty.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cooked_meal_controller.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_cooking_service.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import 'last_cook_harness.dart';

class _Cooking implements PreparedMealCookingService {
  new(this._cooked);

  final PreparedMeal _cooked;

  @override
  Future<PreparedMeal> finishCooking({
    required String mealId,
    required int totalPortions,
    required bool servedInPieces,
    required int? potTareWeight,
    required int? finalNetWeight,
    String? name,
  }) async => _cooked;

  @override
  Future<void> discard(String mealId) async {}

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The meal of a pan for 4 portions; a recipe when it has ingredient lines.
PreparedMeal _pan({List<String> steps = const []}) =>
    cookedMeal(
      'pan',
      portions: 4,
      foods: const [Food('i1', 'Linsen', kcal: 800, protein: 40, carbs: 120)],
    ).copyWith(
      recipeIngredients: const ['200 g Linsen'],
      recipeInstructions: steps,
    );

class _Setup {
  new(this.household, this.templates, this.container);

  final LastCookHarness household;
  final FakePreparedMealTemplateRepository templates;
  final ProviderContainer container;

  CookedMealController get controller =>
      container.read(cookedMealControllerProvider('pan').notifier);
}

Future<_Setup> _setup(PreparedMeal cooked, {bool signedIn = true}) async {
  final household = await LastCookHarness.open();
  final templates = FakePreparedMealTemplateRepository();
  final container = ProviderContainer(
    overrides: [
      householdDataScopeProvider.overrideWithValue(
        signedIn
            ? (
                householdId: 'h1',
                firestore: household.firestore,
                cipher: household.cipher,
              )
            : null,
      ),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      preparedMealCookingServiceProvider.overrideWithValue(_Cooking(cooked)),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 23, 18)),
    ],
  );
  addTearDown(container.dispose);
  return _Setup(household, templates, container);
}

void main() {
  // B28: the "Gekocht" page saved without "Ins Kochbuch", and a meal
  // discarded before it, leave no last cooking.
  test('LK1: the "Gekocht" page saved without "Ins Kochbuch" records '
      'none', () async {
    final setup = await _setup(_pan());

    await setup.controller.save(
      totalPortions: 4,
      servedInPieces: false,
      potTareWeight: null,
      netWeight: null,
    );
    await setup.household.settle();

    expect(await setup.household.own('pan'), isNull);
    expect(setup.templates.templates, isEmpty);
    expect(await setup.household.all(), isEmpty);
  });

  test('LK1: a meal discarded from the "Gekocht" page records none', () async {
    final setup = await _setup(_pan());

    expect(await setup.controller.discard(), isTrue);
    await setup.household.settle();

    expect(await setup.household.all(), isEmpty);
  });

  test('LK6: "Ins Kochbuch" takes steps and base portions of the saved '
      'recipe into the entry', () async {
    final setup = await _setup(_pan());
    final meal = _pan(steps: const ['Linsen waschen', 'Kochen']);

    await setup.controller.addToCookbook(meal);
    await setup.household.settle();

    final saved = setup.templates.templates.single;
    final last = (await setup.household.own(saved.id))!;
    expect(last.steps, ['Linsen waschen', 'Kochen']);
    expect(last.steps, saved.recipeInstructions);
    expect(last.basePortions, saved.totalPortions);
  });

  test(
    'LK6: a saved recipe without steps gives an entry with no steps',
    () async {
      final setup = await _setup(_pan());

      await setup.controller.addToCookbook(_pan());
      await setup.household.settle();

      final last = (await setup.household.own(
        setup.templates.templates.single.id,
      ))!;
      expect(last.steps, isEmpty);
    },
  );
}
