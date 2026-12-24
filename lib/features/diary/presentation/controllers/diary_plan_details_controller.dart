import 'dart:async';

import 'package:collection/collection.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_entry_food_service.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_own_portions.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_food_loading.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_details_state.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';

part 'diary_plan_details_controller.g.dart';

/// Controller of the details page of the plan [planId] on [planDay]: holds
/// the day, meal, amount and portions the user enters until they save. Null
/// once the plan is gone from its day, for example eaten.
@riverpod
class DiaryPlanDetailsController extends _$DiaryPlanDetailsController {
  @override
  DiaryPlanDetailsState? build(
    String planId,
    DateTime planDay,
    DateTime today,
  ) {
    final day = ref.watch(
      diaryDayDashboardControllerProvider(planDay).select(
        (state) => (
          isLoaded: state.data != null,
          plan: state.data?.plannedEntries.firstWhereOrNull(
            (entry) => entry.id == planId,
          ),
        ),
      ),
    );
    // A day that reloads without data keeps the page as it is.
    if (!day.isLoaded) {
      return stateOrNull;
    }
    final plan = day.plan;
    if (plan == null) {
      return null;
    }
    final mealId = plan.bundleSourcePreparedMealId;
    // A meal that left the Vorrat hides the counter.
    final meal = mealId == null
        ? null
        : ref.watch(livePreparedMealProvider(mealId)).value;
    final now = ref.watch(clockProvider)();
    // The picks stay when the plan or its meal changes.
    final previous = stateOrNull;
    final next = DiaryPlanDetailsState(
      amount: _amountOf(plan, today, previous?.amount),
      // A day or meal the user did not pick follows the plan.
      loggedAt: previous == null || previous.loggedAt == previous.plan.loggedAt
          ? plan.loggedAt
          : previous.loggedAt,
      mealType: previous == null || previous.mealType == previous.plan.mealType
          ? plan.mealType
          : previous.mealType,
      now: previous?.now ?? now,
      meal: meal,
      portionsText: previous?.portionsText,
    );
    if (next.amount.canEditAmount && next.amount.food == null) {
      unawaited(Future.microtask(() => _loadFood(plan)));
    }
    // A number above what the meal has left now drops to it for good.
    return previous?.portionsText != null && next.isOverPortions
        ? next.copyWith(portionsText: '${next.maxPortions}')
        : next;
  }

  /// The plan as stored now. A number or portion the user did not change
  /// follows it.
  static DiaryEntryDetailsState _amountOf(
    CalorieEntry plan,
    DateTime today,
    DiaryEntryDetailsState? previous,
  ) {
    final stored = DiaryEntryDetailsState.stored(
      plan,
      today,
      isPlan: true,
    ).copyWith(food: previous?.food);
    if (previous == null) {
      return stored;
    }
    final before = DiaryEntryDetailsState.stored(previous.entry, today);
    return previous.amountText == before.amountText &&
            previous.portion == before.portion
        ? stored
        : stored.copyWith(
            amountText: previous.amountText,
            portion: () => previous.portion,
          );
  }

  Future<void> _loadFood(CalorieEntry plan) async {
    if (!ref.mounted) {
      return;
    }
    final food = await loadDiaryEntryFood(
      ref.read(diaryEntryFoodServiceProvider),
      plan,
    );
    if (ref.mounted) {
      _update(
        (current) =>
            current.copyWith(amount: current.amount.copyWith(food: food)),
      );
    }
  }

  /// Takes a typed amount; the portion it counts stays.
  void setAmountText(String text) {
    _update(
      (current) =>
          current.copyWith(amount: current.amount.copyWith(amountText: text)),
    );
  }

  /// Counts [portion] once, or with null the unit, for the same amount.
  void pickPortion(EatPortion? portion) {
    _update(
      (current) => current.copyWith(amount: current.amount.pick(portion)),
    );
  }

  /// Saves the portion [label] of [amount] with the food and counts it once.
  /// Returns false when saving failed.
  Future<bool> addPortion(String label, double amount) async {
    final before = state;
    if (before == null) {
      return false;
    }
    final saved = await saveDiaryEntryPortion(
      ref.read(diaryEntryFoodServiceProvider),
      entry: before.plan,
      item: before.amount.food?.item,
      label: label,
      amount: amount,
    );
    if (saved && ref.mounted) {
      _update(
        (current) => current.copyWith(
          amount: current.amount.withOwnPortion(label, amount),
        ),
      );
    }
    return saved;
  }

  /// Deletes the portion [label] the user named. Returns false when deleting
  /// failed.
  Future<bool> deletePortion(String label) async {
    final before = state;
    if (before == null) {
      return false;
    }
    final deleted = await deleteDiaryEntryPortion(
      ref.read(diaryEntryFoodServiceProvider),
      entry: before.plan,
      item: before.amount.food?.item,
      label: label,
    );
    if (deleted && ref.mounted) {
      _update(
        (current) =>
            current.copyWith(amount: current.amount.withoutOwnPortion(label)),
      );
    }
    return deleted;
  }

  /// Takes a picked day; the plan keeps its time of day.
  void setDay(DateTime day) {
    _update((current) {
      final time = current.loggedAt;
      return current.copyWith(
        loggedAt: DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
        ),
      );
    });
  }

  /// Takes a picked meal.
  void setMealType(MealType mealType) {
    _update((current) => current.copyWith(mealType: mealType));
  }

  /// Takes a typed number of portions of the cooked meal.
  void setPortionsText(String text) {
    _update((current) => current.copyWith(portionsText: text));
  }

  void _update(
    DiaryPlanDetailsState Function(DiaryPlanDetailsState current) change,
  ) {
    if (state case final current?) {
      state = change(current);
    }
  }
}
