import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meal_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_eat_sheet_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../../support/prepared_meal_test_data.dart';

final _now = DateTime(2026, 5, 13, 19, 5);

({ProviderContainer container, PreparedMealEatSheetControllerProvider provider})
_setUp(PreparedMeal meal) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      preparedMealsProvider.overrideWith(
        () => FakePreparedMeals(Stream.value(const <PreparedMeal>[])),
      ),
    ],
  );
  addTearDown(container.dispose);
  final provider = preparedMealEatSheetControllerProvider(
    meal: meal,
    localeName: 'en',
  );
  container.listen(provider, (_, _) {});
  return (container: container, provider: provider);
}

Future<
  ({
    ProviderContainer container,
    PreparedMealEatSheetControllerProvider provider,
  })
>
_setUpFollowing(PreparedMeal opened, List<PreparedMeal> stored) async {
  final meals = StreamController<List<PreparedMeal>>();
  addTearDown(meals.close);
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      preparedMealsProvider.overrideWith(() => FakePreparedMeals(meals.stream)),
    ],
  );
  addTearDown(container.dispose);
  final provider = preparedMealEatSheetControllerProvider(
    meal: opened,
    localeName: 'en',
  );
  container.listen(provider, (_, _) {});
  meals.add(stored);
  await pumpEventQueue();
  _emit = (next) async {
    meals.add(next);
    await pumpEventQueue();
  };
  return (container: container, provider: provider);
}

late Future<void> Function(List<PreparedMeal> meals) _emit;

PreparedMeal _meal() {
  return preparedMealTestData(totalPortions: 4).copyWith(finalNetWeight: 800);
}

