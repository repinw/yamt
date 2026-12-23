import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file/file.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

var _managerCount = 0;

/// Gives the running test its own image caches and puts the old ones back at
/// its end, so that no photo, no disk file, and no pending download of an
/// earlier test shows in this one.
///
/// Two things outlive a test: Flutter's `imageCache`, and the singleton
/// `CachedNetworkImageProvider.defaultCacheManager` whose disk cache sits in
/// the shared temp folder. The new manager opens its own cache on the first
/// `getFileStream`, which runs inside the test, never before it.
void useFreshImageCaches() {
  imageCache
    ..clear()
    ..clearLiveImages();
  final before = CachedNetworkImageProvider.defaultCacheManager;
  final fresh = _LazyCacheManager();
  CachedNetworkImageProvider.defaultCacheManager = fresh;
  // No dispose: it waits for real file work, which hangs in a test's fake
  // zone. The cache folder has its own key and the temp folder is cleaned.
  addTearDown(() {
    CachedNetworkImageProvider.defaultCacheManager = before;
    imageCache
      ..clear()
      ..clearLiveImages();
  });
}

/// A cache manager with its own cache key that builds the real [CacheManager]
/// only when the first file is asked for.
class _LazyCacheManager extends Fake implements BaseCacheManager {
  CacheManager? _inner;

  CacheManager get _manager => _inner ??= CacheManager(
    Config('freshTestCache${_managerCount++}_$hashCode'),
  );

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) => _manager.getFileStream(
    url,
    key: key,
    headers: headers,
    withProgress: withProgress,
  );

  @override
  Future<File> getSingleFile(
    String url, {
    String? key,
    Map<String, String>? headers,
  }) => _manager.getSingleFile(url, key: key, headers: headers);

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) => _manager.getFileFromCache(key, ignoreMemCache: ignoreMemCache);

  @override
  Future<FileInfo?> getFileFromMemory(String key) =>
      _manager.getFileFromMemory(key);

  @override
  Future<File> putFile(
    String url,
    Uint8List fileBytes, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) => _manager.putFile(
    url,
    fileBytes,
    key: key,
    eTag: eTag,
    maxAge: maxAge,
    fileExtension: fileExtension,
  );

  @override
  Future<void> removeFile(String key) => _manager.removeFile(key);

  @override
  Future<void> emptyCache() => _manager.emptyCache();

  @override
  Future<void> dispose() async {
    await _inner?.dispose();
  }
}
