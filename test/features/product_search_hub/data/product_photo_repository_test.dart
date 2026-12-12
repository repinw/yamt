import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:file/file.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:yamt/features/product_search_hub/data/'
    'photo_upload_repository.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';

final _photo = ProductPhoto(
  path: '/tmp/front.jpg',
  bytes: Uint8List.fromList([1, 2]),
  mimeType: 'image/jpeg',
);

class _FakeImageCache extends Fake implements BaseCacheManager {
  final files = <String, Uint8List>{};

  @override
  Future<File> putFile(
    String url,
    Uint8List fileBytes, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) async {
    files[url] = fileBytes;
    return _FakeFile();
  }
}

class _FakeFile extends Fake implements File;

class _FakeStorage extends Fake implements FirebaseStorage {
  new({this.failingFile});

  final String? failingFile;
  final uploads = <String>[];

  @override
  Reference ref([String? path]) => _FakeReference(this, path!);
}

class _FakeReference extends Fake implements Reference {
  new(this._storage, this.fullPath);

  final _FakeStorage _storage;

  @override
  final String fullPath;

  @override
  String get bucket => 'bucket';

  @override
  Reference child(String path) => _FakeReference(_storage, '$fullPath/$path');

  @override
  UploadTask putData(Uint8List data, [SettableMetadata? metadata]) {
    _storage.uploads.add(fullPath.split('/').last);
    final fails = fullPath.endsWith('/${_storage.failingFile}');
    return _FakeUploadTask(
      fails
          ? Future.error(FirebaseException(plugin: 'storage'))
          : Future.value(_FakeSnapshot()),
    );
  }
}

class _FakeSnapshot extends Fake implements TaskSnapshot;

/// Like the SDK task, a Future of TaskSnapshot.
class _FakeUploadTask extends Fake implements UploadTask {
  new(this._result);

  final Future<TaskSnapshot> _result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(TaskSnapshot value) onValue, {
    Function? onError,
  }) => _result.then(onValue, onError: onError);
}

ProductPhotoRepository _repository({
  FirebaseStorage? storage,
  _FakeImageCache? imageCache,
  String? response,
  String? scannedBarcode,
  void Function(Map<String, Object?> inputs)? onRequest,
}) {
  return ProductPhotoRepository(
    imagePicker: ImagePicker(),
    storage: storage,
    ownerId: storage == null ? null : 'user-1',
    templateClient: (inputs) async {
      onRequest?.call(inputs);
      return response;
    },
    barcodeReader: (_) async => scannedBarcode,
    imageCache: imageCache ?? _FakeImageCache(),
    uploads: PhotoUploadRepository(
      storage: storage,
      ownerId: storage == null ? null : 'user-1',
      folder: () async => _uploadFolder,
    ),
  );
}

