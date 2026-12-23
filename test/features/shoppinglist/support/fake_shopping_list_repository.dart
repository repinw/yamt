import 'dart:async';
import 'dart:collection';

import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

class FakeShoppingListRepository implements ShoppingListRepository {
  new({List<ShoppingListItem>? initialItems, this.onReadAll})
    : _items = List<ShoppingListItem>.from(initialItems ?? const []);

  final Future<List<ShoppingListItem>> Function()? onReadAll;
  final StreamController<List<ShoppingListItem>> _watchController =
      StreamController<List<ShoppingListItem>>.broadcast();
  final Queue<bool> _saveResults = Queue<bool>();
  final Queue<Object> _saveErrors = Queue<Object>();

  List<ShoppingListItem> _items;
  List<ShoppingListItem> savedItems = const <ShoppingListItem>[];
  Duration saveDelay = Duration.zero;

  /// While set, [saveAll] waits for it to complete before it saves: a slow
  /// connection that the test lets answer when it wants.
  Completer<void>? holdSave;
  bool saveAllShouldFail = false;
  bool saveAllShouldThrow = false;
  bool emitRealtimeOnSave = true;

  /// Makes [updateStockImages] throw, as a transaction without a connection.
  bool updateStockImagesShouldThrow = false;

  /// The links of each call of [updateStockImages], in order.
  final List<Map<String, ShoppingStockLink>> stockImageCalls = [];

  /// The private ids of each call of [updateStockImages], in order.
  final List<Set<String>> stockImagePrivateIds = [];

  @override
  bool holdsUnmigratedItems = false;

  @override
  bool privateUnreadable = false;

  @override
  Future<List<ShoppingListItem>> readAll() async {
    if (onReadAll != null) {
      return await onReadAll!();
    }
    return _copyItems();
  }

  @override
  Stream<List<ShoppingListItem>> watchAll() {
    return Stream<List<ShoppingListItem>>.multi((controller) {
      final watchSubscription = _watchController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      unawaited(readAll().then(controller.add, onError: controller.addError));
      controller.onCancel = () {
        unawaited(watchSubscription.cancel());
      };
    });
  }

  @override
  Future<bool> saveAll(List<ShoppingListItem> items) async {
    if (holdSave case final hold?) await hold.future;
    if (saveDelay > Duration.zero) {
      await Future<void>.delayed(saveDelay);
    }
    savedItems = List<ShoppingListItem>.from(items);

    if (_saveErrors.isNotEmpty) {
      final error = _saveErrors.removeFirst();
      if (error case final Error saveError) {
        throw saveError;
      }
      if (error case final Exception saveException) {
        throw saveException;
      }
      throw StateError('Unexpected queued save error: $error');
    }
    if (saveAllShouldThrow) {
      throw StateError('saveAll failed');
    }
    if (_saveResults.isNotEmpty) {
      final result = _saveResults.removeFirst();
      if (result) {
        _items = List<ShoppingListItem>.from(items);
        if (emitRealtimeOnSave) {
          _watchController.add(_copyItems());
        }
      }
      return result;
    }
    if (saveAllShouldFail) {
      return false;
    }

    _items = List<ShoppingListItem>.from(items);
    if (emitRealtimeOnSave) {
      _watchController.add(_copyItems());
    }
    return true;
  }

  @override
  Future<void> updateIcons(
    Map<String, ItemIconToStore> icons, {
    required Set<String> privateIds,
  }) async {
    _items = [
      for (final item in _items)
        if (storedWithIcon(item.toJson(), icons[item.id]) case final json?)
          ShoppingListItem.fromJson(json, isPrivate: item.isPrivate)
        else
          item,
    ];
    if (emitRealtimeOnSave) {
      _watchController.add(_copyItems());
    }
  }

  @override
  Future<void> updateStockImages(
    Map<String, ShoppingStockLink> links, {
    required Set<String> privateIds,
  }) async {
    stockImageCalls.add(Map.of(links));
    stockImagePrivateIds.add(Set.of(privateIds));
    if (updateStockImagesShouldThrow) {
      throw StateError('updateStockImages failed');
    }
    _items = [
      for (final item in _items)
        if (links[item.id] case final link?
            when item.stock?.itemId == link.itemId)
          item.copyWith(stock: link)
        else
          item,
    ];
    if (emitRealtimeOnSave) {
      _watchController.add(_copyItems());
    }
  }

  void emitWatchItems(List<ShoppingListItem> items) {
    _items = List<ShoppingListItem>.from(items);
    _watchController.add(_copyItems());
  }

  void emitWatchError(Object error, [StackTrace? stackTrace]) {
    _watchController.addError(error, stackTrace);
  }

  void enqueueSaveResult({required bool result}) {
    _saveResults.add(result);
  }

  void enqueueSaveError(Object error) {
    _saveErrors.add(error);
  }

  Future<void> dispose() {
    return _watchController.close();
  }

  List<ShoppingListItem> _copyItems() {
    return List<ShoppingListItem>.from(_items);
  }
}
