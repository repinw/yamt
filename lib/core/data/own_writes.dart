import 'package:collection/collection.dart';

/// A write of a repository, which the local cache may not show yet.
typedef OwnWrite<T> = ({
  /// The stored documents it replaces. A read that returns one of them ran
  /// before the write was applied; the seal's random nonce makes them unique.
  List<Map<String, dynamic>> replaced,

  /// The stored document it wrote.
  Map<String, dynamic> sealed,

  /// What it wrote, unsealed.
  T value,

  /// The document that [OwnWrites.create] recorded while it may not have
  /// landed yet: until its commit completes or a read shows a document, a
  /// read of none ran before it. `null` after that.
  Map<String, dynamic>? created,
});

/// The writes of one repository instance to its sealed documents, by id.
///
/// A commit is only posted, so a read right after it can overtake it. A read
/// that still returns a document this instance already replaced goes on from
/// what it wrote; any other document wins, because the write landed or
/// another device wrote. So does a read of no document right after a [create],
/// until it landed: only then does no document mean it is gone.
class OwnWrites<T> {
  final _writes = <String, OwnWrite<T>>{};

  /// Records that [sealed] with [value] was written whole.
  void create(String id, Map<String, dynamic> sealed, T value) {
    _writes[id] = (
      replaced: const [],
      sealed: sealed,
      value: value,
      created: sealed,
    );
  }

  /// Records that an update wrote [sealed] with [value], built on the write
  /// [overtaken] ([notAppliedYet] of its read), else on [stored], what that
  /// read returned.
  void update(
    String id, {
    required OwnWrite<T>? overtaken,
    required Map<String, dynamic>? stored,
    required Map<String, dynamic> sealed,
    required T value,
  }) {
    _writes[id] = (
      replaced: overtaken == null
          ? [?stored]
          : [...overtaken.replaced, overtaken.sealed],
      sealed: sealed,
      value: value,
      created: _writes[id]?.created,
    );
  }

  /// The last write of [id] when the read that returned [stored] ran before
  /// that write was applied, else `null`. A read of a document shows that the
  /// create landed.
  OwnWrite<T>? notAppliedYet(String id, Map<String, dynamic>? stored) {
    final write = _writes[id];
    if (write == null) {
      return null;
    }
    if (stored == null) {
      return write.created == null ? null : write;
    }
    if (write.created case final created?) {
      landed(id, created);
    }
    const equality = DeepCollectionEquality();
    return write.replaced.any((old) => equality.equals(old, stored))
        ? write
        : null;
  }

  /// The create that wrote [created] of [id] has landed: from now on a read
  /// of no document means it is gone.
  void landed(String id, Map<String, dynamic> created) {
    final write = _writes[id];
    if (write != null && identical(write.created, created)) {
      _writes[id] = (
        replaced: write.replaced,
        sealed: write.sealed,
        value: write.value,
        created: null,
      );
    }
  }

  /// Forgets the writes of [id]: what they wrote no longer stands.
  void remove(String id) => _writes.remove(id);
}
