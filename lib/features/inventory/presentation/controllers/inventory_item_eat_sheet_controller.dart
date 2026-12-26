import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/inventory/application/inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/inventory_item_open_eat_stock.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_amounts.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_submission.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';

part 'inventory_item_eat_sheet_controller.g.dart';

/// Holds the input of the eat page for one inventory item.
@riverpod
class InventoryItemEatSheetController
    extends _$InventoryItemEatSheetController {
  @override
  InventoryItemEatSheetState build({
    required InventoryItem item,
    required EatPortionNames names,
    num? initialInventoryAmount,
    DateTime? initialLoggedAt,
    MealType? initialMealType,
    bool hasOpenStock = false,
  }) {
    final now = ref.watch(clockProvider)();
    final loggedAt = initialLoggedAt ?? now;
    final calculator = hasOpenStock
        ? openStockEatCalculator(item)
        : InventoryItemEatCalculator(
            item: item,
            maxAmount: consumableInventoryAmount(item) ?? 0,
          );
    const nothingLearned = GlobalFoodServingSuggestionSet.empty();
    // The page's opener has read it, so it is here from the start. A page
    // built without that takes it when it arrives.
    final learned = ref
        .listen(itemServingSuggestionsProvider(item), (_, next) {
          if (next.value case final learned?) {
            state = withLearned(state, learned);
          }
        })
        .read()
        .value;
    return withStartAmount(
      withLearned(
        InventoryItemEatSheetState(
          calculator: calculator,
          names: names,
          learned: nothingLearned,
          portions: const [],
          unit: null,
          portion: null,
          numberText: '',
          didEditAmount: false,
          inedibleAmountText: '',
          isInedibleExpanded: false,
          loggedAt: loggedAt,
          today: now,
          mealType: initialMealType ?? MealType.defaultForDateTime(loggedAt),
          errors: const {},
        ),
        learned ?? nothingLearned,
      ),
      initialInventoryAmount,
    );
  }

  /// Sets the number; the portion it counts stays.
  void setNumberText(String text) {
    state = state.copyWith(
      numberText: text,
      didEditAmount: true,
      errors: _without(const {
        InventoryItemEatSheetError.invalidInventoryAmount,
      }),
    );
  }

  /// Counts [portion] once.
  void pickPortion(EatPortion portion) => state = withPortion(state, portion);

  /// Counts the unit itself; the amount stays.
  void pickUnit() => state = withUnit(state);

  /// Sets the amount to [amount] of the unit, or to that many pieces.
  void pickAmount(double amount, {bool inPieces = false}) {
    state = withAmount(state, amount, inPieces: inPieces);
  }

  /// Sets the amount in the unit of the food to what [text] says, typed into
  /// the food's row in a meal. It counts whole: the meal shows no inedible
  /// part, so one kept from the eat page would block the meal unseen.
  void setAmountText(String text) {
    state = state.copyWith(
      portion: () => null,
      numberText: text,
      didEditAmount: true,
      inedibleAmountText: '',
      isInedibleExpanded: false,
      errors: _without(const {
        InventoryItemEatSheetError.invalidInventoryAmount,
        InventoryItemEatSheetError.invalidInedibleAmount,
        InventoryItemEatSheetError.inedibleTooLarge,
      }),
    );
  }

  /// Saves the portion [name] of [amount] with the food and counts it once.
  /// Returns false when saving failed.
  Future<bool> addPortion(String name, double amount) async {
    final item = state.calculator.item;
    final unit = state.nutritionConsumedUnit;
    final label = name.trim();
    final service = ref.read(inventoryServingSuggestionServiceProvider);
    try {
      await service.saveOwnPortion(
        foodFingerprint: item.resolvedFoodFingerprint,
        globalFoodItemId: item.globalFoodItemId,
        amount: amount,
        unit: unit,
        label: label,
        savedAt: ref.read(clockProvider)(),
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Failed to save a portion.',
        name: 'InventoryItemEatSheetController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
    if (!ref.mounted) return true;
    final learned = state.learned;
    final next = withLearned(
      state.copyWith(didEditAmount: true),
      GlobalFoodServingSuggestionSet(
        personalSuggestion: learned.personalSuggestion,
        globalSuggestions: learned.globalSuggestions,
        ownPortions: [
          for (final portion in learned.ownPortions)
            if (portion.label?.trim().toLowerCase() != label.toLowerCase())
              portion,
          ServingSizeSuggestion(amount: amount, unit: unit, label: label),
        ],
      ),
    );
    for (final portion in next.portions) {
      if (portion.name == label) {
        state = withPortion(next, portion);
        return true;
      }
    }
    state = next;
    return true;
  }

  /// Deletes the user's own portion [name] and keeps the amount. Returns
  /// false when deleting failed.
  Future<bool> deletePortion(String name) async {
    final service = ref.read(inventoryServingSuggestionServiceProvider);
    try {
      await service.deleteOwnPortion(
        foodFingerprint: state.calculator.item.resolvedFoodFingerprint,
        label: name,
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Failed to delete a portion.',
        name: 'InventoryItemEatSheetController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
    if (!ref.mounted) return true;
    state = withoutOwnPortion(state, name);
    return true;
  }

  /// Goes back to the amount the page starts with, without an inedible part,
  /// when what is entered cannot be saved: for a food that leaves a meal, so
  /// that input nobody sees does not block the meal.
  void restartUnsavableInput() {
    if (inventoryItemEatErrors(state).isEmpty) return;
    state = withStartAmount(
      withLearned(
        state.copyWith(
          didEditAmount: false,
          inedibleAmountText: '',
          errors: const {},
        ),
        state.learned,
      ),
      initialInventoryAmount,
    );
  }

  /// Sets the inedible amount field text.
  void setInedibleAmountText(String text) {
    state = state.copyWith(
      inedibleAmountText: text,
      errors: _without(const {
        InventoryItemEatSheetError.invalidInedibleAmount,
        InventoryItemEatSheetError.inedibleTooLarge,
      }),
    );
  }

  /// Opens or closes the inedible section.
  void toggleInedible() {
    state = state.copyWith(isInedibleExpanded: !state.isInedibleExpanded);
  }

  /// Opens the inedible part; a second tap keeps it open.
  void openInedible() => state = state.copyWith(isInedibleExpanded: true);

  /// Logs the food on [day] at the current time of day.
  void setLoggedDay(DateTime day) {
    state = state.copyWith(
      loggedAt: loggedAtOnDay(day, now: ref.read(clockProvider)()),
    );
  }

  /// Moves a later day back to today, for what can only be eaten.
  void leavePlanDay() {
    if (state.isPlan) {
      setLoggedDay(state.today);
    }
  }

  /// Sets the meal the food is logged to.
  void setMealType(MealType mealType) {
    state = state.copyWith(mealType: mealType);
  }

  /// Takes what was entered on [before], the page of this food before its
  /// item changed, such as to a new AI level (#763).
  void takeInput(InventoryItemEatSheetState before) {
    state = withInputOf(state, before);
  }

  /// Validates the input for [intent]. [asPlan] plans the food, even on
  /// today, and on today when the day is over; [planDays] plans it on each
  /// of those days. The page keeps the day at its top, also when the input
  /// is rejected and the page stays open.
  InventoryItemEatSubmitOutcome submit(
    InventoryItemEatSheetIntent intent, {
    bool asPlan = false,
    List<DateTime> planDays = const [],
  }) {
    final day =
        planDays.firstOrNull ??
        (asPlan && state.isPastDay ? state.today : null);
    final source = day == null
        ? state
        : state.copyWith(
            loggedAt: loggedAtOnDay(day, now: ref.read(clockProvider)()),
          );
    final errors = inventoryItemEatErrors(source);
    if (errors.isNotEmpty) {
      state = state.copyWith(
        errors: errors,
        isInedibleExpanded:
            state.isInedibleExpanded ||
            errors.contains(InventoryItemEatSheetError.invalidInedibleAmount) ||
            errors.contains(InventoryItemEatSheetError.inedibleTooLarge),
      );
      return const InventoryItemEatRejected();
    }
    return InventoryItemEatSubmitted(
      InventoryItemEatSheetResult(
        intent: intent,
        request: buildInventoryItemEatRequest(
          source,
          isPlan: asPlan,
        ).copyWith(planDays: planDays),
      ),
    );
  }

  Set<InventoryItemEatSheetError> _without(
    Set<InventoryItemEatSheetError> removed,
  ) {
    return state.errors.difference(removed);
  }
}
