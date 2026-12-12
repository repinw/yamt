import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_nutrition/data/'
    'nutrition_label_ocr_repository.dart';
import 'package:yamt/features/product_nutrition/domain/'
    'nutrition_label_ocr_models.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';

ProductPhoto _photo(String path) =>
    ProductPhoto(path: path, bytes: Uint8List(1), mimeType: 'image/jpeg');

const _front = ProductFrontDetails(
  name: 'Haferflocken zart',
  brand: 'Rewe Bio',
  quantityLabel: '500 g',
  barcode: '4006381333931',
);

const _draft = NutritionLabelOcrDraft(
  barcode: '',
  per100Kj: 1556,
  per100Kcal: 372,
  per100Fat: 7,
  per100SaturatedFat: 1.3,
  per100Carbs: 58.7,
  per100Sugar: 0.7,
  per100Protein: 13.5,
  per100Salt: 0.01,
);

class _FakePhotoRepository implements ProductPhotoRepository {
  final photos = <ProductPhoto?>[];
  final barcodes = <String, String?>{};
  Exception? frontError;
  Completer<void>? frontGate;
  final saved =
      <({ProductPhoto? front, ProductPhoto? table, String barcode})>[];
  final savedPrivate = <ProductPhoto>[];

  Exception? cameraError;
  Completer<void>? cameraGate;
  Completer<void>? saveGate;

  @override
  Future<ProductPhoto?> loadCameraPhoto() async {
    await cameraGate?.future;
    final error = cameraError;
    if (error != null) throw error;
    return photos.removeAt(0);
  }

  @override
  Future<String?> loadBarcode(ProductPhoto photo) async => barcodes[photo.path];

  @override
  Future<ProductFrontDetails> loadFrontDetails(ProductPhoto photo) async {
    await frontGate?.future;
    final error = frontError;
    if (error != null) throw error;
    return _front;
  }

  @override
  Future<ProductPhotoUpload> saveProductPhotos({
    required ProductPhoto? front,
    required ProductPhoto? nutritionTable,
    required String barcode,
    required String name,
  }) async {
    await saveGate?.future;
    saved.add((front: front, table: nutritionTable, barcode: barcode));
    return ProductPhotoUpload(
      frontAddress: front == null ? null : 'gs://bucket/front.jpg',
      // The upload never ends; starting it must not wait for it.
      done: Completer<void>().future,
    );
  }

  @override
  Future<ProductPhotoUpload> savePrivateFrontPhoto(ProductPhoto front) async {
    savedPrivate.add(front);
    return ProductPhotoUpload(
      frontAddress: 'gs://bucket/users/user-1/food_photos/front.jpg',
      done: Completer<void>().future,
    );
  }

  @override
  Future<Uint8List> readPrivatePhoto(String address) =>
      throw UnimplementedError();
}

class _FakeNutritionOcrRepository implements NutritionLabelOcrRepository {
  NutritionLabelOcrResult result = const NutritionLabelOcrResult.succeeded(
    draft: _draft,
  );

  @override
  Future<NutritionLabelOcrResult> readNutritionLabel({
    required Uint8List imageBytes,
    required String mimeType,
    required String barcode,
  }) async => result;
}

final _config = InventoryReceiptManualProductConfig(
  item: InventoryItem.create(
    id: 'item-1',
    name: '',
    entryDate: DateTime.parse('2026-09-27T10:00:00Z'),
    storeName: 'Rewe',
    quantity: 1,
  ),
);

