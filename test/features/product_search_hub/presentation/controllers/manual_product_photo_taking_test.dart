import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_taking.dart';

class _FakeRepository extends Fake implements ProductPhotoRepository {
  new(this.answer);

  final Future<ProductPhoto?> Function() answer;

  @override
  Future<ProductPhoto?> loadCameraPhoto() => answer();
}

final _photo = ProductPhoto(
  path: '/tmp/front.jpg',
  bytes: Uint8List.fromList([1, 2]),
  mimeType: 'image/jpeg',
);

void main() {
  test('a photo is handed back without an outcome', () async {
    final taken = await takeProductPhoto(_FakeRepository(() async => _photo));

    expect(taken.photo, _photo);
    expect(taken.outcome, isNull);
    expect(taken.latePhoto, isNull);
  });

  test('a cancel is canceled', () async {
    final taken = await takeProductPhoto(_FakeRepository(() async => null));

    expect(taken.photo, isNull);
    expect(taken.outcome, ManualProductPhotoOutcome.canceled);
  });

  test('a device without a camera flow is cameraUnsupported', () async {
    final taken = await takeProductPhoto(
      _FakeRepository(
        () async => throw const ProductPhotoCameraUnsupportedException(),
      ),
    );

    expect(taken.outcome, ManualProductPhotoOutcome.cameraUnsupported);
  });

  test(
    'a scanner without an answer is photoLost and keeps the late photo',
    () async {
      final late = Future<ProductPhoto?>.value(_photo);
      final taken = await takeProductPhoto(
        _FakeRepository(
          () async => throw ProductPhotoLostException(latePhoto: late),
        ),
      );

      expect(taken.photo, isNull);
      expect(taken.outcome, ManualProductPhotoOutcome.photoLost);
      expect(await taken.latePhoto, _photo);
    },
  );

  test('any other failure is cameraFailed', () async {
    final taken = await takeProductPhoto(
      _FakeRepository(() async => throw Exception('permission denied')),
    );

    expect(taken.outcome, ManualProductPhotoOutcome.cameraFailed);
    expect(taken.latePhoto, isNull);
  });
}
