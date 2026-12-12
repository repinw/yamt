import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_paths.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'photo_storage_fake.dart';

const _photoPath =
    'households/household-1/kitchen_utensils/pot-1/images/image-1.jpg';
final String _thumbPath = kitchenUtensilThumbnailStoragePath(_photoPath);

KitchenUtensilPhotoRepository _repository(
  PhotoStorageFake? storage, {
  String? householdId = 'household-1',
  KitchenUtensilThumbnailMaker? makeThumbnail,
}) {
  return KitchenUtensilPhotoRepository(
    storage: storage,
    householdId: householdId,
    userId: 'user-1',
    preferences: MemoryAppPreferences(),
    makeThumbnail: makeThumbnail ?? (bytes) async => bytes,
  );
}

Future<String?> _upload(KitchenUtensilPhotoRepository repository) {
  return repository.uploadImage(
    utensilId: 'pot-1',
    imageId: 'image-1',
    bytes: Uint8List.fromList(<int>[1]),
  );
}

void main() {
  tearDown(resetFirebaseStorageProviderDebugHooks);

  test('uploadImage builds the storage path and imageUrl resolves the '
      'thumbnail', () async {
    final storage = PhotoStorageFake();
    final repository = _repository(storage);

    final path = await _upload(repository);

    expect(path, _photoPath);
    await pumpEventQueue();
    expect(storage.uploadedPaths, [_photoPath, _thumbPath]);
    expect(
      await repository.imageUrl(path!),
      PhotoStorageFake.urlOf(_thumbPath),
    );
    expect(await repository.deleteImage(path), isTrue);
    await pumpEventQueue();
    expect(storage.deletedPaths, unorderedEquals([_photoPath, _thumbPath]));
  });

  test('uploadImage keeps the photo when its thumbnail upload fails', () async {
    final storage = PhotoStorageFake()..failingSuffix = '_thumb.jpg';

    final path = await _upload(_repository(storage));
    await pumpEventQueue();

    expect(path, _photoPath);
    expect(storage.uploadedPaths, [path]);
    expect(storage.deletedPaths, isEmpty);
  });

  test('uploadImage keeps the photo when its thumbnail cannot be '
      'made', () async {
    final storage = PhotoStorageFake();
    final repository = _repository(
      storage,
      makeThumbnail: (_) async => throw const FormatException('broken'),
    );

    final path = await _upload(repository);
    await pumpEventQueue();

    expect(path, _photoPath);
    expect(storage.uploadedPaths, [path]);
  });

  test('uploadImage returns null when the photo upload fails', () async {
    final storage = PhotoStorageFake()..failingSuffix = 'image-1.jpg';

    expect(await _upload(_repository(storage)), isNull);
    expect(storage.uploadedPaths, isEmpty);
  });

  test('uploadImage returns null without a household', () async {
    final storage = PhotoStorageFake();

    expect(await _upload(_repository(storage, householdId: null)), isNull);
    expect(storage.uploadedPaths, isEmpty);
  });

  test(
    'uploadImage returns at once while the thumbnail upload hangs',
    () async {
      final storage = PhotoStorageFake()
        ..uploadGate = Completer<void>()
        ..gatedSuffix = '_thumb.jpg';
      String? path;
      var done = false;
      unawaited(
        _upload(_repository(storage)).then((value) {
          path = value;
          done = true;
        }),
      );

      await pumpEventQueue();

      expect(done, isTrue, reason: 'it must not wait for the thumbnail');
      expect(path, _photoPath);
      expect(storage.uploadedPaths, [path]);
    },
  );

  test('deleteImage during the thumbnail upload leaves no thumbnail', () async {
    final storage = PhotoStorageFake()
      ..uploadGate = Completer<void>()
      ..gatedSuffix = '_thumb.jpg';
    final repository = _repository(storage);
    final path = await _upload(repository);
    await pumpEventQueue();

    final deleted = await repository
        .deleteImage(path!)
        .timeout(const Duration(seconds: 5));
    await pumpEventQueue();
    expect(deleted, isTrue, reason: 'it returns while the upload hangs');
    storage.uploadGate!.complete();
    await pumpEventQueue();

    expect(storage.files, isEmpty);
  });

  test('the backfill does not load the photo while its thumbnail is being '
      'uploaded', () async {
    final storage = PhotoStorageFake()
      ..uploadGate = Completer<void>()
      ..gatedSuffix = '_thumb.jpg';
    final repository = _repository(storage);
    final path = await _upload(repository);

    expect(await repository.imageUrl(path!), PhotoStorageFake.urlOf(path));
    await pumpEventQueue();

    expect(storage.getDataCalls, 0);
    storage.uploadGate!.complete();
    await pumpEventQueue();
  });

  test('without a storage nothing is uploaded, deleted, or found', () async {
    debugFirebaseStorageInstanceGetter = () => throw StateError('offline');
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final repository = container.read(kitchenUtensilPhotoRepositoryProvider);

    expect(await _upload(repository), isNull);
    expect(await repository.deleteImage(_photoPath), isFalse);
    expect(await repository.imageUrl(_photoPath), isNull);
  });
}
