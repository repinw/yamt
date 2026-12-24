import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';

/// The portions the user named, on the page of a diary entry or plan.
extension DiaryEntryOwnPortions on DiaryEntryDetailsState {
  /// Whether the row of [offered] can be deleted: the user named it, and the
  /// entry does not count it itself, which would keep the row.
  bool canDeletePortion(EatPortion offered) =>
      !(offered.name == entry.portionLabel?.trim() &&
          offered.amount == entry.portionAmount) &&
      _own.any(
        (own) =>
            own.unit == entry.consumedUnit &&
            own.amount == offered.amount &&
            own.label?.trim().toLowerCase() == offered.name.toLowerCase(),
      );

  /// The portion [label] of [amount] among the user's own, in place of one of
  /// that name, counted once.
  DiaryEntryDetailsState withOwnPortion(String label, double amount) {
    final own = ServingSizeSuggestion(
      amount: amount,
      unit: entry.consumedUnit,
      label: label,
    );
    return copyWith(
      food: (item: food?.item, ownPortions: [..._ownWithout(label), own]),
    ).pick(EatPortion(name: label, amount: amount));
  }

  /// Without the user's own portion [label]. When the number counted it, the
  /// amount stays and counts the unit of the entry.
  DiaryEntryDetailsState withoutOwnPortion(String label) {
    final kept = portion?.name == label ? pick(null) : this;
    return kept.copyWith(
      food: (item: food?.item, ownPortions: _ownWithout(label)),
    );
  }

  List<ServingSizeSuggestion> get _own =>
      food?.ownPortions ?? const <ServingSizeSuggestion>[];

  List<ServingSizeSuggestion> _ownWithout(String label) => [
    for (final other in _own)
      if (other.label?.trim().toLowerCase() != label.trim().toLowerCase())
        other,
  ];
}