({
  ProviderContainer container,
  ManualProductPhotoController photos,
  InventoryReceiptManualProductController product,
})
_setUp(_FakePhotoRepository repository, [_FakeNutritionOcrRepository? ocr]) {
  final container = ProviderContainer(
    overrides: [
      productPhotoRepositoryProvider.overrideWithValue(repository),
      nutritionLabelOcrRepositoryProvider.overrideWithValue(
        ocr ?? _FakeNutritionOcrRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(manualProductPhotoControllerProvider(_config), (_, _) {})
    ..listen(
      inventoryReceiptManualProductControllerProvider(_config),
      (_, _) {},
    );
  return (
    container: container,
    photos: container.read(
      manualProductPhotoControllerProvider(_config).notifier,
    ),
    product: container.read(
      inventoryReceiptManualProductControllerProvider(_config).notifier,
    ),
  );
}

void main() {
  test('the front photo fills name, brand, and package size', () async {
    final repository = _FakePhotoRepository()..photos.add(_photo('front'));
    final (:container, :photos, product: _) = _setUp(repository);

    final outcome = await photos.takeFrontPhoto();

    final state = container.read(
      inventoryReceiptManualProductControllerProvider(_config),
    );
    expect(outcome, ManualProductPhotoOutcome.read);
    expect(state.nameText, 'Haferflocken zart');
    expect(state.brandText, 'Rewe Bio');
    expect(state.weightAmount, '500');
    expect(state.selectedWeightUnit, InventoryAmountUnit.gram);
    final photoState = container.read(
      manualProductPhotoControllerProvider(_config),
    );
    expect(photoState.hasReadFront, isTrue);
    expect(photoState.isBusy, isFalse);
  });

  test('the AI barcode counts only when the scanner finds none', () async {
    final repository = _FakePhotoRepository()..photos.add(_photo('front'));
    final (:container, :photos, product: _) = _setUp(repository);

    await photos.takeFrontPhoto();

    final state = container.read(
      inventoryReceiptManualProductControllerProvider(_config),
    );
    expect(state.barcode, '4006381333931');
    expect(state.barcodeOrigin, ManualProductBarcodeOrigin.ai);
  });

  test('a scanned barcode on a photo wins over the AI barcode', () async {
    final repository = _FakePhotoRepository()
      ..photos.addAll([_photo('front'), _photo('table')])
      ..barcodes['table'] = '4008452011004';
    final (:container, :photos, product: _) = _setUp(repository);

    await photos.takeFrontPhoto();
    await photos.takeNutritionTablePhoto();

    final state = container.read(
      inventoryReceiptManualProductControllerProvider(_config),
    );
    expect(state.barcode, '4008452011004');
    expect(state.barcodeOrigin, ManualProductBarcodeOrigin.photo);
    expect(state.kcalText, '372');
  });

  test('a typed barcode stays when a photo shows another', () async {
    final repository = _FakePhotoRepository()
      ..photos.add(_photo('front'))
      ..barcodes['front'] = '4008452011004';
    final (:container, :photos, :product) = _setUp(repository);
    product.updateBarcode('4006381333931');

    await photos.takeFrontPhoto();

    final state = container.read(
      inventoryReceiptManualProductControllerProvider(_config),
    );
    expect(state.barcode, '4006381333931');
    expect(state.barcodeOrigin, isNull);
  });

  test('no photo when the user closes the camera', () async {
    final repository = _FakePhotoRepository()..photos.add(null);
    final (:container, :photos, product: _) = _setUp(repository);

    final outcome = await photos.takeFrontPhoto();

    expect(outcome, ManualProductPhotoOutcome.canceled);
    expect(
      container.read(manualProductPhotoControllerProvider(_config)).hasPhoto,
      isFalse,
    );
  });

  for (final (error, expected) in <(Exception, ManualProductPhotoOutcome)>[
    (
      const ProductFrontNotProductException(),
      ManualProductPhotoOutcome.notProduct,
    ),
    (
      const ProductFrontUnreadableException(),
      ManualProductPhotoOutcome.retakePhoto,
    ),
    (const FormatException('broken'), ManualProductPhotoOutcome.failed),
    // Offline the AI request fails; that is not a photo to retake.
    (
      const SocketException('Failed host lookup'),
      ManualProductPhotoOutcome.failed,
    ),
  ]) {
    test(
      'a front photo failing with $error reports ${expected.name}',
      () async {
        final repository = _FakePhotoRepository()
          ..photos.add(_photo('front'))
          ..frontError = error;
        final (:container, :photos, product: _) = _setUp(repository);

        final outcome = await photos.takeFrontPhoto();

        expect(outcome, expected);
        expect(
          container
              .read(inventoryReceiptManualProductControllerProvider(_config))
              .nameText,
          isEmpty,
        );
      },
    );
  }

  for (final take in [
    (ManualProductPhotoController photos) => photos.takeFrontPhoto(),
    (ManualProductPhotoController photos) => photos.takeNutritionTablePhoto(),
  ]) {
    test('a photo that comes after the controller is gone reports photoLost, '
        'not canceled (#764)', () async {
      final repository = _FakePhotoRepository()
        ..photos.add(_photo('photo'))
        ..cameraGate = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          productPhotoRepositoryProvider.overrideWithValue(repository),
          nutritionLabelOcrRepositoryProvider.overrideWithValue(
            _FakeNutritionOcrRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        manualProductPhotoControllerProvider(_config),
        (_, _) {},
      );
      final photos = container.read(
        manualProductPhotoControllerProvider(_config).notifier,
      );

      final outcome = take(photos);
      subscription.close();
      await container.pump();
      repository.cameraGate!.complete();

      expect(await outcome, ManualProductPhotoOutcome.photoLost);
    });
  }

  for (final (name, take)
      in <
        (
          String,
          Future<ManualProductPhotoOutcome> Function(
            ManualProductPhotoController,
            void Function(ManualProductPhotoOutcome),
          ),
        )
      >[
        (
          'front',
          (photos, onLate) => photos.takeFrontPhoto(onLatePhoto: onLate),
        ),
        (
          'nutrition table',
          (photos, onLate) =>
              photos.takeNutritionTablePhoto(onLatePhoto: onLate),
        ),
      ]) {
    test('a $name photo that comes late is read and its outcome goes to '
        'onLatePhoto (#764)', () async {
      final late = Completer<ProductPhoto?>();
      final repository = _FakePhotoRepository()
        ..cameraError = ProductPhotoLostException(latePhoto: late.future);
      final (container: _, :photos, product: _) = _setUp(repository);
      final lateOutcomes = <ManualProductPhotoOutcome>[];

      final first = await take(photos, lateOutcomes.add);
      expect(first, ManualProductPhotoOutcome.photoLost);
      expect(lateOutcomes, isEmpty);
      late.complete(_photo('late'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(lateOutcomes, [ManualProductPhotoOutcome.read]);
    });

    test('a $name photo that comes late after the controller is gone '
        'reports photoLost to onLatePhoto (#764)', () async {
      final late = Completer<ProductPhoto?>();
      final repository = _FakePhotoRepository()
        ..cameraError = ProductPhotoLostException(latePhoto: late.future);
      final container = ProviderContainer(
        overrides: [
          productPhotoRepositoryProvider.overrideWithValue(repository),
          nutritionLabelOcrRepositoryProvider.overrideWithValue(
            _FakeNutritionOcrRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        manualProductPhotoControllerProvider(_config),
        (_, _) {},
      );
      final photos = container.read(
        manualProductPhotoControllerProvider(_config).notifier,
      );
      final lateOutcomes = <ManualProductPhotoOutcome>[];

      expect(
        await take(photos, lateOutcomes.add),
        ManualProductPhotoOutcome.photoLost,
      );
      subscription.close();
      await container.pump();
      late.complete(_photo('late'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(lateOutcomes, [ManualProductPhotoOutcome.photoLost]);
    });

    test('a $name scan that ends with no late photo calls nothing (#764)', () {
      final repository = _FakePhotoRepository()
        ..cameraError = ProductPhotoLostException(latePhoto: Future.value());
      final (container: _, :photos, product: _) = _setUp(repository);
      final lateOutcomes = <ManualProductPhotoOutcome>[];

      return take(photos, lateOutcomes.add).then((first) async {
        await Future<void>.delayed(Duration.zero);
        expect(first, ManualProductPhotoOutcome.photoLost);
        expect(lateOutcomes, isEmpty);
      });
    });
  }

  for (final (name, takeFirst, shown)
      in <
        (
          String,
          Future<ManualProductPhotoOutcome> Function(
            ManualProductPhotoController,
          ),
          ProductPhoto? Function(ManualProductPhotoState),
        )
      >[
        ('front', (photos) => photos.takeFrontPhoto(), (state) => state.front),
        (
          'nutrition table',
          (photos) => photos.takeNutritionTablePhoto(),
          (state) => state.nutritionTable,
        ),
      ]) {
    test('a late $name photo that arrives while the product saves is not '
        'used and reports photoLost (#764)', () async {
      final late = Completer<ProductPhoto?>();
      final repository = _FakePhotoRepository()..photos.add(_photo('first'));
      final (:container, :photos, product: _) = _setUp(repository);
      expect(await takeFirst(photos), ManualProductPhotoOutcome.read);
      repository.cameraError = ProductPhotoLostException(
        latePhoto: late.future,
      );
      final outcomes = <ManualProductPhotoOutcome>[];
      final retake = name == 'front'
          ? photos.takeFrontPhoto(onLatePhoto: outcomes.add)
          : photos.takeNutritionTablePhoto(onLatePhoto: outcomes.add);
      expect(await retake, ManualProductPhotoOutcome.photoLost);
      repository.saveGate = Completer<void>();
      final saving = photos.savePhotos(barcode: '4006381333931', name: 'Skyr');
      await pumpEventQueue();

      late.complete(_photo('late'));
      await pumpEventQueue();

      expect(outcomes, [ManualProductPhotoOutcome.photoLost]);
      expect(
        shown(container.read(manualProductPhotoControllerProvider(_config)))
            ?.path,
        'first',
      );
      repository.saveGate!.complete();
      await saving;
      expect(repository.saved, hasLength(1));
    });
  }

  test('a late front photo that arrives while another front photo is read '
      'is not used and reports photoLost (#764)', () async {
    final late = Completer<ProductPhoto?>();
    final repository = _FakePhotoRepository()
      ..cameraError = ProductPhotoLostException(latePhoto: late.future);
    final (:container, :photos, product: _) = _setUp(repository);
    final outcomes = <ManualProductPhotoOutcome>[];
    expect(
      await photos.takeFrontPhoto(onLatePhoto: outcomes.add),
      ManualProductPhotoOutcome.photoLost,
    );
    repository
      ..cameraError = null
      ..photos.add(_photo('retry'))
      ..frontGate = Completer<void>();
    final reading = photos.takeFrontPhoto();
    await pumpEventQueue();

    late.complete(_photo('late'));
    await pumpEventQueue();

    expect(outcomes, [ManualProductPhotoOutcome.photoLost]);
    expect(
      container.read(manualProductPhotoControllerProvider(_config)).front?.path,
      'retry',
    );
    repository.frontGate!.complete();
    expect(await reading, ManualProductPhotoOutcome.read);
  });

  test('a camera that fails reports cameraFailed, not an AI failure', () async {
    final repository = _FakePhotoRepository()
      ..cameraError = Exception('permission denied');
    final (container: _, :photos, product: _) = _setUp(
      repository,
      _FakeNutritionOcrRepository(),
    );

    expect(
      await photos.takeFrontPhoto(),
      ManualProductPhotoOutcome.cameraFailed,
    );
    expect(
      await photos.takeNutritionTablePhoto(),
      ManualProductPhotoOutcome.cameraFailed,
    );
  });

  test('a scanner that gives no answer reports photoLost (#764)', () async {
    final repository = _FakePhotoRepository()
      ..cameraError = ProductPhotoLostException(latePhoto: Future.value());
    final (container: _, :photos, product: _) = _setUp(
      repository,
      _FakeNutritionOcrRepository(),
    );

    expect(await photos.takeFrontPhoto(), ManualProductPhotoOutcome.photoLost);
    expect(
      await photos.takeNutritionTablePhoto(),
      ManualProductPhotoOutcome.photoLost,
    );
  });

  for (final (errorCode, expected) in [
    (
      NutritionLabelOcrErrorCodes.appCheckThrottled,
      ManualProductPhotoOutcome.appCheckThrottled,
    ),
    (
      NutritionLabelOcrErrorCodes.retakePhoto,
      ManualProductPhotoOutcome.retakePhoto,
    ),
    (
      NutritionLabelOcrErrorCodes.aiRequestFailed,
      ManualProductPhotoOutcome.failed,
    ),
  ]) {
    test('a nutrition table failing with $errorCode reports '
        '${expected.name}', () async {
      final repository = _FakePhotoRepository()..photos.add(_photo('table'));
      final ocr = _FakeNutritionOcrRepository()
        ..result = NutritionLabelOcrResult.failed(errorCode: errorCode);
      final (container: _, :photos, product: _) = _setUp(repository, ocr);

      expect(await photos.takeNutritionTablePhoto(), expected);
    });
  }

  test(
    'saving starts storing both photos and returns the front address',
    () async {
      final repository = _FakePhotoRepository()
        ..photos.addAll([_photo('front'), _photo('table')]);
      final (:container, :photos, product: _) = _setUp(repository);
      await photos.takeFrontPhoto();
      await photos.takeNutritionTablePhoto();

      final upload = await photos.savePhotos(
        barcode: '4006381333931',
        name: 'Haferflocken zart',
      );

      expect(upload?.frontAddress, 'gs://bucket/front.jpg');
      expect(
        container.read(manualProductPhotoControllerProvider(_config)).isBusy,
        isFalse,
      );
      expect(repository.saved.single.front?.path, 'front');
      expect(repository.saved.single.table?.path, 'table');
      expect(repository.saved.single.barcode, '4006381333931');
    },
  );

  test('saving without photos stores nothing', () async {
    final repository = _FakePhotoRepository();
    final (container: _, :photos, product: _) = _setUp(repository);

    expect(await photos.savePhotos(barcode: '', name: 'Brot'), isNull);
    expect(repository.saved, isEmpty);
  });

  group('a front photo without a package (#658)', () {
    test('is stored as a private photo; the table photo is shared', () async {
      final repository = _FakePhotoRepository()
        ..photos.addAll([_photo('junk'), _photo('table')])
        ..frontError = const ProductFrontNotProductException();
      final (container: _, :photos, product: _) = _setUp(repository);
      await photos.takeFrontPhoto();
      await photos.takeNutritionTablePhoto();

      final upload = await photos.savePhotos(
        barcode: '4006381333931',
        name: 'Brot',
      );

      expect(
        upload?.frontAddress,
        'gs://bucket/users/user-1/food_photos/front.jpg',
      );
      expect(repository.savedPrivate.single.path, 'junk');
      expect(repository.saved.single.front, isNull);
      expect(repository.saved.single.table?.path, 'table');
    });

    test('a new front photo with a package is shared again', () async {
      final repository = _FakePhotoRepository()
        ..photos.addAll([_photo('junk'), _photo('front')])
        ..frontError = const ProductFrontNotProductException();
      final (container: _, :photos, product: _) = _setUp(repository);
      await photos.takeFrontPhoto();

      repository.frontError = null;
      expect(await photos.takeFrontPhoto(), ManualProductPhotoOutcome.read);
      await photos.savePhotos(barcode: '4006381333931', name: 'Brot');

      expect(repository.savedPrivate, isEmpty);
      expect(repository.saved.single.front?.path, 'front');
    });

    test('a closed camera keeps the photo private', () async {
      final repository = _FakePhotoRepository()
        ..photos.addAll([_photo('junk'), null])
        ..frontError = const ProductFrontNotProductException();
      final (container: _, :photos, product: _) = _setUp(repository);
      await photos.takeFrontPhoto();

      expect(await photos.takeFrontPhoto(), ManualProductPhotoOutcome.canceled);
      await photos.savePhotos(barcode: '4006381333931', name: 'Brot');

      expect(repository.savedPrivate.single.path, 'junk');
      expect(repository.saved, isEmpty);
    });
  });

  test('the nutrition table photo is taken while the front is read', () async {
    final gate = Completer<void>();
    final repository = _FakePhotoRepository()
      ..photos.addAll([_photo('front'), _photo('table')])
      ..frontGate = gate;
    final (:container, :photos, product: _) = _setUp(repository);

    final front = photos.takeFrontPhoto();
    await pumpEventQueue();
    expect(
      container
          .read(manualProductPhotoControllerProvider(_config))
          .isReadingFront,
      isTrue,
    );

    final table = await photos.takeNutritionTablePhoto();
    gate.complete();

    expect(table, ManualProductPhotoOutcome.read);
    expect(await front, ManualProductPhotoOutcome.read);
    final state = container.read(manualProductPhotoControllerProvider(_config));
    expect(state.hasReadFront, isTrue);
    expect(state.hasReadNutritionTable, isTrue);
  });
}
