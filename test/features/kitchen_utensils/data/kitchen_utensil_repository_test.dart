import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'firestore_kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

import '../../../helpers/memory_app_preferences.dart';

class _FakeKitchenUtensilStore implements KitchenUtensilStore {
  List<KitchenUtensilDocument> documents = const <KitchenUtensilDocument>[];
  Exception? watchAllError;
  Map<String, dynamic>? lastUpsertData;
  String? lastHouseholdId;
  String? lastUtensilId;
  bool shouldWriteSucceed = true;

  @override
  Future<List<KitchenUtensilDocument>> readAll({
    required String householdId,
  }) async {
    lastHouseholdId = householdId;
    return documents;
  }

  @override
  Stream<List<KitchenUtensilDocument>> watchAll({
    required String householdId,
  }) async* {
    lastHouseholdId = householdId;
    final error = watchAllError;
    if (error != null) {
      throw error;
    }
    yield documents;
  }

  @override
  Future<bool> upsert({
    required String householdId,
    required String utensilId,
    required Map<String, dynamic> data,
  }) async {
    lastHouseholdId = householdId;
    lastUtensilId = utensilId;
    lastUpsertData = data;
    return shouldWriteSucceed;
  }

  @override
  Future<bool> delete({
    required String householdId,
    required String utensilId,
  }) async {
    lastHouseholdId = householdId;
    lastUtensilId = utensilId;
    return shouldWriteSucceed;
  }
}

class _FakeKitchenUtensilImageStore implements KitchenUtensilImageStore {
  final deletedPaths = <String>[];
  final uploadedPaths = <String>[];

  /// The stored files by path.
  final files = <String, Uint8List>{};

  /// Uploads to paths ending in this suffix fail.
  String? failingSuffix;

  /// Downloading bytes throws this.
  Exception? downloadBytesError;

  /// When set, downloading bytes waits for it.
  Completer<void>? downloadBytesGate;

  int downloadBytesCalls = 0;
  int downloadsInFlight = 0;
  int maxDownloadsInFlight = 0;

  /// The next upload throws this once.
  Exception? uploadBytesErrorOnce;

  /// When set, uploads to paths ending in [gatedSuffix] wait for it.
  Completer<void>? uploadGate;
  String? gatedSuffix;

  @override
  Future<String?> uploadBytes({
    required String path,
    required Uint8List bytes,
  }) async {
    if (failingSuffix case final suffix? when path.endsWith(suffix)) {
      return null;
    }
    if (uploadBytesErrorOnce case final error?) {
      uploadBytesErrorOnce = null;
      throw error;
    }
    if (uploadGate case final gate? when path.endsWith(gatedSuffix ?? '')) {
      await gate.future;
    }
    uploadedPaths.add(path);
    files[path] = bytes;
    return path;
  }

  @override
  Future<bool> deleteImage(String path) async {
    deletedPaths.add(path);
    files.remove(path);
    return true;
  }

  @override
  Future<String?> downloadUrl(String path) async {
    return files.containsKey(path) ? 'https://example.test/$path' : null;
  }

  @override
  Future<Uint8List?> downloadBytes(String path) async {
    downloadBytesCalls += 1;
    downloadsInFlight += 1;
    if (downloadsInFlight > maxDownloadsInFlight) {
      maxDownloadsInFlight = downloadsInFlight;
    }
    try {
      await downloadBytesGate?.future;
      if (downloadBytesError case final error?) {
        throw error;
      }
      return files[path];
    } finally {
      downloadsInFlight -= 1;
    }
  }
}

FirestoreKitchenUtensilRepository _repository({
  required KitchenUtensilStore store,
  required KitchenUtensilImageStore imageStore,
  String? householdId,
  SessionShutdownSignal? sessionShutdownSignal,
  KitchenUtensilThumbnailMaker? makeThumbnail,
  AppPreferences? preferences,
}) {
  return FirestoreKitchenUtensilRepository(
    household: householdId == null
        ? null
        : (householdId: householdId, store: store),
    sessionShutdownSignal: sessionShutdownSignal ?? SessionShutdownSignal(),
    imageStore: imageStore,
    makeThumbnail: makeThumbnail ?? (bytes) async => bytes,
    preferences: preferences ?? MemoryAppPreferences(),
  );
}

