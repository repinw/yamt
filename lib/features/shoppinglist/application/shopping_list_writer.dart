import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

part 'shopping_list_writer.g.dart';

/// Replaces the whole stored list; true when it was stored.
typedef ShoppingListSave = Future<bool> Function(List<ShoppingListItem> items);

/// The one writer of the shopping list: every save replaces the whole list,
/// so all of them run one after the other in this queue, and the listeners
/// get each saved list at once, before the next save starts.
class ShoppingListWriter {
  /// Creates the writer that saves through [_repository].
  new(this._repository);

  final ShoppingListRepository _repository;
  final _queue = SerializedMutationQueue();
  final _listeners = <void Function(List<ShoppingListItem>)>[];
  int _saves = 0;
  List<ShoppingListItem>? _lastSaved;

  /// How many lists this writer has stored.
  int get saves => _saves;

  /// The list that the last save stored; null before the first one.
  List<ShoppingListItem>? get lastSaved => _lastSaved;

  /// Calls [onSaved] with every list that was stored. Returns the call that
  /// removes it.
  void Function() addListener(void Function(List<ShoppingListItem>) onSaved) {
    _listeners.add(onSaved);
    return () => _listeners.remove(onSaved);
  }

  /// Runs [operation] after the earlier ones and passes its result or error
  /// on; a failed operation does not stop the ones after it. [operation]
  /// saves through the `save` it gets.
  Future<T> run<T>(Future<T> Function(ShoppingListSave save) operation) =>
      _queue.enqueue(() => operation(_save));

  /// Reads the stored list, lets [change] return the list to store (null:
  /// nothing to store) and stores it. A save that ran since the read began
  /// makes the read again, so [change] never works on a list that this
  /// writer has already replaced. Throws when the list cannot be read or
  /// stored.
  Future<void> edit(
    List<ShoppingListItem>? Function(List<ShoppingListItem> stored) change,
  ) async {
    final savesAtRead = _saves;
    final read = await _repository.readAll();
    await run((save) async {
      final stored = savesAtRead == _saves ? read : await _repository.readAll();
      final next = change(stored);
      if (next == null) return;
      if (!await save(next)) {
        throw StateError('The shopping list could not be saved.');
      }
    });
  }

  Future<bool> _save(List<ShoppingListItem> items) async {
    final saved = await _repository.saveAll(items);
    if (saved) {
      _saves++;
      _lastSaved = items;
      for (final onSaved in List.of(_listeners)) {
        onSaved(items);
      }
    }
    return saved;
  }
}

/// The writer of the household's and the user's shopping list.
@riverpod
ShoppingListWriter shoppingListWriter(Ref ref) =>
    ShoppingListWriter(ref.watch(shoppingListRepositoryProvider));
