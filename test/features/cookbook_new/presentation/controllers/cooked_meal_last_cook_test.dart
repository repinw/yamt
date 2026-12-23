// LK1 and LK5 at the "Gekocht" page: "Ins Kochbuch" gives a new recipe its last
// cooking at once, a Vorlage and a meal not put into the Kochbuch get none.
import 'package:cloud_firestore/cloud_firestore.dart';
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

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../recipes/last_cook/last_cook_harness.dart';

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
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The meal of a pan for 4 portions; a recipe when it has ingredient lines.
PreparedMeal _pan({required bool withIngredientLines}) =>
    cookedMeal(
      'pan',
      portions: 4,
      foods: const [Food('i1', 'Linsen', kcal: 800, protein: 40, carbs: 120)],
    ).copyWith(
      recipeIngredients: withIngredientLines
          ? const ['200 g Linsen']
          : const <String>[],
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
  test('LK1: "Ins Kochbuch" of a cooked recipe gives the new recipe its last '
      'cooking at once', () async {
    final setup = await _setup(_pan(withIngredientLines: true));

    final added = await setup.controller.addToCookbook(
      _pan(withIngredientLines: true),
    );
    await setup.household.settle();

    expect(added, isTrue);
    final recipeId = setup.templates.templates.single.id;
    final last = await setup.household.own(recipeId);
    expect(last, isNotNull);
    expect(last!.cookedAt, DateTime.utc(2026, 12, 23, 18));
    expect(perPortion(last)['kcal'], 200, reason: '800 kcal for 4 portions');
    expect(await setup.household.documentCount(), 1);
  });

  test('LK1: "Gekocht" without "Ins Kochbuch" records nothing', () async {
    final setup = await _setup(_pan(withIngredientLines: true));

    final saved = await setup.controller.save(
      totalPortions: 4,
      servedInPieces: false,
      potTareWeight: null,
      netWeight: null,
    );
    await setup.household.settle();

    expect(saved?.id, 'pan');
    expect(setup.templates.templates, isEmpty);
    expect(await setup.household.documentCount(), 0);
  });

  test('LK1: "Ins Kochbuch" of a meal without ingredient lines saves a '
      'Vorlage, which has no last cooking', () async {
    final setup = await _setup(_pan(withIngredientLines: false));

    final added = await setup.controller.addToCookbook(
      _pan(withIngredientLines: false),
    );
    await setup.household.settle();

    expect(added, isTrue);
    expect(setup.templates.templates, hasLength(1));
    expect(await setup.household.documentCount(), 0);
  });

  test(
    'LK5: a last cooking that cannot be saved never fails "Ins Kochbuch"',
    () async {
      final setup = await _setup(
        _pan(withIngredientLines: true),
        signedIn: false,
      );

      final added = await setup.controller.addToCookbook(
        _pan(withIngredientLines: true),
      );

      expect(added, isTrue);
      expect(setup.templates.templates, hasLength(1));
    },
  );

  test('LK5: a server that refuses the last cooking never fails "Ins '
      'Kochbuch"', () async {
    final setup = await _setup(_pan(withIngredientLines: true));
    setup.household.firestore.refuse = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );

    final added = await setup.controller.addToCookbook(
      _pan(withIngredientLines: true),
    );
    await setup.household.settle();

    expect(added, isTrue);
    expect(setup.templates.templates, hasLength(1));
  });
}