KitchenUtensil _utensil() {
  return KitchenUtensil(
    id: 'pot-1',
    name: 'Pot',
    weightGrams: 420,
    createdAt: DateTime.parse('2026-04-01T10:00:00Z'),
    updatedAt: DateTime.parse('2026-04-01T10:00:00Z'),
  );
}

void main() {
  test(
    'FirestoreKitchenUtensilStore upserts, watches, reads, and deletes',
    () async {
      final firestore = FakeFirebaseFirestore();
      final store = FirestoreKitchenUtensilStore(
        firestore: firestore,
        cipher: PayloadCipher(await PayloadCipher.newDataKey()),
      );

      expect(
        await store.upsert(
          householdId: 'household-1',
          utensilId: 'pot-1',
          data: const {'id': 'pot-1', 'name': 'Pot', 'weight_grams': 420},
        ),
        isTrue,
      );

      final raw = await firestore
          .doc('households/household-1/kitchen_utensils/pot-1')
          .get();
      expect(raw.data()!.keys, <String>[encryptedPayloadField]);
      final watchedDocuments = await store
          .watchAll(householdId: 'household-1')
          .first;
      final readDocuments = await store.readAll(householdId: 'household-1');

      expect(watchedDocuments.single.id, 'pot-1');
      expect(readDocuments.single.data['name'], 'Pot');
      expect(
        await store.delete(householdId: 'household-1', utensilId: 'pot-1'),
        isTrue,
      );
      expect(await store.readAll(householdId: 'household-1'), isEmpty);
    },
  );

  test(
    'readAll fills missing document id and skips invalid documents',
    () async {
      final store = _FakeKitchenUtensilStore()
        ..documents = const [
          KitchenUtensilDocument(
            id: 'pot-1',
            data: {
              'name': 'Pot',
              'weight_grams': 420,
              'created_at': '2026-04-01T10:00:00Z',
              'updated_at': '2026-04-01T10:00:00Z',
            },
          ),
          KitchenUtensilDocument(
            id: 'broken',
            data: {
              'id': 'broken',
              'weight_grams': 0,
              'created_at': '2026-04-01T10:00:00Z',
              'updated_at': '2026-04-01T10:00:00Z',
            },
          ),
          KitchenUtensilDocument(
            id: 'non-string-id',
            data: {
              'id': 123,
              'name': 'Corrupt',
              'weight_grams': 420,
              'created_at': '2026-04-01T10:00:00Z',
              'updated_at': '2026-04-01T10:00:00Z',
            },
          ),
        ];
      final repository = _repository(
        householdId: 'household-1',
        store: store,
        imageStore: _FakeKitchenUtensilImageStore(),
      );

      final utensils = await repository.readAll();

      expect(utensils, hasLength(1));
      expect(utensils.single.id, 'pot-1');
      expect(store.lastHouseholdId, 'household-1');
    },
  );

  test('save and delete delegate to the household id', () async {
    final store = _FakeKitchenUtensilStore();
    final repository = _repository(
      householdId: 'household-1',
      store: store,
      imageStore: _FakeKitchenUtensilImageStore(),
    );

    expect(await repository.save(_utensil()), isTrue);
    expect(store.lastHouseholdId, 'household-1');
    expect(store.lastUtensilId, 'pot-1');
    expect(store.lastUpsertData?['weight_grams'], 420);

    expect(await repository.delete('pot-1'), isTrue);
    expect(store.lastUtensilId, 'pot-1');
  });

  test('returns empty data and false writes without a household', () async {
    final repository = _repository(
      store: _FakeKitchenUtensilStore(),
      imageStore: _FakeKitchenUtensilImageStore(),
    );

    expect(await repository.readAll(), isEmpty);
    expect(await repository.save(_utensil()), isFalse);
    expect(await repository.delete('pot-1'), isFalse);
    expect(
      await repository.uploadImage(
        utensilId: 'pot-1',
        imageId: 'image-1',
        bytes: Uint8List.fromList(<int>[1]),
      ),
      isNull,
    );
  });

  test('uploadImage builds storage path and imageUrl resolves URL', () async {
    final imageStore = _FakeKitchenUtensilImageStore();
    final repository = _repository(
      householdId: 'household-1',
      store: _FakeKitchenUtensilStore(),
      imageStore: imageStore,
    );

    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'image-1',
      bytes: Uint8List.fromList(<int>[1]),
    );

    expect(
      path,
      'households/household-1/kitchen_utensils/pot-1/images/image-1.jpg',
    );
    final thumbnailPath = kitchenUtensilThumbnailStoragePath(path!);
    await pumpEventQueue();
    expect(imageStore.uploadedPaths, [path, thumbnailPath]);
    expect(
      await repository.imageUrl(path),
      'https://example.test/$thumbnailPath',
    );
    expect(await repository.deleteImage(path), isTrue);
    await pumpEventQueue();
    expect(imageStore.deletedPaths, unorderedEquals([path, thumbnailPath]));
  });

  Future<
    ({
      FirestoreKitchenUtensilRepository repository,
      _FakeKitchenUtensilImageStore imageStore,
      String photoPath,
      String thumbnailPath,
    })
  >
  photoOnly({KitchenUtensilThumbnailMaker? makeThumbnail}) async {
    final imageStore = _FakeKitchenUtensilImageStore();
    const photoPath =
        'households/household-1/kitchen_utensils/pot-1/images/old.jpg';
    imageStore.files[photoPath] = Uint8List.fromList(<int>[1, 2, 3]);
    return (
      repository: _repository(
        householdId: 'household-1',
        store: _FakeKitchenUtensilStore(),
        imageStore: imageStore,
        makeThumbnail: makeThumbnail,
      ),
      imageStore: imageStore,
      photoPath: photoPath,
      thumbnailPath: kitchenUtensilThumbnailStoragePath(photoPath),
    );
  }

  test('uploadImage keeps the photo when its thumbnail upload fails', () async {
    final imageStore = _FakeKitchenUtensilImageStore()
      ..failingSuffix = '_thumb.jpg';
    final repository = _repository(
      householdId: 'household-1',
      store: _FakeKitchenUtensilStore(),
      imageStore: imageStore,
    );

    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'image-1',
      bytes: Uint8List.fromList(<int>[1]),
    );

    expect(
      path,
      'households/household-1/kitchen_utensils/pot-1/images/image-1.jpg',
    );
    expect(imageStore.uploadedPaths, [path]);
    expect(imageStore.deletedPaths, isEmpty);
  });

  test('uploadImage keeps the photo when its thumbnail cannot be '
      'made', () async {
    final imageStore = _FakeKitchenUtensilImageStore();
    final repository = _repository(
      householdId: 'household-1',
      store: _FakeKitchenUtensilStore(),
      imageStore: imageStore,
      makeThumbnail: (_) async => throw const FormatException('broken'),
    );

    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'image-1',
      bytes: Uint8List.fromList(<int>[1]),
    );

    expect(path, isNotNull);
    expect(imageStore.uploadedPaths, [path]);
    expect(imageStore.deletedPaths, isEmpty);
  });

  test('uploadImage returns null when the photo upload fails', () async {
    final imageStore = _FakeKitchenUtensilImageStore()
      ..failingSuffix = 'image-1.jpg';
    final repository = _repository(
      householdId: 'household-1',
      store: _FakeKitchenUtensilStore(),
      imageStore: imageStore,
    );

    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'image-1',
      bytes: Uint8List.fromList(<int>[1]),
    );

    expect(path, isNull);
    expect(imageStore.uploadedPaths, isEmpty);
  });

  test('imageUrl falls back to the photo and makes the missing thumbnail '
      'in the background', () async {
    final fixture = await photoOnly(
      makeThumbnail: (bytes) async => Uint8List.fromList([...bytes, 9]),
    );

    expect(
      await fixture.repository.imageUrl(fixture.photoPath),
      'https://example.test/${fixture.photoPath}',
    );
    await pumpEventQueue();

    expect(fixture.imageStore.uploadedPaths, [fixture.thumbnailPath]);
    expect(fixture.imageStore.files[fixture.thumbnailPath], [1, 2, 3, 9]);
    expect(
      await fixture.repository.imageUrl(fixture.photoPath),
      'https://example.test/${fixture.thumbnailPath}',
    );
    expect(fixture.imageStore.downloadBytesCalls, 1);
  });

  test('imageUrl of a missing photo makes no thumbnail', () async {
    final fixture = await photoOnly();
    fixture.imageStore.files.clear();

    expect(await fixture.repository.imageUrl(fixture.photoPath), isNull);
    await pumpEventQueue();

    expect(fixture.imageStore.downloadBytesCalls, 0);
    expect(fixture.imageStore.uploadedPaths, isEmpty);
  });

  test('imageUrl still answers when loading the photo for the thumbnail '
      'fails', () async {
    final fixture = await photoOnly();
    fixture.imageStore.downloadBytesError = Exception('offline');

    expect(
      await fixture.repository.imageUrl(fixture.photoPath),
      'https://example.test/${fixture.photoPath}',
    );
    await pumpEventQueue();

    expect(fixture.imageStore.uploadedPaths, isEmpty);
  });

  test('imageUrl still answers when the thumbnail cannot be made', () async {
    final fixture = await photoOnly(
      makeThumbnail: (_) async => throw const FormatException('broken'),
    );

    expect(
      await fixture.repository.imageUrl(fixture.photoPath),
      'https://example.test/${fixture.photoPath}',
    );
    await pumpEventQueue();

    expect(fixture.imageStore.uploadedPaths, isEmpty);
  });

  test('imageUrl asked twice at once makes the thumbnail once', () async {
    final fixture = await photoOnly();
    final gate = Completer<void>();
    fixture.imageStore.downloadBytesGate = gate;

    await fixture.repository.imageUrl(fixture.photoPath);
    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();
    gate.complete();
    await pumpEventQueue();

    expect(fixture.imageStore.downloadBytesCalls, 1);
    expect(fixture.imageStore.uploadedPaths, [fixture.thumbnailPath]);
  });

  test('imageUrl of several old photos loads one photo at a time', () async {
    final fixture = await photoOnly();
    final paths = [
      for (var i = 0; i < 3; i++)
        'households/household-1/kitchen_utensils/pot-$i/images/old.jpg',
    ];
    for (final path in paths) {
      fixture.imageStore.files[path] = Uint8List.fromList(<int>[1, 2, 3]);
    }
    final gate = Completer<void>();
    fixture.imageStore.downloadBytesGate = gate;

    for (final path in paths) {
      await fixture.repository.imageUrl(path);
    }
    await pumpEventQueue();
    expect(fixture.imageStore.maxDownloadsInFlight, 1);
    expect(fixture.imageStore.downloadBytesCalls, 1);
    gate.complete();
    await pumpEventQueue();

    expect(fixture.imageStore.maxDownloadsInFlight, 1);
    expect(fixture.imageStore.downloadBytesCalls, 3);
    expect(fixture.imageStore.uploadedPaths, [
      for (final path in paths) kitchenUtensilThumbnailStoragePath(path),
    ]);
  });

  test('imageUrl of a photo that is no image tries only once', () async {
    final fixture = await photoOnly(
      makeThumbnail: (_) async => throw const FormatException('broken'),
    );

    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();
    expect(fixture.imageStore.downloadBytesCalls, 1);

    expect(
      await fixture.repository.imageUrl(fixture.photoPath),
      'https://example.test/${fixture.photoPath}',
    );
    await pumpEventQueue();

    expect(fixture.imageStore.downloadBytesCalls, 1);
  });

  test('imageUrl tries again after a download error', () async {
    final fixture = await photoOnly();
    fixture.imageStore.downloadBytesError = Exception('offline');
    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();
    expect(fixture.imageStore.uploadedPaths, isEmpty);

    fixture.imageStore.downloadBytesError = null;
    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();

    expect(fixture.imageStore.downloadBytesCalls, 2);
    expect(fixture.imageStore.uploadedPaths, [fixture.thumbnailPath]);
  });

  test('imageUrl tries again after a thumbnail upload error', () async {
    final fixture = await photoOnly();
    fixture.imageStore.uploadBytesErrorOnce = Exception('offline');
    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();
    expect(fixture.imageStore.uploadedPaths, isEmpty);

    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();

    expect(fixture.imageStore.downloadBytesCalls, 2);
    expect(fixture.imageStore.uploadedPaths, [fixture.thumbnailPath]);
  });

  test(
    'uploadImage returns at once while the thumbnail upload hangs',
    () async {
      final imageStore = _FakeKitchenUtensilImageStore()
        ..uploadGate = Completer<void>()
        ..gatedSuffix = '_thumb.jpg';
      final repository = _repository(
        householdId: 'household-1',
        store: _FakeKitchenUtensilStore(),
        imageStore: imageStore,
      );

      String? path;
      var done = false;
      unawaited(
        repository
            .uploadImage(
              utensilId: 'pot-1',
              imageId: 'image-1',
              bytes: Uint8List.fromList(<int>[1]),
            )
            .then((value) {
              path = value;
              done = true;
            }),
      );
      await pumpEventQueue();
      expect(done, isTrue, reason: 'it must not wait for the thumbnail');

      expect(
        path,
        'households/household-1/kitchen_utensils/pot-1/images/image-1.jpg',
      );
      expect(imageStore.uploadedPaths, [path]);
    },
  );

  test('deleteImage during the thumbnail upload leaves no thumbnail', () async {
    final imageStore = _FakeKitchenUtensilImageStore()
      ..uploadGate = Completer<void>()
      ..gatedSuffix = '_thumb.jpg';
    final repository = _repository(
      householdId: 'household-1',
      store: _FakeKitchenUtensilStore(),
      imageStore: imageStore,
    );
    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'image-1',
      bytes: Uint8List.fromList(<int>[1]),
    );
    await pumpEventQueue();

    final deleted = await repository
        .deleteImage(path!)
        .timeout(const Duration(seconds: 5));
    await pumpEventQueue();
    expect(deleted, isTrue, reason: 'it returns while the upload hangs');
    imageStore.uploadGate!.complete();
    await pumpEventQueue();

    expect(imageStore.files, isEmpty);
  });

  test('deleteImage during the backfill leaves no thumbnail', () async {
    final fixture = await photoOnly();
    fixture.imageStore
      ..uploadGate = Completer<void>()
      ..gatedSuffix = '_thumb.jpg';
    await fixture.repository.imageUrl(fixture.photoPath);
    await pumpEventQueue();
    expect(fixture.imageStore.downloadBytesCalls, 1);

    final deleted = await fixture.repository
        .deleteImage(fixture.photoPath)
        .timeout(const Duration(seconds: 5));
    fixture.imageStore.uploadGate!.complete();
    await pumpEventQueue();

    expect(deleted, isTrue);
    expect(fixture.imageStore.files, isEmpty);
  });

  test('the backfill does not load the photo while its thumbnail is being '
      'uploaded', () async {
    final imageStore = _FakeKitchenUtensilImageStore()
      ..uploadGate = Completer<void>()
      ..gatedSuffix = '_thumb.jpg';
    final repository = _repository(
      householdId: 'household-1',
      store: _FakeKitchenUtensilStore(),
      imageStore: imageStore,
    );
    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'image-1',
      bytes: Uint8List.fromList(<int>[1]),
    );

    expect(await repository.imageUrl(path!), 'https://example.test/$path');
    await pumpEventQueue();

    expect(imageStore.downloadBytesCalls, 0);
    imageStore.uploadGate!.complete();
    await pumpEventQueue();
  });

  test('watchAll rethrows permission denied outside shutdown', () async {
    final store = _FakeKitchenUtensilStore()
      ..watchAllError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    final repository = _repository(
      householdId: 'household-1',
      store: store,
      imageStore: _FakeKitchenUtensilImageStore(),
    );

    await expectLater(
      repository.watchAll().first,
      throwsA(isA<FirebaseException>()),
    );
  });

  test('watchAll returns empty during shutdown permission denied', () async {
    final signal = SessionShutdownSignal()..begin();
    final store = _FakeKitchenUtensilStore()
      ..watchAllError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    final repository = _repository(
      householdId: 'household-1',
      store: store,
      imageStore: _FakeKitchenUtensilImageStore(),
      sessionShutdownSignal: signal,
    );

    await expectLater(repository.watchAll().first, completion(isEmpty));
  });
}
