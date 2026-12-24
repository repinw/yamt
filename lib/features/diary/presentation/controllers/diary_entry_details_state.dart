import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_edits.dart';
import 'package:yamt/features/diary/application/diary_entry_food_service.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/eat_portions.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/unweighed_piece_entry.dart';

/// Room for the rounding of amounts that are compared.
const _tolerance = 0.001;

/// Room between an amount and a count of portions in tenths, as the diary row
/// allows it.
const _countTolerance = 0.051;

/// A logged entry moved to another meal or day, or counted in another
/// portion: the entry before and the changed one to save.
typedef DiaryEntryMove = ({CalorieEntry previous, CalorieEntry updated});

/// State of the diary entry details page: the logged entry, and the number
/// and counted portion in the dock, which save only on confirm.
@immutable
class DiaryEntryDetailsState {
  /// Creates the state.
  const new({
    required this.entry,
    required this.amountText,
    required this.today,
    this.portion,
    this.food,
    this.isPlan = false,
  });

  /// The state of [entry] as it is stored: counted in its portion when the
  /// amount is a number of them in tenths, else in its unit.
  factory stored(CalorieEntry entry, DateTime today, {bool isPlan = false}) {
    final counted = _storedPortion(entry);
    final count = counted == null ? null : _countOf(entry, counted);
    return DiaryEntryDetailsState(
      entry: entry,
      amountText: diaryEntryAmountText(count ?? entry.consumedAmount),
      portion: count == null ? null : counted,
      today: today,
      isPlan: isPlan,
    );
  }

  /// The logged entry as stored, or as a move is saving it.
  final CalorieEntry entry;

  /// Text of the number, with a decimal point or comma.
  final String amountText;

  /// The portion the number counts, or null when it counts the unit of the
  /// entry.
  final EatPortion? portion;

  /// The Vorrat item and the own portions of the food, or null while they are
  /// read.
  final DiaryEntryFood? food;

  /// The current day, the last one an entry can move to.
  final DateTime today;

  /// Whether [entry] is a plan, which has taken no stock.
  final bool isPlan;

  /// Whether the eaten amount can change. A bundle counts portions of a meal
  /// or several foods, so it shows its amount only.
  bool get canEditAmount => canEditCalorieEntryAmount(entry);

  /// Whether the entry counts pieces whose weight nobody knows, so it has no
  /// other unit and no other portion.
  bool get countsUnweighedPieces => isUnweighedPieceEntry(entry);

  /// The entered amount in the unit of the entry, or null when the number is
  /// not above zero.
  ///
  /// The number shows the stored amount rounded, so a number that stands for
  /// it means the stored amount.
  double? get amount {
    final number = parsePositiveDecimalInput(amountText);
    if (number == null) {
      return null;
    }
    final counted = portion;
    final storedCount = counted == null
        ? entry.consumedAmount
        : _countOf(entry, counted);
    if (storedCount != null &&
        number ==
            parsePositiveDecimalInput(diaryEntryAmountText(storedCount))) {
      return entry.consumedAmount;
    }
    return (number * (counted?.amount ?? 1) * 1000).round() / 1000;
  }

  /// Whether the entered number cannot be saved.
  bool get hasAmountError => canEditAmount && amount == null;

  /// Amount to save, or null when the entered amount is the stored one or
  /// not valid.
  double? get changedAmount {
    final entered = amount;
    return !canEditAmount || entered == entry.consumedAmount ? null : entered;
  }

  /// Whether the number counts a portion other than the stored one. Counting
  /// the same amount in the unit of the entry is no change.
  bool get isPortionChanged =>
      canEditAmount && portion != null && portion != _storedPortion(entry);

  /// Whether the entry differs from the stored one.
  bool get isChanged =>
      changedAmount != null || isPortionChanged || hasAmountError;

  /// The item of the entry's food when it lies in the Vorrat. Food made only
  /// to be eaten never did: it limits nothing and offers no portion.
  InventoryItem? get _vorratItem {
    final item = food?.item;
    return item == null || item.neverStocked ? null : item;
  }

  /// The most the amount can be: what the entry holds plus what its Vorrat
  /// item has left. Null when no stock follows the amount, as on a plan.
  double? get maxAmount {
    final item = _vorratItem;
    final reserved = entry.sourceInventoryAmountToRestore;
    if (isPlan ||
        item == null ||
        reserved == null ||
        !entry.canRestoreToInventory ||
        !inventoryItemUsesFixedCalorieUnit(item)) {
      return null;
    }
    // A pack that ran short gave less stock than was eaten.
    return math.max(entry.consumedAmount, reserved.toDouble()) +
        item.availableAmount;
  }

