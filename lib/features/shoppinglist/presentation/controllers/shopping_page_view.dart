import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_order.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recipe_filter.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_typed_offers.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_ticks_controller.dart';

part 'shopping_page_view.g.dart';

/// Everything the list page shows of the list in the view picked.
///
/// - `scopeCounts`: the open entries of each list, for the switch.
/// - `openCount`: the open entries of the view.
/// - `filter`: the recipe chips and the rows "Im Laden": the open entries of
///   the picked one in the order of adding. A row ticked a moment ago still
///   stands among them.
/// - `atHome`: the same for the tiles of "Zuhause", where a ticked entry is
///   gone at once.
/// - `bought`: the ticked entries by id, without those still among the rows.
typedef ShoppingPageView = ({
  ShoppingListScope scope,
  Map<ShoppingListScope, int> scopeCounts,
  int openCount,
  ShoppingRecipeFilter filter,
  ShoppingRecipeFilter atHome,
  Map<String, ShoppingListItem> bought,
});

/// The entries of the view picked, with ticks that are not saved yet. Loads
/// and fails with the list.
@riverpod
AsyncValue<List<ShoppingListItem>> shoppingViewEntries(Ref ref) {
  final scope = ref.watch(shoppingListScopeControllerProvider);
  final pending = ref.watch(
    shoppingListTicksControllerProvider.select((ticks) => ticks.pendingDone),
  );
  final now = ref.watch(clockProvider)();
  return ref
      .watch(shoppingListControllerProvider)
      .whenData(
        (stored) => [
          for (final item in stored)
            if (scope.shows(item))
              switch (pending[item.id]) {
                null => item,
                final done => item.copyWith(
                  isDone: done,
                  doneAt: done ? now : null,
                ),
              },
        ],
      );
}

/// The open entries of the view in the order of adding, as the rows "Im
/// Laden" show them: one ticked a moment ago still stands among them.
@riverpod
AsyncValue<List<ShoppingListItem>> shoppingViewRows(Ref ref) {
  final justTicked = ref.watch(
    shoppingListTicksControllerProvider.select((ticks) => ticks.justTicked),
  );
  return ref.watch(shoppingViewEntriesProvider).whenData((entries) {
    final byId = {for (final item in entries) item.id: item};
    final rows = openShoppingEntries([
      for (final item in entries)
        if (justTicked.contains(item.id))
          item.copyWith(isDone: false)
        else
          item,
    ]);
    return [for (final row in rows) byId[row.id]!];
  });
}

/// The recipe picked on the chips of the list page; null for all entries. A
/// recipe without a row left is picked no more, so that it does not come
/// back picked when an entry of it does.
@riverpod
class ShoppingRecipePickController extends _$ShoppingRecipePickController {
  @override
  String? build() {
    ref.listen(shoppingViewRowsProvider, (_, rows) {
      final picked = state;
      final items = rows.value;
      if (picked == null || items == null) return;
      if (!items.any((item) => item.recipes.contains(picked))) state = null;
    });
    return null;
  }

  /// Shows the entries of [recipe] alone, or all with null.
  void pick(String? recipe) {
    if (recipe != state) state = recipe;
  }
}

/// The list page as the user sees it. Loads and fails with the list.
@riverpod
AsyncValue<ShoppingPageView> shoppingPageView(Ref ref) {
  final scope = ref.watch(shoppingListScopeControllerProvider);
  final picked = ref.watch(shoppingRecipePickControllerProvider);
  final stored = ref.watch(shoppingListControllerProvider).value ?? const [];
  final entries = ref.watch(shoppingViewEntriesProvider).value ?? const [];
  return ref.watch(shoppingViewRowsProvider).whenData((rows) {
    final ids = {for (final row in rows) row.id};
    return (
      scope: scope,
      scopeCounts: {
        for (final of in ShoppingListScope.values)
          of: stored.where((item) => item.isOpen && of.shows(item)).length,
      },
      openCount: entries.where((item) => item.isOpen).length,
      filter: shoppingRecipeFilter(rows, picked),
      atHome: shoppingRecipeFilter([
        for (final row in rows)
          if (row.isOpen) row,
      ], picked),
      bought: {
        for (final item in entries)
          if (item.isInCart && !ids.contains(item.id)) item.id: item,
      },
    );
  });
}

/// What the tray offers for the typed [text], from the list an addition goes
/// to, the [suggestions] and the catalog in [languageCode].
@riverpod
ShoppingTypedOffers shoppingTrayOffers(
  Ref ref,
  String text, {
  required String languageCode,
  required ShoppingSuggestionList suggestions,
}) {
  final addsPrivate = ref
      .watch(shoppingListScopeControllerProvider)
      .addsPrivate;
  final items = ref.watch(shoppingListControllerProvider).value ?? const [];
  return shoppingTypedOffers(
    text,
    items: [
      for (final item in items)
        if (item.isPrivate == addsPrivate) item,
    ],
    suggestions: suggestions.items,
    catalog: shoppingCatalogIn(languageCode),
  );
}
