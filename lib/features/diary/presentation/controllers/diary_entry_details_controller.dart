import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_entry_food_service.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_own_portions.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_food_loading.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';

part 'diary_entry_details_controller.g.dart';

/// Controller of the details page of one logged diary entry.
///
/// Holds the entry and the number typed in the dock. The page saves
/// changes through the Calories details flow and hands the result back
/// here. The state is null when the entry does not exist.
///
/// A failed read is not retried: the page shows the load error at once and
/// the next visit reads again.
@Riverpod(retry: _noRetry)
class DiaryEntryDetailsController extends _$DiaryEntryDetailsController {
  @override
  FutureOr<DiaryEntryDetailsState?> build(String entryId) {
    final repository = ref.watch(calorieLogRepositoryProvider);
    final today = ref.watch(clockProvider)();
    // The cached copy renders on the first frame, so the image from the
    // diary row has a place to land.
    final cached = repository.cachedById(entryId);
    if (cached != null) {
      return _initialState(cached, today);
    }
    return repository
        .getById(entryId)
        .then((entry) => entry == null ? null : _initialState(entry, today));
  }

  /// Takes a typed number; the portion it counts stays.
  void setAmountText(String text) {
    _update((current) => current.copyWith(amountText: text));
  }

  /// Counts [portion] once, or with null the unit, for the same amount.
  void pickPortion(EatPortion? portion) {
    _update((current) => current.pick(portion));
  }

  /// Saves the portion [label] of [amount] with the food and counts it once.
  /// Returns false when saving failed.
  Future<bool> addPortion(String label, double amount) async {
    final before = state.value;
    if (before == null) {
      return false;
    }
    final saved = await saveDiaryEntryPortion(
      ref.read(diaryEntryFoodServiceProvider),
      entry: before.entry,
      item: before.food?.item,
      label: label,
      amount: amount,
    );
    if (saved && ref.mounted) {
      _update((current) => current.withOwnPortion(label, amount));
    }
    return saved;
  }

  /// Deletes the portion [label] the user named. Returns false when deleting
  /// failed.
  Future<bool> deletePortion(String label) async {
    final before = state.value;
    if (before == null) {
      return false;
    }
    final deleted = await deleteDiaryEntryPortion(
      ref.read(diaryEntryFoodServiceProvider),
      entry: before.entry,
      item: before.food?.item,
      label: label,
    );
    if (deleted && ref.mounted) {
      _update((current) => current.withoutOwnPortion(label));
    }
    return deleted;
  }

  /// Shows the entry in [mealType] while the move saves. Returns the move to
  /// save, or null when the entry is already in that meal.
  DiaryEntryMove? moveToMeal(MealType mealType) {
    final entry = state.value?.entry;
    if (entry == null || entry.mealType == mealType) {
      return null;
    }
    return _move(entry, entry.copyWith(mealType: mealType));
  }

  /// Shows the entry on [day], at its old time of day, while the move saves.
  /// Returns the move to save, or null when the entry is already on that
  /// day.
  DiaryEntryMove? moveToDay(DateTime day) {
    final entry = state.value?.entry;
    if (entry == null || isSameCalendarDay(entry.loggedAt, day)) {
      return null;
    }
    final time = entry.loggedAt;
    return _move(
      entry,
      entry.copyWith(
        loggedAt: DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
          time.second,
        ),
      ),
    );
  }

  /// Shows [entry], for example the stored one again after a failed move.
  void showEntry(CalorieEntry entry) {
    _update((current) => current.copyWith(entry: entry));
  }

  DiaryEntryMove _move(CalorieEntry previous, CalorieEntry moved) {
    final updated = moved.copyWith(updatedAt: ref.read(clockProvider)());
    showEntry(updated);
    return (previous: previous, updated: updated);
  }

  void _update(
    DiaryEntryDetailsState Function(DiaryEntryDetailsState current) change,
  ) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(change(current));
  }

  DiaryEntryDetailsState _initialState(CalorieEntry entry, DateTime today) {
    final initial = DiaryEntryDetailsState.stored(entry, today);
    if (initial.canEditAmount) {
      unawaited(Future.microtask(() => _loadFood(entry)));
    }
    return initial;
  }

  Future<void> _loadFood(CalorieEntry entry) async {
    if (!ref.mounted) {
      return;
    }
    final food = await loadDiaryEntryFood(
      ref.read(diaryEntryFoodServiceProvider),
      entry,
    );
    // A food the page learns nothing about changes nothing on it.
    if (!ref.mounted || (food.item == null && food.ownPortions.isEmpty)) {
      return;
    }
    // An entry read from the server is there once its future is.
    await future;
    if (ref.mounted) {
      _update((current) => current.copyWith(food: food));
    }
  }
}

Duration? _noRetry(int retryCount, Object error) => null;
