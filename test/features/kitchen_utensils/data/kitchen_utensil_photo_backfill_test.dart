import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_paths.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'photo_storage_fake.dart';

const _photoPath =
    'households/household-1/kitchen_utensils/pot-1/images/old.jpg';
final String _thumbPath = kitchenUtensilThumbnailStoragePath(_photoPath);

/// A photo without a thumbnail, as saved before small pictures existed.
({KitchenUtensilPhotoRepository repository, PhotoStorageFake storage})
_photoOnly({KitchenUtensilThumbnailMaker? makeThumbnail}) {
  final storage = PhotoStorageFake()
    ..files[_photoPath] = Uint8List.fromList(<int>[1, 2, 3]);
  return (
    repository: KitchenUtensilPhotoRepository(
      storage: storage,
      householdId: 'household-1',
      userId: 'user-1',
      preferences: MemoryAppPreferences(),
      makeThumbnail: makeThumbnail ?? (bytes) async => bytes,
    ),
    storage: storage,
  );
}

Future<Uint8List> _broken(Uint8List _) async =>
    throw const FormatException('broken');

void main() {
  test('imageUrl falls back to the photo and makes the missing thumbnail '
      'in the background', () async {
    final fixture = _photoOnly(
      makeThumbnail: (bytes) async => Uint8List.fromList([...bytes, 9]),
    );

    expect(
      await fixture.repository.imageUrl(_photoPath),
      PhotoStorageFake.urlOf(_photoPath),
    );
    await pumpEventQueue();

    expect(fixture.storage.uploadedPaths, [_thumbPath]);
    expect(fixture.storage.files[_thumbPath], [1, 2, 3, 9]);
    expect(
      await fixture.repository.imageUrl(_photoPath),
      PhotoStorageFake.urlOf(_thumbPath),
    );
    expect(fixture.storage.getDataCalls, 1);
  });

  test('imageUrl of a missing photo makes no thumbnail', () async {
    final fixture = _photoOnly();
    fixture.storage.files.clear();

    expect(await fixture.repository.imageUrl(_photoPath), isNull);
    await pumpEventQueue();

    expect(fixture.storage.getDataCalls, 0);
    expect(fixture.storage.uploadedPaths, isEmpty);
  });

  test('imageUrl still answers when loading the photo for the thumbnail '
      'fails', () async {
    final fixture = _photoOnly();
    fixture.storage.getDataError = Exception('offline');

    expect(
      await fixture.repository.imageUrl(_photoPath),
      PhotoStorageFake.urlOf(_photoPath),
    );
    await pumpEventQueue();

    expect(fixture.storage.uploadedPaths, isEmpty);
  });

  test('imageUrl still answers when the thumbnail cannot be made', () async {
    final fixture = _photoOnly(makeThumbnail: _broken);

    expect(
      await fixture.repository.imageUrl(_photoPath),
      PhotoStorageFake.urlOf(_photoPath),
    );
    await pumpEventQueue();

    expect(fixture.storage.uploadedPaths, isEmpty);
  });

  test('imageUrl asked twice at once makes the thumbnail once', () async {
    final fixture = _photoOnly();
    final gate = Completer<void>();
    fixture.storage.getDataGate = gate;

    await fixture.repository.imageUrl(_photoPath);
    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();
    gate.complete();
    await pumpEventQueue();

    expect(fixture.storage.getDataCalls, 1);
    expect(fixture.storage.uploadedPaths, [_thumbPath]);
  });

  test('imageUrl of several old photos loads one photo at a time', () async {
    final fixture = _photoOnly();
    final paths = [
      for (var i = 0; i < 3; i++)
        'households/household-1/kitchen_utensils/pot-$i/images/old.jpg',
    ];
    for (final path in paths) {
      fixture.storage.files[path] = Uint8List.fromList(<int>[1, 2, 3]);
    }
    final gate = Completer<void>();
    fixture.storage.getDataGate = gate;

    for (final path in paths) {
      await fixture.repository.imageUrl(path);
    }
    await pumpEventQueue();
    expect(fixture.storage.maxGetDataInFlight, 1);
    expect(fixture.storage.getDataCalls, 1);
    gate.complete();
    await pumpEventQueue();

    expect(fixture.storage.maxGetDataInFlight, 1);
    expect(fixture.storage.getDataCalls, 3);
    expect(fixture.storage.uploadedPaths, [
      for (final path in paths) kitchenUtensilThumbnailStoragePath(path),
    ]);
  });

  test('imageUrl of a photo that is no image tries only once', () async {
    final fixture = _photoOnly(makeThumbnail: _broken);

    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();
    expect(fixture.storage.getDataCalls, 1);

    expect(
      await fixture.repository.imageUrl(_photoPath),
      PhotoStorageFake.urlOf(_photoPath),
    );
    await pumpEventQueue();

    expect(fixture.storage.getDataCalls, 1);
  });

  test('imageUrl tries again after a download error', () async {
    final fixture = _photoOnly();
    fixture.storage.getDataError = Exception('offline');
    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();
    expect(fixture.storage.uploadedPaths, isEmpty);

    fixture.storage.getDataError = null;
    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();

    expect(fixture.storage.getDataCalls, 2);
    expect(fixture.storage.uploadedPaths, [_thumbPath]);
  });

  test('imageUrl tries again after a thumbnail upload error', () async {
    final fixture = _photoOnly();
    fixture.storage.uploadErrorOnce = Exception('offline');
    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();
    expect(fixture.storage.uploadedPaths, isEmpty);

    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();

    expect(fixture.storage.getDataCalls, 2);
    expect(fixture.storage.uploadedPaths, [_thumbPath]);
  });

  test('deleteImage during the backfill leaves no thumbnail', () async {
    final fixture = _photoOnly();
    fixture.storage
      ..uploadGate = Completer<void>()
      ..gatedSuffix = '_thumb.jpg';
    await fixture.repository.imageUrl(_photoPath);
    await pumpEventQueue();
    expect(fixture.storage.getDataCalls, 1);

    final deleted = await fixture.repository
        .deleteImage(_photoPath)
        .timeout(const Duration(seconds: 5));
    fixture.storage.uploadGate!.complete();
    await pumpEventQueue();

    expect(deleted, isTrue);
    expect(fixture.storage.files, isEmpty);
  });
}