  /// Whether more is entered than the entry and its item hold.
  bool get isOverStock {
    final max = maxAmount;
    final entered = amount;
    return max != null && entered != null && entered > max + _tolerance;
  }

  /// Whether the entry can be saved.
  bool get canSave => !hasAmountError && !isOverStock;

  /// The entry with the entered amount's portion, but its stored amount.
  CalorieEntry get counted => changedAmount == null && !isPortionChanged
      ? entry
      : entry.copyWith(
          portionAmount: portion?.amount,
          portionLabel: portion?.name,
        );

  /// [entry] with its totals at the entered amount, as saving would store
  /// it.
  CalorieEntry get preview {
    final changed = changedAmount;
    if (changed == null) {
      return counted;
    }
    return rescaleCalorieEntry(counted, amount: changed, now: entry.updatedAt);
  }

  /// The portions of the list: the one the entry counted, the user's own, and
  /// those of the Vorrat item, never a package.
  List<EatPortion> portions(EatPortionNames names) {
    final stored = _storedPortion(entry);
    final portions = <EatPortion>[?stored];
    final ownNames = <String>{};
    for (final own in food?.ownPortions ?? const <ServingSizeSuggestion>[]) {
      final name = own.label?.trim() ?? '';
      if (name.isEmpty || own.unit != entry.consumedUnit) {
        continue;
      }
      ownNames.add(name.toLowerCase());
      final portion = EatPortion(name: name, amount: own.amount);
      if (!portions.contains(portion)) {
        portions.add(portion);
      }
    }
    for (final portion in _itemPortions(names)) {
      if (!ownNames.contains(portion.name.toLowerCase()) &&
          !portions.contains(portion)) {
        portions.add(portion);
      }
    }
    return portions;
  }

  List<EatPortion> _itemPortions(EatPortionNames names) {
    final item = _vorratItem;
    if (item == null) {
      return const [];
    }
    final offered = eatPortions(
      item: item,
      learned: const GlobalFoodServingSuggestionSet.empty(),
      names: names,
      packageSize: null,
      countsPieces: item.amountUnit == InventoryAmountUnit.piece,
    );
    return offered.unit == entry.consumedUnit ? offered.portions : const [];
  }

  /// Copy with the given fields replaced.
  DiaryEntryDetailsState copyWith({
    CalorieEntry? entry,
    String? amountText,
    EatPortion? Function()? portion,
    DiaryEntryFood? food,
  }) {
    return DiaryEntryDetailsState(
      entry: entry ?? this.entry,
      amountText: amountText ?? this.amountText,
      portion: portion == null ? this.portion : portion(),
      food: food ?? this.food,
      today: today,
      isPlan: isPlan,
    );
  }

  /// The number counting [picked] once, or with null the unit of the entry,
  /// for the same amount.
  DiaryEntryDetailsState pick(EatPortion? picked) {
    if (picked != null) {
      return copyWith(amountText: '1', portion: () => picked);
    }
    final entered = amount;
    return copyWith(
      amountText: entered == null ? null : diaryEntryAmountText(entered),
      portion: () => null,
    );
  }

  /// The portion [label] of [amount] among the user's own, in place of one of
  /// that name, counted once.
  DiaryEntryDetailsState withOwnPortion(String label, double amount) {
    final current = food;
    final own = ServingSizeSuggestion(
      amount: amount,
      unit: entry.consumedUnit,
      label: label,
    );
    return copyWith(
      food: (
        item: current?.item,
        ownPortions: [
          for (final other
              in current?.ownPortions ?? const <ServingSizeSuggestion>[])
            if (other.label?.trim().toLowerCase() != label.trim().toLowerCase())
              other,
          own,
        ],
      ),
    ).pick(EatPortion(name: label, amount: amount));
  }

  static EatPortion? _storedPortion(CalorieEntry entry) {
    final name = entry.portionLabel?.trim() ?? '';
    final amount = entry.portionAmount;
    return name.isEmpty || amount == null || amount <= 0
        ? null
        : EatPortion(name: name, amount: amount);
  }

  /// How many of [portion] the stored amount is, in tenths, or null when it
  /// is no such number.
  static double? _countOf(CalorieEntry entry, EatPortion portion) {
    final count = (entry.consumedAmount / portion.amount * 10).round() / 10;
    return count > 0 &&
            (entry.consumedAmount - count * portion.amount).abs() <=
                _countTolerance
        ? count
        : null;
  }
}

/// Text of [amount] in the number, with at most two decimals and no trailing
/// zeros.
String diaryEntryAmountText(double amount) {
  final fixed = amount.toStringAsFixed(2);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}
