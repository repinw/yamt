/// Runs the writes of a repository one after the other.
mixin InventoryItemWriteQueue {
  Future<void> _writeBarrier = Future<void>.value();

  /// Runs [operation] after the writes that were queued before it. A failed
  /// write does not stop the ones behind it.
  Future<T> runExclusiveWrite<T>(Future<T> Function() operation) {
    final queuedOperation = _writeBarrier.then((_) => operation());
    _writeBarrier = queuedOperation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return queuedOperation;
  }
}
