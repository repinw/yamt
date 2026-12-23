import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory storage for the photo repository tests, with switches for slow
/// and failing network calls.
class PhotoStorageFake extends Fake implements FirebaseStorage {
  /// The stored files by path.
  final files = <String, Uint8List>{};

  /// The paths that were stored, in order.
  final uploadedPaths = <String>[];

  /// The paths that were deleted, in order.
  final deletedPaths = <String>[];

  /// Uploads to paths ending in this suffix fail.
  String? failingSuffix;

  /// Deletes of paths ending in this suffix fail.
  String? failingDeleteSuffix;

  /// The next upload fails with this, once.
  Exception? uploadErrorOnce;

  /// When set, uploads to paths ending in [gatedSuffix] wait for it.
  Completer<void>? uploadGate;

  /// See [uploadGate].
  String? gatedSuffix;

  /// Loading the bytes of a file throws this.
  Exception? getDataError;

  /// When set, loading the bytes of a file waits for it.
  Completer<void>? getDataGate;

  /// How often bytes were loaded.
  int getDataCalls = 0;

  /// How many byte loads run at the same time, at most.
  int maxGetDataInFlight = 0;

  int _getDataInFlight = 0;

  /// Download URL lookups throw this.
  Exception? urlError;

  /// Download URL lookups never answer.
  bool urlHang = false;

  /// How often a download URL was asked for.
  int urlCalls = 0;

  /// The URL this storage hands out for [path].
  static String urlOf(String path) => 'https://net.test/$path';

  @override
  Reference ref([String? path]) => _Ref(this, path ?? '');
}

class _Ref extends Fake implements Reference {
  new(this._storage, this.fullPath);

  final PhotoStorageFake _storage;

  @override
  final String fullPath;

  @override
  UploadTask putData(Uint8List data, [SettableMetadata? metadata]) {
    if (_storage.failingSuffix case final suffix?
        when fullPath.endsWith(suffix)) {
      throw FirebaseException(plugin: 'storage', code: 'unavailable');
    }
    return _Task(() async {
      if (_storage.uploadErrorOnce case final error?) {
        _storage.uploadErrorOnce = null;
        throw error;
      }
      if (_storage.uploadGate case final gate?
          when fullPath.endsWith(_storage.gatedSuffix ?? '')) {
        await gate.future;
      }
      _storage.uploadedPaths.add(fullPath);
      _storage.files[fullPath] = data;
    }());
  }

  @override
  Future<void> delete() async {
    if (_storage.failingDeleteSuffix case final suffix?
        when fullPath.endsWith(suffix)) {
      throw FirebaseException(plugin: 'storage', code: 'unavailable');
    }
    if (_storage.files.remove(fullPath) == null) {
      throw FirebaseException(plugin: 'storage', code: 'object-not-found');
    }
    _storage.deletedPaths.add(fullPath);
  }

  @override
  Future<String> getDownloadURL() async {
    _storage.urlCalls += 1;
    if (_storage.urlHang) return await Completer<String>().future;
    if (_storage.urlError case final error?) throw error;
    if (!_storage.files.containsKey(fullPath)) {
      throw FirebaseException(plugin: 'storage', code: 'object-not-found');
    }
    return PhotoStorageFake.urlOf(fullPath);
  }

  @override
  Future<Uint8List?> getData([int maxSize = 10485760]) async {
    _storage
      ..getDataCalls += 1
      .._getDataInFlight += 1;
    if (_storage._getDataInFlight > _storage.maxGetDataInFlight) {
      _storage.maxGetDataInFlight = _storage._getDataInFlight;
    }
    try {
      await _storage.getDataGate?.future;
      if (_storage.getDataError case final error?) throw error;
      final data = _storage.files[fullPath];
      if (data == null) {
        throw FirebaseException(plugin: 'storage', code: 'object-not-found');
      }
      return data;
    } finally {
      _storage._getDataInFlight -= 1;
    }
  }
}

/// Like the SDK task, a Future that completes when the upload is done.
class _Task extends Fake implements UploadTask {
  new(this._done);

  final Future<void> _done;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(TaskSnapshot value) onValue, {
    Function? onError,
  }) => _done.then((_) => onValue(_Snapshot()), onError: onError);
}

class _Snapshot extends Fake implements TaskSnapshot;
