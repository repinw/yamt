import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_subscription.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_revert.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_schedule.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_renewal.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_rewrite_gate.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_saved_lists.dart';

part 'shopping_list_controller.g.dart';

typedef _Attempt = ({bool retry, ShoppingListRevert? revert});
const ShoppingListRevert _unchanged = {};

/// Owns realtime list state and serialized, optimistic mutations.
@riverpod
class ShoppingListController extends _$ShoppingListController {
  final _subscription = ShoppingListSubscription();
  late ShoppingListWriter _writer;
  final _addition = const ShoppingListAddition();
  final _rewriteGate = ShoppingListRewriteGate();
  final _renewal = ShoppingListRenewal();

  @override
  Future<List<ShoppingListItem>> build() async {
    final repository = ref.watch(shoppingListRepositoryProvider);
    final writer = _writer = ref.watch(shoppingListWriterProvider);
    _rewriteGate.listen(ref, () => unawaited(processDue()));
    final now = ref.watch(clockProvider);
    _renewal.start(ref, now: now, onMayBeDue: () => unawaited(processDue()));
    ref.onDispose(() => unawaited(_subscription.cancel()));
    final savesAtStart = writer.saves;
    final start = await _subscription.start(
      repository,
      onData: _onData,
      onError: _onError,
    );
    if (start == null) throw StateError('The shopping list never arrived.');
    if (!ref.mounted) return start.items;
    final stored = await renewStoredShoppingList(
      writer: writer,
      savesAtStart: savesAtStart,
      snapshot: start.items,
      mayStore: start.mayStore,
      now: now(),
      mayRewrite: _rewriteGate.allows(repository),
      privateUnreadable: repository.privateUnreadable,
    );
    // Listens only now: the save above is this build's own result.
    if (ref.mounted) ref.onDispose(writer.addListener(_onSaved));
    return stored;
  }

  /// Reloads the current list.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Adds or merges a product, on the household list unless [isPrivate].
  /// [plannedFor] is the planned meal, [stock] the Vorrat item it is from.
  Future<bool> addItem({
    required String name,
    String? brand,
    ShoppingPlannedMeal? plannedFor,
    ShoppingStockLink? stock,
    int quantity = 1,
    double estimatedUnitPrice = 0,
    bool isPrivate = false,
  }) async {
    final revert = await addItemWithRevert(
      name: name,
      brand: brand,
      plannedFor: plannedFor,
      stock: stock,
      quantity: quantity,
      estimatedUnitPrice: estimatedUnitPrice,
      isPrivate: isPrivate,
    );
    return revert != null;
  }

  /// Adds or merges a product and returns the change for [revert], or null
  /// when the input is invalid or the save fails. It goes on the household
  /// list unless [isPrivate].
  Future<ShoppingListRevert?> addItemWithRevert({
    required String name,
    String? brand,
    String? note,
    ShoppingPlannedMeal? plannedFor,
    ShoppingStockLink? stock,
    int quantity = 1,
    double estimatedUnitPrice = 0,
    bool isPrivate = false,
  }) {
    final input = _addition.parseAddItemInput(
      name: name,
      brand: brand,
      note: note,
      plannedFor: plannedFor,
      stock: stock,
      quantity: quantity,
      estimatedUnitPrice: estimatedUnitPrice,
      isPrivate: isPrivate,
    );
    if (input == null) return Future.value();
    return _mutateWithRevert(
      (items) => _addition.mergeAddedItems(items, [input]),
    );
  }

  /// Adds or merges several products in one save, as an import does. Entries
  /// without a name are left out. Returns the change for [revert], or null
  /// when nothing is valid or the save fails.
  Future<ShoppingListRevert?> addItemsWithRevert(
    List<({String name, String? brand, String? note, int quantity})> entries, {
    bool isPrivate = false,
  }) {
    final inputs = [
      for (final entry in entries)
        ?_addition.parseAddItemInput(
          name: entry.name,
          brand: entry.brand,
          note: entry.note,
          quantity: entry.quantity,
          estimatedUnitPrice: 0,
          isPrivate: isPrivate,
        ),
    ];
    if (inputs.isEmpty) return Future.value();
    return _mutateWithRevert(
      (items) => _addition.mergeAddedItems(items, inputs),
    );
  }

  /// Sets the kept image of each entry tied to a Vorrat item to that item's
  /// current one in [stockImages] (by item id).
  Future<bool> keepStockImages(Map<String, String> stockImages) =>
      _mutate((items) => shoppingItemsWithStockImages(items, stockImages));

  /// Undoes a change recorded by [addItemWithRevert].
  Future<bool> revert(ShoppingListRevert revert) => revertAll([revert]);

