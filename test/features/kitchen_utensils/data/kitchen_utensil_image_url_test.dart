import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'photo_storage_fake.dart';

const _photo = 'households/h/kitchen_utensils/pot-1/images/a.jpg';
const _thumb = 'households/h/kitchen_utensils/pot-1/images/a_thumb.jpg';
const _photoKey = 'kitchen_utensil_image_url:user-1:$_photo';
const _thumbKey = 'kitchen_utensil_image_url:user-1:$_thumb';

KitchenUtensilPhotoRepository _repository(
  PhotoStorageFake storage,
  MemoryAppPreferences preferences, {
  String? userId = 'user-1',
}) {
  return KitchenUtensilPhotoRepository(
    storage: storage,
    householdId: 'h',
    userId: userId,
    preferences: preferences,
    makeThumbnail: (bytes) async => bytes,
  );
}

void main() {
  group('remembered image URLs', () {
    late PhotoStorageFake storage;
    late MemoryAppPreferences preferences;
    late KitchenUtensilPhotoRepository repository;

    setUp(() {
      storage = PhotoStorageFake();
      preferences = MemoryAppPreferences();
      repository = _repository(storage, preferences);
    });

    void put(String path) => storage.files[path] = Uint8List.fromList([1]);

    test('a remembered thumbnail URL answers without the network', () async {
      await preferences.setString(_thumbKey, 'https://a.test/thumb');
      storage.urlError = Exception('offline');

      expect(await repository.imageUrl(_photo), 'https://a.test/thumb');
      expect(storage.urlCalls, 0);
    });

    test('the URL found online is remembered for later', () async {
      put(_thumb);

      expect(await repository.imageUrl(_photo), PhotoStorageFake.urlOf(_thumb));
      await pumpEventQueue();
      storage.urlError = Exception('offline');

      expect(await repository.imageUrl(_photo), PhotoStorageFake.urlOf(_thumb));
      expect(
        await preferences.getString(_thumbKey),
        PhotoStorageFake.urlOf(_thumb),
      );
    });

    test('a photo URL found online is remembered when no thumbnail '
        'exists', () async {
      put(_photo);

      expect(await repository.imageUrl(_photo), PhotoStorageFake.urlOf(_photo));
      await pumpEventQueue();

      expect(
        await preferences.getString(_photoKey),
        PhotoStorageFake.urlOf(_photo),
      );
      expect(await preferences.getString(_thumbKey), isNull);
    });

    test('a remembered photo URL gives way to the thumbnail found online, '
        'which is remembered', () async {
      await preferences.setString(_photoKey, 'https://a.test/photo');
      put(_photo);
      put(_thumb);

      expect(await repository.imageUrl(_photo), PhotoStorageFake.urlOf(_thumb));
      await pumpEventQueue();

      expect(
        await preferences.getString(_thumbKey),
        PhotoStorageFake.urlOf(_thumb),
      );
    });

    test('a network error returns the remembered photo URL', () async {
      await preferences.setString(_photoKey, 'https://a.test/photo');
      storage.urlError = Exception('offline');

      expect(await repository.imageUrl(_photo), 'https://a.test/photo');
    });

    testWidgets('a hanging network returns the remembered photo URL after 3 '
        'seconds', (tester) async {
      await preferences.setString(_photoKey, 'https://a.test/photo');
      storage.urlHang = true;
      String? url;
      unawaited(repository.imageUrl(_photo).then((value) => url = value));

      await tester.pump(const Duration(milliseconds: 2900));
      expect(url, isNull);
      await tester.pump(const Duration(milliseconds: 200));
      expect(url, 'https://a.test/photo');
    });

    test('a network error without a remembered URL is thrown', () async {
      storage.urlError = Exception('offline');

      await expectLater(repository.imageUrl(_photo), throwsException);
    });

    test('deleteImage forgets the photo and the thumbnail URL', () async {
      await preferences.setString(_photoKey, 'https://a.test/photo');
      await preferences.setString(_thumbKey, 'https://a.test/thumb');

      await repository.deleteImage(_photo);
      await pumpEventQueue();

      expect(await preferences.getString(_photoKey), isNull);
      expect(await preferences.getString(_thumbKey), isNull);
    });

    test('a URL of another user is not used', () async {
      await preferences.setString(
        'kitchen_utensil_image_url:user-2:$_thumb',
        'https://a.test/other',
      );
      storage.urlError = Exception('offline');

      await expectLater(repository.imageUrl(_photo), throwsException);
    });

    test('without a user id nothing is remembered or read', () async {
      final anonymous = _repository(storage, preferences, userId: null);
      await preferences.setString(_thumbKey, 'https://a.test/thumb');
      put(_thumb);

      expect(await anonymous.imageUrl(_photo), PhotoStorageFake.urlOf(_thumb));
      await pumpEventQueue();

      expect(storage.urlCalls, 1, reason: 'it asked the network, not memory');
      expect(await preferences.keys(), {_thumbKey});
      expect(await preferences.getString(_thumbKey), 'https://a.test/thumb');
    });
  });
}
