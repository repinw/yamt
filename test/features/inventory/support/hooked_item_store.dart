import 'package:yamt/features/inventory/data/inventory_item_repository.dart';

/// The real store on the fake Firestore; it can run something before a
/// transaction (another device writes meanwhile) and fail the way an offline
/// transaction does.
class HookedItemStore
    implements InventoryItemStore, InventoryItemStoredUpdateStore {
  new(this._inner);

  final FirestoreInventoryItemStore _inner;
  Future<void> Function(String id)? beforeUpdate;
  bool offline = false;
  final List<String> written = <String>[];
  final List<String> wholeSaves = <String>[];

  @override
  Future<bool> updateStored({
    required String householdId,
    required String id,
    required Map<String, dynamic>? Function(Map<String, dynamic> stored) change,
  }) async {
    await beforeUpdate?.call(id);
    if (offline) throw StateError('offline');
    final done = await _inner.updateStored(
      householdId: householdId,
      id: id,
      change: change,
    );
    if (done) written.add(id);
    return done;
  }

  @override
  Future<Set<String>> updateStoredEach({
    required String householdId,
    required Iterable<String> ids,
    required Map<String, dynamic>? Function(
      String id,
      Map<String, dynamic> stored,
    )
    change,
  }) async {
    for (final id in ids) {
      await beforeUpdate?.call(id);
    }
    if (offline) throw StateError('offline');
    return await _inner.updateStoredEach(
      householdId: householdId,
      ids: ids,
      change: (id, stored) {
        final next = change(id, stored);
        if (next != null) written.add(id);
        return next;
      },
    );
  }

  @override
  Future<List<InventoryItemDocument>> readAll({required String householdId}) =>
      _inner.readAll(householdId: householdId);

  @override
  Future<List<InventoryItemDocument>> readAllLocal({
    required String householdId,
  }) => _inner.readAllLocal(householdId: householdId);

  @override
  Stream<List<InventoryItemDocument>> watchAll({required String householdId}) =>
      _inner.watchAll(householdId: householdId);

  @override
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  }) {
    wholeSaves.add(id);
    return _inner.save(householdId: householdId, id: id, data: data);
  }

  @override
  Future<bool> delete({required String householdId, required String id}) =>
      _inner.delete(householdId: householdId, id: id);

  @override
  Future<bool> upsertAll({
    required String householdId,
    required Map<String, Map<String, dynamic>> documentsById,
  }) =>
      _inner.upsertAll(householdId: householdId, documentsById: documentsById);
}
