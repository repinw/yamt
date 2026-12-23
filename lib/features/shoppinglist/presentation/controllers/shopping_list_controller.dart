import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_subscription.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_item_icon.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_revert.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_schedule.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_entry_actions.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_renewal.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_rewrite_gate.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_saved_lists.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_own_additions_controller.dart';

part 'shopping_list_controller.g.dart';

typedef _Attempt = ({bool retry, ShoppingListRevert? revert});
const ShoppingListRevert _unchanged = {};

/// Owns realtime list state and serialized, optimistic mutations.
@riverpod
class ShoppingListController extends _$ShoppingListController
    with ShoppingListEntryActions {
  final _subscription = ShoppingListSubscription();
  late ShoppingListWriter _writer;
  late DateTime Function() _clock;
  final _addition = const ShoppingListAddition();
  final _rewriteGate = ShoppingListRewriteGate();
  final _renewal = ShoppingListRenewal();

  @override
  Future<List<ShoppingListItem>> build() async {
    final repository = ref.watch(shoppingListRepositoryProvider);
    final writer = _writer = ref.watch(shoppingListWriterProvider);
    listenSelf(reportItemIcons(ref, 'shoppinglist', shoppingKnownIcons));
    _rewriteGate.listen(ref, () => unawaited(processDue()));
    final now = _clock = ref.watch(clockProvider);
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

  @override
  DateTime now() => _clock();

  /// Adds or merges a product, on the household list unless [isPrivate].
  /// [plannedFor] is the planned meal, [recipe] its recipe, [stock] the Vorrat
  /// item it is from.
  Future<bool> addItem({
    required String name,
    String? brand,
    ShoppingPlannedMeal? plannedFor,
    ShoppingStockLink? stock,
    String? recipe,
    int quantity = 1,
    double estimatedUnitPrice = 0,
    bool isPrivate = false,
  }) async {
    final revert = await addItemWithRevert(
      name: name,
      brand: brand,
      plannedFor: plannedFor,
      recipe: recipe,
      stock: stock,
      quantity: quantity,
      estimatedUnitPrice: estimatedUnitPrice,
      isPrivate: isPrivate,
    );
    return revert != null;
  }

  /// Adds or merges a product and returns the change for [revert], or null on
  /// invalid input or a failed save. On the household list unless [isPrivate].
  Future<ShoppingListRevert?> addItemWithRevert({
    required String name,
    String? brand,
    String? note,
    ShoppingPlannedMeal? plannedFor,
    ShoppingStockLink? stock,
    String? recipe,
    int quantity = 1,
    double estimatedUnitPrice = 0,
    bool isPrivate = false,
  }) {
    final input = _addition.parseAddItemInput(
      name: name,
      brand: brand,
      note: note,
      plannedFor: plannedFor,
      recipe: recipe,
      stock: stock,
      quantity: quantity,
      estimatedUnitPrice: estimatedUnitPrice,
      isPrivate: isPrivate,
    );
    if (input == null) return Future.value();
    return _mutateWithRevert(
      (items) => _addition.mergeAddedItems(items, [input], now: now()),
      isAddition: true,
    );
  }

  /// Adds or merges several products in one save, as an import does. Entries
  /// without a name are left out. Returns the change for [revert], or null
  /// when nothing is valid or the save fails.
  Future<ShoppingListRevert?> addItemsWithRevert(
    List<({String name, String? brand, String? note, int quantity})> entries, {
    bool isPrivate = false,
  }) {
    final inputs = _addition.parseImportedInputs(entries, isPrivate: isPrivate);
    if (inputs.isEmpty) return Future.value();
    return _mutateWithRevert(
      (items) => _addition.mergeAddedItems(items, inputs, now: now()),
      isAddition: true,
    );
  }

  /// Keeps the current image of each entry's Vorrat item from [stockImages]
  /// on those entries only (K89). This is no change of the list: it saves
  /// nothing else, leaves the state to the watch and shows no message; after a
  /// failure the next opening tries again.
  Future<void> keepStockImages(Map<String, String> stockImages) async {
    try {
      if (state.isLoading) await future;
      if (!ref.mounted) return;
      final items = state.value ?? const <ShoppingListItem>[];
      final links = shoppingStockImagesToStore(items, stockImages);
      if (links.isEmpty) return;
      await ref
          .read(shoppingListRepositoryProvider)
          .updateStockImages(
            links,
            privateIds: {
              for (final item in items)
                if (item.isPrivate) item.id,
            },
          );
    } on Object catch (error, stack) {
      logShoppingListFailure(error, stack);
    }
  }

  /// Undoes a change recorded by [addItemWithRevert].
  Future<bool> revert(ShoppingListRevert revert) =>
      mutate((items) => applyShoppingListRevert(items, revert));

  /// Applies overdue schedules; runs when the app resumes, when the day
  /// changes, and when the list page opens.
  Future<bool> processDue() => mutate(
    (items) =>
        renewDueShoppingItems(items, ref.read(clockProvider)()) ??
        (_rewriteGate.allows(ref.read(shoppingListRepositoryProvider))
            ? [...items]
            : null),
  );

  @override
  Future<bool> mutate(
    List<ShoppingListItem>? Function(List<ShoppingListItem> items) change, {
    bool isAddition = false,
  }) async => await _mutateWithRevert(change, isAddition: isAddition) != null;

  Future<ShoppingListRevert?> _mutateWithRevert(
    List<ShoppingListItem>? Function(List<ShoppingListItem>) change, {
    bool isAddition = false,
  }) async {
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
          if (isAddition && _bringsAny(items, next)) {
            ref.read(shoppingOwnAdditionsControllerProvider.notifier).note();
          }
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

  /// Whether an entry is on the list in [next] that was not in [items].
  static bool _bringsAny(
    List<ShoppingListItem> items,
    List<ShoppingListItem> next,
  ) {
    final before = {
      for (final item in items)
        if (item.isOpen) item.id,
    };
    return next.any((item) => item.isOpen && !before.contains(item.id));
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