  /// Undoes the changes in [reverts], newest first, in one save.
  Future<bool> revertAll(List<ShoppingListRevert> reverts) => _mutate(
    (items) =>
        reverts.fold<List<ShoppingListItem>>(items, applyShoppingListRevert),
  );

  /// Removes a list entry while retaining favorite and schedule settings.
  Future<bool> removeItem(String id) =>
      _mutate((items) => removeShoppingItems(items, (item) => item.id == id));

  /// Increases the requested quantity.
  Future<bool> incrementQuantity(String id) => _update(
    id,
    (item) => item.copyWith(quantity: item.quantity + 1, isArchived: false),
  );

  /// Reduces the requested quantity, down to one.
  Future<bool> decrementQuantity(String id) => _update(
    id,
    (item) => item.copyWith(quantity: (item.quantity - 1).clamp(1, 999999)),
  );

  /// Puts an entry into the cart or back onto the list; its quantity stays.
  Future<bool> setDone(String id, {required bool done}) =>
      _update(id, (item) => item.copyWith(isDone: done));

  /// Takes the entries in the cart that [shows] lets through off the list;
  /// saved products stay saved.
  Future<bool> finishTrip({bool Function(ShoppingListItem item)? shows}) =>
      _mutate(
        (items) => removeShoppingItems(
          items,
          (item) => item.isInCart && (shows?.call(item) ?? true),
        ),
      );

  /// Toggles persistence in the favorites section.
  Future<bool> toggleFavorite(String id) =>
      _update(id, (item) => item.copyWith(isFavorite: !item.isFavorite));

  /// Configures recurrence; zero disables it.
  Future<bool> setSchedule(
    String id, {
    required int days,
    required int quantity,
    DateTime? firstDue,
  }) {
    if (days < 0 || days > 365 || quantity < 1 || quantity > 999) {
      return Future.value(false);
    }
    return _update(
      id,
      (item) => configureShoppingSchedule(
        item,
        days: days,
        quantity: quantity,
        firstDue: firstDue,
        now: ref.read(clockProvider)(),
      ),
    );
  }

  /// Re-adds a saved product without duplicating an existing active entry,
  /// with [quantity] when given, else with the one it comes back with.
  Future<bool> addSavedItem(String id, {int? quantity}) =>
      _update(id, (item) => reAddSavedShoppingItem(item, quantity: quantity));

  /// Applies overdue schedules; runs when the app resumes, when the day
  /// changes, and when the list page opens.
  Future<bool> processDue() => _mutate(
    (items) =>
        renewDueShoppingItems(items, ref.read(clockProvider)()) ??
        (_rewriteGate.allows(ref.read(shoppingListRepositoryProvider))
            ? [...items]
            : null),
  );

  Future<bool> _update(
    String id,
    ShoppingListItem Function(ShoppingListItem) update,
  ) => _mutate((items) {
    if (!items.any((item) => item.id == id)) return null;
    return [
      for (final item in items)
        if (item.id == id) update(item) else item,
    ];
  });

  Future<bool> _mutate(
    List<ShoppingListItem>? Function(List<ShoppingListItem>) change,
  ) async => await _mutateWithRevert(change) != null;

  Future<ShoppingListRevert?> _mutateWithRevert(
    List<ShoppingListItem>? Function(List<ShoppingListItem>) change,
  ) async {
    try {
      while (ref.mounted) {
        // Waits for a build outside the queue: the build saves through it.
        if (state.isLoading) await future;
        final writer = _writer;
        final attempt = await writer.run<_Attempt>((save) async {
          // A reload or a new writer came in between: start again.
          if (state.isLoading || !identical(writer, _writer)) {
            return (retry: true, revert: null);
          }
          // An error after data keeps the last list; none: the build failed.
          final items = state.value;
          if (items == null) return (retry: false, revert: null);
          final next = change(items);
          if (next == null) return (retry: false, revert: _unchanged);
          state = AsyncData(next);
          var saved = false;
          try {
            saved = await save(next);
          } finally {
            if (!saved && ref.mounted) state = AsyncData(items);
          }
          return (
            retry: false,
            revert: saved ? shoppingListRevertOf(items, next) : null,
          );
        });
        if (!attempt.retry) return attempt.revert;
      }
    } on Object catch (error, stack) {
      logShoppingListFailure(error, stack);
    }
    return null;
  }

  void _onSaved(List<ShoppingListItem> saved) {
    if (!ref.mounted) return;
    final current = state.asData?.value ?? const <ShoppingListItem>[];
    state = AsyncData(
      ref.read(shoppingListRepositoryProvider).privateUnreadable
          ? keepPrivateEntries(saved, current)
          : saved,
    );
  }

  void _onData(List<ShoppingListItem> items) {
    if (ref.mounted) state = AsyncData(items);
  }

  void _onError(Object error, StackTrace stack) {
    if (ref.mounted) state = AsyncError(error, stack);
  }
}