late io.Directory _uploadFolder;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    _uploadFolder = io.Directory.systemTemp.createTempSync('photo_uploads');
    addTearDown(() => _uploadFolder.deleteSync(recursive: true));
  });

  test('sends the photo and reads the package front', () async {
    Map<String, Object?>? sent;
    final repository = _repository(
      response: jsonEncode({
        'status': 'ok',
        'name': ' Haferflocken zart ',
        'brand': 'REWE Bio',
        'quantity_label': '500 g',
        'piece_count': 10.0,
        'piece_weight': 50,
        'piece_weight_unit': 'g',
        'piece_name': ' Beutel ',
        'barcode': '4006381333931',
      }),
      onRequest: (inputs) => sent = inputs,
    );

    final details = await repository.loadFrontDetails(_photo);

    expect(sent, {
      'mimeType': 'image/jpeg',
      'imageData': base64Encode([1, 2]),
    });
    expect(details.name, 'Haferflocken zart');
    expect(details.brand, 'REWE Bio');
    expect(details.quantityLabel, '500 g');
    expect(details.pieceCount, 10);
    expect(details.pieceWeight, 50);
    expect(details.pieceWeightUnit, 'g');
    expect(details.pieceName, 'Beutel');
    expect(details.barcode, '4006381333931');
  });

  test('drops an AI barcode with a wrong check digit', () async {
    final repository = _repository(
      response: jsonEncode({
        'status': 'ok',
        'name': 'Haferflocken',
        'barcode': '4006381333932',
      }),
    );

    final details = await repository.loadFrontDetails(_photo);

    expect(details.barcode, isNull);
  });

  test('a photo without a package throws', () {
    final repository = _repository(
      response: jsonEncode({'status': 'not_product'}),
    );

    expect(
      () => repository.loadFrontDetails(_photo),
      throwsA(isA<ProductFrontNotProductException>()),
    );
  });

  test('an unreadable name throws', () {
    final repository = _repository(
      response: jsonEncode({'status': 'ok', 'brand': 'Milka'}),
    );

    expect(
      () => repository.loadFrontDetails(_photo),
      throwsA(isA<ProductFrontUnreadableException>()),
    );
  });

  test('keeps only valid barcodes from the scanner', () async {
    expect(
      await _repository(scannedBarcode: '4006381333931').loadBarcode(_photo),
      '4006381333931',
    );
    expect(
      await _repository(scannedBarcode: '12345').loadBarcode(_photo),
      isNull,
    );
    expect(await _repository().loadBarcode(_photo), isNull);
  });

  test('storing photos needs a signed-in user', () {
    expect(
      () => _repository().saveProductPhotos(
        front: _photo,
        nutritionTable: null,
        barcode: '',
        name: 'Brot',
      ),
      throwsStateError,
    );
  });

  test(
    'returns the front address before the upload and caches the photo',
    () async {
      final storage = _FakeStorage();
      final cache = _FakeImageCache();

      final upload = await _repository(storage: storage, imageCache: cache)
          .saveProductPhotos(
            front: _photo,
            nutritionTable: _photo,
            barcode: '4006381333931',
            name: 'Brot',
          );

      expect(
        upload.frontAddress,
        matches(
          RegExp(r'^gs://bucket/product_images/user-1/[^/]+/front\.jpg$'),
        ),
      );
      expect(cache.files[upload.frontAddress], _photo.bytes);
      await upload.done;
      expect(
        storage.uploads,
        unorderedEquals(['nutrition_table.jpg', 'front.jpg']),
      );
    },
  );

  test('a failed nutrition table upload is only logged', () async {
    final upload =
        await _repository(
          storage: _FakeStorage(failingFile: 'nutrition_table.jpg'),
        ).saveProductPhotos(
          front: _photo,
          nutritionTable: _photo,
          barcode: '',
          name: 'Brot',
        );

    await expectLater(upload.done, completes);
  });

  test('a private front photo goes to the own food photos, not the shared '
      'product images (#658)', () async {
    final storage = _FakeStorage();
    final cache = _FakeImageCache();

    final upload = await _repository(
      storage: storage,
      imageCache: cache,
    ).savePrivateFrontPhoto(_photo);

    expect(
      upload.frontAddress,
      matches(RegExp(r'^gs://bucket/users/user-1/food_photos/[^/]+\.jpg$')),
    );
    expect(cache.files[upload.frontAddress], _photo.bytes);
    await upload.done;
    expect(storage.uploads, [upload.frontAddress!.split('/').last]);
  });

  test('storing a private photo needs a signed-in user', () {
    expect(() => _repository().savePrivateFrontPhoto(_photo), throwsStateError);
  });

  test('a failed front upload fails the upload', () async {
    final upload =
        await _repository(storage: _FakeStorage(failingFile: 'front.jpg'))
            .saveProductPhotos(
              front: _photo,
              nutritionTable: null,
              barcode: '',
              name: 'Brot',
            );

    await expectLater(upload.done, throwsA(isA<FirebaseException>()));
  });

  group('a scan that gives no answer (#764)', () {
    const channel = MethodChannel('cunning_document_scanner');
    final binding = TestWidgetsFlutterBinding.instance;
    late String jpegPath;

    setUp(() {
      jpegPath = '${_uploadFolder.path}/late.jpg';
      io.File(jpegPath)
          .writeAsBytesSync(img.encodeJpg(img.Image(width: 16, height: 16)));
    });
    tearDown(() {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    });

    Future<ProductPhotoLostException> lose(
      WidgetTester tester,
      Completer<Object?> answer,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'scanDocuments') return await answer.future;
        return null;
      });
      Object? error;
      unawaited(
        _repository().loadCameraPhoto().then<void>(
          (_) {},
          onError: (Object e) => error = e,
        ),
      );
      await tester.pump();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 6));
      return error! as ProductPhotoLostException;
    }

    // The photo is cleaned in an isolate, so real time has to pass.
    Future<ProductPhoto?> late(
      WidgetTester tester,
      ProductPhotoLostException lost,
    ) async {
      var done = false;
      ProductPhoto? photo;
      unawaited(
        lost.latePhoto.then((value) {
          photo = value;
          done = true;
        }),
      );
      for (var i = 0; i < 40 && !done; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }
      expect(done, isTrue, reason: 'the late photo never settled');
      return photo;
    }

    testWidgets('throws ProductPhotoLostException whose late photo is a '
        'cleaned JPEG', (tester) async {
      final answer = Completer<Object?>();
      final lost = await lose(tester, answer);

      answer.complete({
        'images': [jpegPath],
        'pdf': null,
        'discardedPages': 0,
      });
      final photo = await late(tester, lost);

      expect(photo, isNotNull);
      expect(photo!.mimeType, 'image/jpeg');
      expect(photo.path, jpegPath);
      expect(photo.bytes, isNotEmpty);
    });

    testWidgets('has no late photo when the scan ends without a page', (
      tester,
    ) async {
      final answer = Completer<Object?>();
      final lost = await lose(tester, answer);

      answer.complete({'images': <String>[], 'pdf': null, 'discardedPages': 0});

      expect(await late(tester, lost), isNull);
    });
  });
}
