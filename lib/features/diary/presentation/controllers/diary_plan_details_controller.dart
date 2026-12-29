import 'dart:async';

import 'package:collection/collection.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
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

/// Controller of the details page of the plan [planId], which lies on
/// [planDay] when the page opens: holds the amount and portions the user
/// enters until they save, and follows the plan when the page moves it. Null
/// once the plan is gone from its day, for example eaten.
@riverpod
class DiaryPlanDetailsController extends _$DiaryPlanDetailsController {
  /// The day the page moved the plan to, or null while it lies on [planDay].
  DateTime? _movedDay;

  /// The plan as the page moved it, until its day delivers it there.
  CalorieEntry? _awaited;

  @override
  DiaryPlanDetailsState? build(
    String planId,
    DateTime planDay,
    DateTime today,
  ) {
    final day = ref.watch(
      diaryDayDashboardControllerProvider(_movedDay ?? planDay).select(
        (state) => (
          isLoaded: state.data != null,
          isFromCache: state.isFromCache,
          plan: state.data?.plannedEntries.firstWhereOrNull(
            (entry) => entry.id == planId,
          ),
        ),
      ),
    );
    // The saved copy of a day may still show the plan from an earlier move.
    if (day.plan case final arrived?
        when !day.isFromCache && _isWhereAwaited(arrived)) {
      _awaited = null;
    }
    // A day that reloads without data keeps the page as it is.
    if (!day.isLoaded && _awaited == null) {
      return stateOrNull;
    }
    final plan = _awaited ?? day.plan;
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

  /// Shows the plan in [mealType] while the move saves. Returns the move to
  /// save, or null when the plan is already in that meal.
  DiaryEntryMove? moveToMeal(MealType mealType) {
    final plan = state?.plan;
    return plan == null || plan.mealOrNone == mealType
        ? null
        : _move(plan, plan.copyWith(mealType: mealType));
  }

  /// Shows the plan on [day], at its old time of day, while the move saves.
  /// Returns the move to save, or null when the plan is already on that day.
  DiaryEntryMove? moveToDay(DateTime day) {
    final plan = state?.plan;
    if (plan == null || isSameCalendarDay(plan.loggedAt, day)) {
      return null;
    }
    final time = plan.loggedAt;
    return _move(
      plan,
      plan.copyWith(
        loggedAt: DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
        ),
      ),
    );
  }

  DiaryEntryMove _move(CalorieEntry previous, CalorieEntry updated) {
    showMoved(updated);
    return (previous: previous, updated: updated);
  }

  /// Shows [plan] at its new day and meal, before or after it is saved there.
  /// What the user typed stays.
  void showMoved(CalorieEntry plan) {
    _awaited = plan;
    _movedDay = normalizeLocalDay(plan.loggedAt);
    ref.invalidateSelf();
  }

  /// Shows the plan as stored again, on the day of [previous], after a move
  /// that was not saved.
  void showStored(CalorieEntry previous) {
    _awaited = null;
    _movedDay = normalizeLocalDay(previous.loggedAt);
    ref.invalidateSelf();
  }

  bool _isWhereAwaited(CalorieEntry plan) {
    final awaited = _awaited;
    return awaited != null &&
        plan.mealOrNone == awaited.mealOrNone &&
        isSameCalendarDay(plan.loggedAt, awaited.loggedAt);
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
