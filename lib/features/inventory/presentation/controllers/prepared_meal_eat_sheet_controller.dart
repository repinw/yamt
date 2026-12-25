import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_prepared_meal_eat_request.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_portions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';

import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_state.dart';

part 'prepared_meal_eat_sheet_controller.g.dart';

/// Holds the input of the eat sheet for one prepared meal.
///
/// The sheet works with [meal] as the Vorrat holds it now, for example after
/// its open rows were filled, and keeps what the user entered when it
/// changes.
@riverpod
class PreparedMealEatSheetController extends _$PreparedMealEatSheetController {
  @override
  PreparedMealEatSheetState build({
    required PreparedMeal meal,
    required String localeName,
    DateTime? initialLoggedAt,
    MealType? initialMealType,
  }) {
    final now = ref.watch(clockProvider)();
    final loggedAt = initialLoggedAt ?? now;
    final live = ref.listen(livePreparedMealProvider(meal.id), (_, next) {
      if (next.value case final next?) {
        _follow(next);
      }
    });
    _stored = live.read().value ?? meal;
    final calculator = PreparedMealEatCalculator(_stored);
    return PreparedMealEatSheetState(
      calculator: calculator,
      localeName: localeName,
      amountText: formatPreparedMealPortions(
        calculator.defaultPortions,
        localeName: localeName,
      ),
      mode: PreparedMealEatAmountMode.portions,
      loggedAt: loggedAt,
      today: now,
      mealType: initialMealType ?? MealType.defaultForDateTime(loggedAt),
    );
  }

  /// The meal as the Vorrat holds it, without a weighing on this page.
  late PreparedMeal _stored;

  /// The portions entered before the weighing on this page, until the cook
  /// enters an amount again.
  num? _portionsBeforeWeighing;

  /// Sets the weight of the pot on the scale. A valid weight counts as a
  /// fresh weighing for the amounts, and the amount switches to grams, the
  /// unit the cook takes out of the pot in. The entered portions stay, so a
  /// half-typed weight does not change them, and grams typed against one
  /// follow the full one.
  void setPotGrossText(String text) {
    final portions = _portionsBeforeWeighing ??= state.portionsOrOne;
    state = state.copyWith(potGrossText: text);
    final calculator = _calculatorFor(_stored);
    final grams =
        state.freshPotNetWeight != null ||
            state.mode == PreparedMealEatAmountMode.grams
        ? calculator.portionsToGrams(portions)
        : null;
    state = state.copyWith(
      calculator: calculator,
      mode: grams == null
          ? PreparedMealEatAmountMode.portions
          : PreparedMealEatAmountMode.grams,
      amountText: grams == null
          ? _format(portions, PreparedMealEatAmountMode.portions)
          : _format(grams, PreparedMealEatAmountMode.grams),
    );
  }

  /// Sets the amount field text.
  void setAmountText(String text) {
    _portionsBeforeWeighing = null;
    state = state.copyWith(amountText: text);
  }

  /// Counts portions, starting with one, or with less when less is left.
  void pickPortions() {
    _portionsBeforeWeighing = null;
    state = state.copyWith(
      mode: PreparedMealEatAmountMode.portions,
      amountText: _format(
        state.calculator.defaultPortions,
        PreparedMealEatAmountMode.portions,
      ),
    );
  }

  /// Takes everything left, in grams once the meal was weighed.
  void pickAll() {
    _portionsBeforeWeighing = null;
    final mode = state.calculator.canUseGrams
        ? PreparedMealEatAmountMode.grams
        : PreparedMealEatAmountMode.portions;
    state = state.copyWith(
      mode: mode,
      amountText: _format(state.calculator.remainingAmount(mode), mode),
    );
  }

  /// Starts the amount over in portions, as the page opens, for example
  /// after the meal was divided anew and the entered amount lost its meaning.
  void resetAmount() {
    state = state.copyWith(
      mode: PreparedMealEatAmountMode.portions,
      amountText: _format(
        state.calculator.defaultPortions,
        PreparedMealEatAmountMode.portions,
      ),
      hasAmountError: false,
    );
  }

  /// Switches between portions and grams and converts the entered amount.
  void switchMode() {
    if (!state.calculator.canUseGrams) {
      return;
    }
    _portionsBeforeWeighing = null;
    final mode = switch (state.mode) {
      PreparedMealEatAmountMode.portions => PreparedMealEatAmountMode.grams,
      PreparedMealEatAmountMode.grams => PreparedMealEatAmountMode.portions,
    };
    final current = state.amount;
    final converted = current == null
        ? null
        : state.calculator.convertAmount(current, from: state.mode, to: mode);
    state = state.copyWith(
      mode: mode,
      amountText: converted != null && converted > 0
          ? _format(converted, mode)
          : null,
    );
  }

  /// Logs the meal on [day] at the current time of day.
  void setLoggedDay(DateTime day) {
    state = state.copyWith(
      loggedAt: loggedAtOnDay(day, now: ref.read(clockProvider)()),
    );
  }

  /// Sets the meal the food is logged to.
  void setMealType(MealType mealType) {
    state = state.copyWith(mealType: mealType);
  }

  /// Returns the eat request, or null for a bad amount or a pot that is too
  /// light.
  /// [asPlan] plans the meal, even on today, and on today when the day is
  /// over; [planDays] plans it on each of those days at the current time of
  /// day, without showing the first day first.
  InventoryPreparedMealEatRequest? submit({
    bool asPlan = false,
    List<DateTime> planDays = const [],
  }) {
    final planDay =
        planDays.firstOrNull ??
        (asPlan && state.isPastDay ? state.today : null);
    final portions = state.calculator.validPortions(state.amount, state.mode);
    if (portions == null || state.isPotTooLight) {
      return null;
    }
    return InventoryPreparedMealEatRequest(
      meal: _stored,
      potNetWeight: state.freshPotNetWeight,
      portions: portions,
      mealType: state.mealType,
      loggedDay: planDay == null
          ? state.loggedAt
          : loggedAtOnDay(planDay, now: ref.read(clockProvider)()),
      isPlan: asPlan,
      planDays: planDays,
    );
  }

  void _follow(PreparedMeal meal) {
    if (meal == _stored) {
      return;
    }
    _stored = meal;
    state = state.copyWith(calculator: _calculatorFor(meal));
  }

  /// Amount rules for [meal], with the weighing on this page when there is
  /// one.
  PreparedMealEatCalculator _calculatorFor(PreparedMeal meal) {
    final net = state.freshPotNetWeight;
    return PreparedMealEatCalculator(
      net == null
          ? meal
          : meal.copyWith(
              potWeighing: PreparedMealPotWeighing(
                netWeight: net,
                weighedAt: ref.read(clockProvider)(),
                remainingPortions: meal.remainingPortions,
              ),
            ),
    );
  }

  String _format(num amount, PreparedMealEatAmountMode mode) {
    return switch (mode) {
      PreparedMealEatAmountMode.portions => formatPreparedMealPortions(
        amount,
        localeName: state.localeName,
      ),
      PreparedMealEatAmountMode.grams => formatInventoryAmountValue(
        amount: amount.round(),
        unit: InventoryAmountUnit.gram,
      ),
    };
  }
}
