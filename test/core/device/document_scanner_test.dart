import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yamt/core/device/document_scanner.dart';

class _FakePicker extends Fake implements ImagePicker {
  int calls = 0;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    calls++;
    return XFile('/tmp/fallback.jpg');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('cunning_document_scanner');

  // Like native 3.1.0: only scanDocuments and cleanCache exist.
  void answerScanner(Future<Object?> Function(MethodCall call) scan) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'cleanCache':
              return null;
            case 'scanDocuments':
              return await scan(call);
          }
          throw MissingPluginException(call.method);
        });
  }

  Map<String, Object?> result(List<String> images) => {
    'images': images,
    'pdf': null,
    'discardedPages': 0,
  };

  tearDown(() => answerScanner((_) async => null));

  test('calls the scanner the way the package itself does', () async {
    // The package's own call pins the method and argument names, so a
    // renamed method in a plugin upgrade fails here (#984).
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannelCunningDocumentScanner.channel, (
          call,
        ) async {
          calls.add(call);
          return result(['/tmp/a.jpg']);
        });

    await MethodChannelCunningDocumentScanner().scanDocuments(
      noOfPages: 1,
      scannerSource: ScannerSource.camera,
      output: ScanOutput.images,
      androidScannerMode: AndroidScannerMode.full,
      iosScannerOptions: IosScannerOptions(imageFormat: IosImageFormat.jpg),
    );
    await scanDocumentPages(maxPages: 1, fallbackPicker: _FakePicker());

    final [package, ours] = [
      for (final call in calls)
        if (call.method != 'cleanCache') call,
    ];
    expect(ours.method, package.method);
    expect(
      (ours.arguments as Map).keys.toSet(),
      (package.arguments as Map).keys.toSet(),
    );
  });

  test('returns the scanned pages', () async {
    late MethodCall request;
    answerScanner((call) async {
      request = call;
      return result(['/tmp/a.jpg', '/tmp/b.jpg']);
    });
    final picker = _FakePicker();

    final pages = await scanDocumentPages(maxPages: 3, fallbackPicker: picker);

    expect(pages, ['/tmp/a.jpg', '/tmp/b.jpg']);
    expect(request.method, 'scanDocuments');
    final arguments = request.arguments as Map;
    expect(arguments['noOfPages'], 3);
    expect(arguments['scannerSource'], 'camera');
    expect(arguments['output'], 'images');
    expect(arguments['androidScannerMode'], 'full');
    expect(arguments['iosScannerOptions'], containsPair('imageFormat', 'jpg'));
    expect(picker.calls, 0);
  });

  test(
    'a scan with the gallery asks the scanner for camera and gallery',
    () async {
      late MethodCall request;
      answerScanner((call) async {
        request = call;
        return result(['/tmp/a.jpg']);
      });

      await scanDocumentPages(maxPages: 1, allowGallery: true);

      expect(request.method, 'scanDocuments');
      expect((request.arguments as Map)['scannerSource'], 'camera_and_gallery');
    },
  );

  test('a canceled scan returns null without the camera', () async {
    answerScanner((_) async => null);
    final picker = _FakePicker();

    expect(
      await scanDocumentPages(maxPages: 1, fallbackPicker: picker),
      isNull,
    );
    expect(picker.calls, 0);
  });

  test(
    'a scan without a page and without a cancel takes a camera photo',
    () async {
      answerScanner((_) async => result([]));
      final picker = _FakePicker();

      final pages = await scanDocumentPages(
        maxPages: 1,
        fallbackPicker: picker,
      );

      expect(pages, ['/tmp/fallback.jpg']);
      expect(picker.calls, 1);
    },
  );

  test('a failing scanner falls back to a camera photo', () async {
    answerScanner((_) async => throw PlatformException(code: 'unavailable'));
    final picker = _FakePicker();

    final pages = await scanDocumentPages(maxPages: 1, fallbackPicker: picker);

    expect(pages, ['/tmp/fallback.jpg']);
    expect(picker.calls, 1);
  });

  test('a scan already running returns null without the camera', () async {
    answerScanner((_) async => throw PlatformException(code: 'ALREADY_ACTIVE'));
    final picker = _FakePicker();

    expect(
      await scanDocumentPages(maxPages: 1, fallbackPicker: picker),
      isNull,
    );
    expect(picker.calls, 0);
  });

  test('a denied camera throws without the camera', () async {
    answerScanner(
      (_) async => throw PlatformException(code: 'permission_denied'),
    );
    final picker = _FakePicker();

    await expectLater(
      scanDocumentPages(maxPages: 1, fallbackPicker: picker),
      throwsA(isA<CunningDocumentScannerException>()),
    );
    expect(picker.calls, 0);
  });

  test('a scanner method that is not implemented throws, no camera', () async {
    answerScanner((_) async => throw MissingPluginException('scanDocuments'));
    final picker = _FakePicker();

    await expectLater(
      scanDocumentPages(maxPages: 1, fallbackPicker: picker),
      throwsA(isA<MissingPluginException>()),
    );
    expect(picker.calls, 0);
  });
}
