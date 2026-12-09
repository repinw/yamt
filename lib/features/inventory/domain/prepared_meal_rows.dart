import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

/// The rows of a Vorrat meal that no food fills: open rows, which keep the
/// meal from being eaten, and ignored rows, which the cook left out but can
/// still fill or open again.
extension PreparedMealRows on PreparedMeal {
  /// The meal without the open or ignored [row]. [rest], the part of the
  /// row that a food did not cover, takes its place in the same list. Null
  /// when the meal has no such row.
  PreparedMeal? withoutRow(String row, {String? rest}) {
    if (_replaced(pendingRecipeIngredients, row, rest) case (final open, _)) {
      return copyWith(pendingRecipeIngredients: open);
    }
    if (_replaced(ignoredPendingRecipeIngredients, row, rest) case (
      final ignored,
      _,
    )) {
      return copyWith(ignoredPendingRecipeIngredients: ignored);
    }
    return null;
  }

  /// For each of [itemIds], in order, the index in [components] of the food it
  /// continues. A pin in [pinned] at the same position names that food, when
  /// it is a food of the same Vorrat item that no other pin took; every other
  /// id continues the first food of its item that no earlier id took, unless
  /// [added] marks its position as a food that joins the meal. Null where the
  /// id adds a food, because it is marked so or the meal holds no more foods
  /// of that item. A Vorrat item can be several foods of a meal, one per row
  /// it fills.
  List<int?> componentIndexesFor(
    Iterable<String> itemIds, {
    List<int?> pinned = const <int?>[],
    List<bool> added = const <bool>[],
  }) {
    final ids = itemIds.toList();
    final indexes = List<int?>.filled(ids.length, null);
    final taken = <int>{};
    for (final (position, pin) in pinned.indexed) {
      if (position < ids.length &&
          pin != null &&
          pin >= 0 &&
          pin < components.length &&
          components[pin].inventoryItemId == ids[position] &&
          taken.add(pin)) {
        indexes[position] = pin;
      }
    }
    for (final (position, itemId) in ids.indexed) {
      if (indexes[position] != null ||
          (position < added.length && added[position])) {
        continue;
      }
      final index = components.indexed
          .where(
            (entry) =>
                entry.$2.inventoryItemId == itemId && !taken.contains(entry.$1),
          )
          .firstOrNull
          ?.$1;
      if (index != null) {
        taken.add(index);
        indexes[position] = index;
      }
    }
    return indexes;
  }

  /// The meal with the rows an edit leaves, for an edit that keeps a food of
  /// [inputItemIds] per id, in order, as [componentIndexesFor] pairs them with
  /// [pinned] and [added]: the foods no id continues open their rows again,
  /// and the open or ignored [deletedRows] are gone.
  PreparedMeal withEditedInputs({
    required List<String> inputItemIds,
    required List<String> deletedRows,
    List<int?> pinned = const <int?>[],
    List<bool> added = const <bool>[],
  }) {
    final kept = componentIndexesFor(
      inputItemIds,
      pinned: pinned,
      added: added,
    ).nonNulls.toSet();
    return _withRowsOpened(
      leaving: [
        for (var index = 0; index < components.length; index += 1)
          if (!kept.contains(index)) components[index],
      ],
      deletedRows: deletedRows,
    );
  }

  PreparedMeal _withRowsOpened({
    required List<PreparedMealComponent> leaving,
    required List<String> deletedRows,
  }) {
    var next = copyWith(
      pendingRecipeIngredients: [
        ...pendingRecipeIngredients,
        for (final component in leaving) component.openRow,
      ],
    );
    for (final row in deletedRows) {
      next = next.withoutRow(row) ?? next;
    }
    return next;
  }

  /// The meal with the open [row] ignored, or null when no such row is open.
  PreparedMeal? withRowIgnored(String row) {
    if (_replaced(pendingRecipeIngredients, row, null) case (
      final open,
      final stored,
    )) {
      return copyWith(
        pendingRecipeIngredients: open,
        ignoredPendingRecipeIngredients: [
          ...ignoredPendingRecipeIngredients,
          stored,
        ],
      );
    }
    return null;
  }

  /// The meal with the ignored [row] open again, or null when no such row
  /// is ignored.
  PreparedMeal? withRowOpened(String row) {
    if (_replaced(ignoredPendingRecipeIngredients, row, null) case (
      final ignored,
      final stored,
    )) {
      return copyWith(
        pendingRecipeIngredients: [...pendingRecipeIngredients, stored],
        ignoredPendingRecipeIngredients: ignored,
      );
    }
    return null;
  }
}

/// [rows] with the first entry that reads [row] replaced by [rest], or
/// left out without one, and that entry as it was stored. Null when [rows]
/// has no such entry.
(List<String>, String)? _replaced(List<String> rows, String row, String? rest) {
  final trimmed = row.trim();
  final index = rows.indexWhere((entry) => entry.trim() == trimmed);
  if (index < 0) {
    return null;
  }
  return ([...rows.take(index), ?rest, ...rows.skip(index + 1)], rows[index]);
}
