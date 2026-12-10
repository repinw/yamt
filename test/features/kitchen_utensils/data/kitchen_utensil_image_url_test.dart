import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'firestore_kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_url_memory.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';

import '../../../helpers/memory_app_preferences.dart';

const _photo = 'households/h/kitchen_utensils/pot-1/images/a.jpg';
const _thumb = 'households/h/kitchen_utensils/pot-1/images/a_thumb.jpg';

/// Image store whose download URL lookups can fail or hang.
class _Store implements KitchenUtensilImageStore {
  /// Files that exist, by path.
  final files = <String>{};

  /// Lookups throw this.
  Exception? error;

  /// Lookups never answer.
  bool hang = false;

  int urlCalls = 0;

  @override
  Future<String?> downloadUrl(String path) async {
    urlCalls += 1;
    if (hang) return await Completer<String?>().future;
    if (error case final e?) throw e;
    return files.contains(path) ? 'https://net.test/$path' : null;
  }

  @override
  Future<bool> deleteImage(String path) async => true;

  @override
  Future<Uint8List?> downloadBytes(String path) async => null;

  @override
  Future<String?> uploadBytes({
    required String path,
    required Uint8List bytes,
  }) async => path;
}

class _NoStore implements KitchenUtensilStore {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

FirestoreKitchenUtensilRepository _repository(
  _Store store,
  MemoryAppPreferences preferences,
) {
  return FirestoreKitchenUtensilRepository(
    household: (householdId: 'h', store: _NoStore()),
    sessionShutdownSignal: SessionShutdownSignal(),
    imageStore: store,
    makeThumbnail: (bytes) async => bytes,
    preferences: preferences,
  );
}

void main() {
  group('KitchenUtensilImageUrlMemory', () {
    test('recalls a remembered URL by path, and nothing else', () async {
      final memory = KitchenUtensilImageUrlMemory(MemoryAppPreferences());

      expect(await memory.recall(_photo), isNull);
      await memory.remember(_photo, 'https://a.test/photo');

      expect(await memory.recall(_photo), 'https://a.test/photo');
      expect(await memory.recall(_thumb), isNull);
    });

    test('forgets a URL and keeps the others', () async {
      final memory = KitchenUtensilImageUrlMemory(MemoryAppPreferences());
      await memory.remember(_photo, 'https://a.test/photo');
      await memory.remember(_thumb, 'https://a.test/thumb');

      await memory.forget(_photo);

      expect(await memory.recall(_photo), isNull);
      expect(await memory.recall(_thumb), 'https://a.test/thumb');
    });
  });

  group('imageUrl', () {
    late _Store store;
    late MemoryAppPreferences preferences;
    late KitchenUtensilImageUrlMemory memory;
    late FirestoreKitchenUtensilRepository repository;

    setUp(() {
      store = _Store();
      preferences = MemoryAppPreferences();
      memory = KitchenUtensilImageUrlMemory(preferences);
      repository = _repository(store, preferences);
    });

    test('a remembered thumbnail URL answers without the network', () async {
      await memory.remember(_thumb, 'https://a.test/thumb');
      store.error = Exception('offline');

      expect(await repository.imageUrl(_photo), 'https://a.test/thumb');
      expect(store.urlCalls, 0);
    });

    test('the URL found online is remembered for later', () async {
      store.files.add(_thumb);

      expect(await repository.imageUrl(_photo), 'https://net.test/$_thumb');
      await pumpEventQueue();
      store.error = Exception('offline');

      expect(await repository.imageUrl(_photo), 'https://net.test/$_thumb');
    });

    test('a photo URL found online is remembered when no thumbnail '
        'exists', () async {
      store.files.add(_photo);

      expect(await repository.imageUrl(_photo), 'https://net.test/$_photo');
      await pumpEventQueue();

      expect(await memory.recall(_photo), 'https://net.test/$_photo');
    });

    test('a remembered photo URL gives way to the thumbnail found online, '
        'which is remembered', () async {
      await memory.remember(_photo, 'https://a.test/photo');
      store.files
        ..add(_photo)
        ..add(_thumb);

      expect(await repository.imageUrl(_photo), 'https://net.test/$_thumb');
      await pumpEventQueue();

      expect(await memory.recall(_thumb), 'https://net.test/$_thumb');
    });

    test('a network error returns the remembered photo URL', () async {
      await memory.remember(_photo, 'https://a.test/photo');
      store.error = Exception('offline');

      expect(await repository.imageUrl(_photo), 'https://a.test/photo');
    });

    testWidgets('a hanging network returns the remembered photo URL after 3 '
        'seconds', (tester) async {
      await memory.remember(_photo, 'https://a.test/photo');
      store.hang = true;
      String? url;
      unawaited(repository.imageUrl(_photo).then((value) => url = value));

      await tester.pump(const Duration(milliseconds: 2900));
      expect(url, isNull);
      await tester.pump(const Duration(milliseconds: 200));
      expect(url, 'https://a.test/photo');
    });

    test('a network error without a remembered URL is thrown', () async {
      store.error = Exception('offline');

      await expectLater(repository.imageUrl(_photo), throwsException);
    });

    test('deleteImage forgets the photo and the thumbnail URL', () async {
      await memory.remember(_photo, 'https://a.test/photo');
      await memory.remember(_thumb, 'https://a.test/thumb');

      await repository.deleteImage(_photo);
      await pumpEventQueue();

      expect(await memory.recall(_photo), isNull);
      expect(await memory.recall(_thumb), isNull);
    });
  });
}