void main() {
  group('pot weighing', () {
    // 4 portions, 1400 g at "Gekocht" in a 1180 g pot, 3 left.
    PreparedMeal soup() => preparedMealTestData(
      totalPortions: 4,
      remainingPortions: 3,
    ).copyWith(finalNetWeight: 1400, potTareWeight: 1180);

    test('a fresh weighing counts in grams and goes with the request', () {
      final (:container, :provider) = _setUp(soup());
      final controller = container.read(provider.notifier)
        ..setPotGrossText('2170');
      final weighed = container.read(provider);
      expect(weighed.freshPotNetWeight, 990);
      expect(weighed.mode, PreparedMealEatAmountMode.grams);
      // One portion of the 990 g left for 3 portions.
      expect(weighed.amountText, '330');

      final request = controller.submit();
      expect(request?.potNetWeight, 990);
      expect(request?.portions, 1);
      expect(request?.meal.potWeighing, isNull);
    });

    test('the portions stay while the pot weight is typed', () {
      final (:container, :provider) = _setUp(soup());
      // "1300" is on the way to "2170": 120 g would make 1 portion 40 g.
      final controller = container.read(provider.notifier)
        ..setPotGrossText('1300')
        ..setPotGrossText('2170');

      expect(container.read(provider).amountText, '330');
      expect(controller.submit()?.portions, 1);
    });

    test('the header names the grams, and the first mark is Rest', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      final (:container, :provider) = _setUp(soup());
      final controller = container.read(provider.notifier)
        ..setPotGrossText('2170');

      final state = container.read(provider);
      expect(state.portionsHeader(l10n), '1 portion · 330 g');
      expect(state.markLabel(l10n, 0, 990), 'Rest');

      controller.pickAmount(990);
      expect(container.read(provider).takesRest, isTrue);
      expect(container.read(provider).portionsHeader(l10n), 'Rest · 990 g');

      // More than is left is an error, not the rest.
      controller.pickAmount(2000);
      expect(container.read(provider).takesRest, isFalse);
    });

    test('a new weight from "Gewicht ändern" counts grams and kcal per '
        '100 g anew', () async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      final (:container, :provider) = await _setUpFollowing(soup(), [soup()]);
      final before = container.read(provider);
      // 1050 g left for 3 portions with 300 kcal.
      expect(before.portionsHeader(l10n), '1 portion · 350 g');
      expect(before.nutrition?.per100?.kcal, closeTo(28.6, 0.1));

      // Weighed cold the next morning: 900 g left.
      await _emit([soup().withWeightLeft(900, soup().remainingPortions, _now)]);

      final after = container.read(provider);
      expect(after.portionsHeader(l10n), '1 portion · 300 g');
      expect(after.nutrition?.per100?.kcal, closeTo(33.3, 0.1));
      // A portion keeps its share of the meal's nutrients.
      expect(after.nutrition?.total.kcal, before.nutrition?.total.kcal);
      expect(after.calculator.needsPotWeighing(_now), isFalse);
    });

    test('the values per 100 g follow a weighing on the page', () {
      final (:container, :provider) = _setUp(soup());
      // 300 of the 400 kcal are left in 1050 g after "Gekocht".
      expect(
        container.read(provider).nutrition?.per100?.kcal,
        closeTo(28.6, 0.1),
      );

      container.read(provider.notifier).setPotGrossText('2170');

      // 300 of the 400 kcal are left in 990 g.
      final nutrition = container.read(provider).nutrition;
      expect(nutrition?.per100?.kcal, closeTo(30.3, 0.1));
      // One portion stays a quarter of the meal.
      expect(nutrition?.total.kcal, 100);
    });

    test('a meal not weighed after cooking has no values per 100 g', () {
      final (:container, :provider) = _setUp(
        preparedMealTestData(totalPortions: 4, remainingPortions: 3),
      );

      final nutrition = container.read(provider).nutrition;
      expect(nutrition?.total.kcal, 100);
      expect(nutrition?.per100, isNull);
    });

    test('a pot no heavier than empty blocks the request', () {
      final (:container, :provider) = _setUp(soup());
      final controller = container.read(provider.notifier)
        ..setPotGrossText('1000');

      expect(container.read(provider).isPotTooLight, isTrue);
      expect(controller.submit(), isNull);
    });
  });

  test('starts with one portion at the clock time', () {
    final (:container, :provider) = _setUp(_meal());

    final state = container.read(provider);

    expect(state.amountText, '1');
    expect(state.loggedAt, _now);
    expect(state.nutrition?.total.kcal, 100);
    expect(state.amountMax, state.calculator.meal.remainingPortions);
    expect(state.amountStep, 0.25);
  });

  test('switching the unit converts the entered amount both ways', () {
    final (:container, :provider) = _setUp(_meal());
    final controller = container.read(provider.notifier)..switchMode();

    final grams = container.read(provider);
    expect(grams.mode, PreparedMealEatAmountMode.grams);
    expect(grams.amountText, '200');
    expect(grams.amountMax, grams.calculator.meal.remainingNetWeight);

    controller.switchMode();

    final portions = container.read(provider);
    expect(portions.mode, PreparedMealEatAmountMode.portions);
    expect(portions.amountText, '1');
  });

  test('submit returns portions for a valid amount', () {
    final (:container, :provider) = _setUp(_meal());
    final controller = container.read(provider.notifier)..pickAmount(2);

    final request = controller.submit();

    expect(request?.portions, 2);
    expect(request?.loggedDay, _now);
  });

  test('a plan day goes into the request but not into the page', () {
    final (:container, :provider) = _setUp(_meal());
    final tomorrow = _now.add(const Duration(days: 1));

    final request = container
        .read(provider.notifier)
        .submit(asPlan: true, planDays: [tomorrow]);

    expect(request?.loggedDay.day, tomorrow.day);
    expect(request?.isPlan, isTrue);
    expect(container.read(provider).loggedAt, _now);
  });

  test('several plan days go into the request, the first is its day', () {
    final (:container, :provider) = _setUp(_meal());
    final days = [
      _now.add(const Duration(days: 1)),
      _now.add(const Duration(days: 3)),
    ];

    final request = container
        .read(provider.notifier)
        .submit(asPlan: true, planDays: days);

    expect(request?.planDays, days);
    expect(request?.isPlan, isTrue);
    expect(request?.loggedDay.day, days.first.day);
  });

  test('"Planen" with a past day at the top plans today', () {
    final (:container, :provider) = _setUp(_meal());
    final controller = container.read(provider.notifier)
      ..setLoggedDay(_now.subtract(const Duration(days: 6)));

    final request = controller.submit(asPlan: true);

    expect(request?.isPlan, isTrue);
    expect(request?.planDays, isEmpty);
    expect(request?.loggedDay.day, _now.day);
    expect(request?.loggedDay.month, _now.month);
  });

  test('following the Vorrat keeps the input and logs the new meal', () async {
    final opened = _meal().copyWith(pendingRecipeIngredients: ['Salt']);
    final filled = _meal().copyWith(totalKcal: 800);
    final (:container, :provider) = await _setUpFollowing(opened, [opened]);
    final controller = container.read(provider.notifier)..pickAmount(2);

    await _emit([filled]);

    final state = container.read(provider);
    expect(state.amountText, '2');
    expect(state.nutrition?.total.kcal, 400);
    expect(controller.submit()?.meal, filled);
  });

  test('following the Vorrat starts from the meal it holds now', () async {
    final opened = _meal().copyWith(pendingRecipeIngredients: ['Salt']);
    final filled = _meal().copyWith(totalKcal: 800);
    final (:container, :provider) = await _setUpFollowing(opened, [filled]);

    expect(container.read(provider).calculator.meal, filled);
  });

  test('a meal the Vorrat does not hold keeps the opened copy', () {
    final opened = _meal();
    final (:container, :provider) = _setUp(opened);

    expect(container.read(provider.notifier).submit()?.meal, opened);
  });

  test('submit rejects more than what is left', () {
    final (:container, :provider) = _setUp(_meal());
    final controller = container.read(provider.notifier)..setAmountText('3');

    expect(controller.submit(), isNull);
    expect(container.read(provider).hasAmountError, isTrue);
  });

  group('resetAmount', () {
    test('goes back to 1 portion after a typed amount', () {
      final (:container, :provider) = _setUp(_meal());
      container.read(provider.notifier)
        ..setAmountText('3')
        ..resetAmount();

      final state = container.read(provider);
      expect(state.amountText, '1');
      expect(state.mode, PreparedMealEatAmountMode.portions);
      expect(state.hasAmountError, isFalse);
    });

    test('leaves the grams mode and the amount in grams', () {
      final (:container, :provider) = _setUp(_meal());
      final controller = container.read(provider.notifier)
        ..switchMode()
        ..setAmountText('250');
      expect(container.read(provider).mode, PreparedMealEatAmountMode.grams);

      controller.resetAmount();

      final state = container.read(provider);
      expect(state.mode, PreparedMealEatAmountMode.portions);
      expect(state.amountText, '1');
    });

    test('clears the error of an amount that was too large', () {
      final (:container, :provider) = _setUp(_meal());
      final controller = container.read(provider.notifier)..setAmountText('9');
      expect(controller.submit(), isNull);
      expect(container.read(provider).hasAmountError, isTrue);

      controller.resetAmount();

      expect(container.read(provider).hasAmountError, isFalse);
      expect(container.read(provider).amountText, '1');
    });

    test('starts with the portions left when less than 1 is left', () {
      final (:container, :provider) = _setUp(
        _meal().copyWith(remainingPortions: 0.5),
      );
      container.read(provider.notifier)
        ..setAmountText('0,25')
        ..resetAmount();

      expect(container.read(provider).amountText, '0.5');
    });
  });
}
