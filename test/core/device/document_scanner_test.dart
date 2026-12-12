import 'dart:async';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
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

  test(
    'a second scan while ours runs returns null without the camera',
    () async {
      // Like the plugin: one pending scan at a time.
      final first = Completer<Object?>();
      var running = false;
      answerScanner((_) async {
        if (running) throw PlatformException(code: 'ALREADY_ACTIVE');
        running = true;
        return await first.future;
      });
      final picker = _FakePicker();

      final firstScan = scanDocumentPages(maxPages: 1, fallbackPicker: picker);
      await pumpEventQueue();
      final second = await scanDocumentPages(
        maxPages: 1,
        fallbackPicker: picker,
      );
      first.complete(result(['/tmp/a.jpg']));

      expect(second, isNull);
      expect(await firstScan, ['/tmp/a.jpg']);
      expect(picker.calls, 0);
    },
  );

  test(
    'a scanner stuck on a lost scan of an earlier call takes a camera photo',
    () async {
      // The plugin keeps a scan pending whose answer never came (#764);
      // every later scan gets ALREADY_ACTIVE although none of ours runs.
      answerScanner(
        (_) async => throw PlatformException(code: 'ALREADY_ACTIVE'),
      );
      final picker = _FakePicker();

      final pages = await scanDocumentPages(
        maxPages: 1,
        throwOnLostAnswer: true,
        fallbackPicker: picker,
      );

      expect(pages, ['/tmp/fallback.jpg']);
      expect(picker.calls, 1);
    },
  );

  test('a caller that did not opt in gets no camera photo from a stuck '
      'scanner', () async {
    answerScanner((_) async => throw PlatformException(code: 'ALREADY_ACTIVE'));
    final picker = _FakePicker();

    final pages = await scanDocumentPages(maxPages: 1, fallbackPicker: picker);

    expect(pages, isNull);
    expect(picker.calls, 0);
  });

  group('a scan whose answer is lost (#764)', () {
    final binding = TestWidgetsFlutterBinding.instance;

    Future<void> leaveApp(WidgetTester tester) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
    }

    Future<void> returnToApp(WidgetTester tester) async {
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
    }

    testWidgets('throws a lost-scan error, not a camera photo, a few seconds '
        'after the app is back', (tester) async {
      final never = Completer<Object?>();
      answerScanner((_) => never.future);
      final picker = _FakePicker();
      Object? error;

      unawaited(
        scanDocumentPages(
          maxPages: 1,
          throwOnLostAnswer: true,
          fallbackPicker: picker,
        ).then<void>((_) {}, onError: (Object e) => error = e),
      );
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(error, isNull);

      await tester.pump(const Duration(seconds: 5));

      expect(error, isA<DocumentScanLostException>());
      expect(picker.calls, 0);
    });

    Future<DocumentScanLostException> loseScan(
      WidgetTester tester,
      Completer<Object?> answer,
    ) async {
      answerScanner((_) => answer.future);
      Object? error;
      unawaited(
        scanDocumentPages(
          maxPages: 1,
          throwOnLostAnswer: true,
          fallbackPicker: _FakePicker(),
        ).then<void>((_) {}, onError: (Object e) => error = e),
      );
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 6));
      return error! as DocumentScanLostException;
    }

    testWidgets('the lost scan hands back the pages that come late', (
      tester,
    ) async {
      final answer = Completer<Object?>();
      final lost = await loseScan(tester, answer);

      answer.complete(result(['/tmp/late.jpg']));

      expect(await lost.lateAnswer, ['/tmp/late.jpg']);
    });

    testWidgets('the lost scan hands back null for a late empty answer', (
      tester,
    ) async {
      final answer = Completer<Object?>();
      final lost = await loseScan(tester, answer);

      answer.complete(result(const []));

      expect(await lost.lateAnswer, isNull);
    });

    testWidgets('the lost scan hands back null for a late failure, no throw', (
      tester,
    ) async {
      final answer = Completer<Object?>();
      final lost = await loseScan(tester, answer);

      answer.completeError(PlatformException(code: 'scan_failed'));

      expect(await lost.lateAnswer, isNull);
    });

    testWidgets('the lost scan hands back null for a late cancel', (
      tester,
    ) async {
      final answer = Completer<Object?>();
      final lost = await loseScan(tester, answer);

      answer.complete(null);

      expect(await lost.lateAnswer, isNull);
    });

    testWidgets('a caller that did not ask for the lost-answer error still '
        'gets the pages that come late', (tester) async {
      // The shopping import and the other scan callers do not handle a lost
      // scan; only the product editor opts in.
      final answer = Completer<Object?>();
      answerScanner((_) => answer.future);
      final picker = _FakePicker();
      List<String>? pages;
      Object? error;

      unawaited(
        scanDocumentPages(
          maxPages: 1,
          fallbackPicker: picker,
        ).then((value) => pages = value, onError: (Object e) => error = e),
      );
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 4));
      answer.complete(result(['/tmp/slow.jpg']));
      await tester.pump(const Duration(seconds: 1));

      expect(error, isNull);
      expect(pages, ['/tmp/slow.jpg']);
      expect(picker.calls, 0);
    });

    testWidgets('after a lost-looking wait of a caller that did not opt in, '
        'a later opted-in scan is not silently null', (tester) async {
      var scans = 0;
      // The first scan never answers; the real plugin then refuses the next
      // one with ALREADY_ACTIVE.
      answerScanner((_) {
        scans++;
        if (scans == 1) return Completer<Object?>().future;
        throw PlatformException(code: 'ALREADY_ACTIVE');
      });
      final picker = _FakePicker();
      unawaited(scanDocumentPages(maxPages: 1, fallbackPicker: picker));
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 6));

      final pages = await scanDocumentPages(
        maxPages: 1,
        throwOnLostAnswer: true,
        fallbackPicker: picker,
      );

      expect(pages, ['/tmp/fallback.jpg']);
      expect(picker.calls, 1);
    });

    testWidgets('the late end of an old scan does not free a newer scan', (
      tester,
    ) async {
      final old = Completer<Object?>();
      final newer = Completer<Object?>();
      var scans = 0;
      answerScanner((_) {
        scans++;
        return scans == 1 ? old.future : newer.future;
      });
      final picker = _FakePicker();
      unawaited(scanDocumentPages(maxPages: 1, fallbackPicker: picker));
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 6));
      // The old scan counts as lost, so a newer one may start.
      unawaited(scanDocumentPages(maxPages: 1, fallbackPicker: picker));
      await tester.pump();
      expect(scans, 2);

      old.complete(result(['/tmp/old.jpg']));
      await tester.pump();
      // The newer scan still runs: a third call is turned away at once.
      final third = await scanDocumentPages(
        maxPages: 1,
        fallbackPicker: picker,
      );

      expect(third, isNull);
      expect(scans, 2);
      newer.complete(null);
      await tester.pump();
    });

    testWidgets('an answer that comes shortly after the app is back counts', (
      tester,
    ) async {
      final answer = Completer<Object?>();
      answerScanner((_) => answer.future);
      final picker = _FakePicker();
      List<String>? pages;

      unawaited(
        scanDocumentPages(
          maxPages: 1,
          fallbackPicker: picker,
        ).then((value) => pages = value),
      );
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 1));
      answer.complete(result(['/tmp/a.jpg']));
      await tester.pump(const Duration(seconds: 5));

      expect(pages, ['/tmp/a.jpg']);
      expect(picker.calls, 0);
    });

    testWidgets('on iOS the app coming back is no loss', (tester) async {
      // The plugin's sheets on iOS keep the app on screen, so the app can
      // come back while they are still open.
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final answer = Completer<Object?>();
      answerScanner((_) => answer.future);
      final picker = _FakePicker();
      List<String>? pages;

      unawaited(
        scanDocumentPages(
          maxPages: 1,
          fallbackPicker: picker,
        ).then((value) => pages = value),
      );
      await tester.pump();
      await leaveApp(tester);
      await returnToApp(tester);
      await tester.pump(const Duration(seconds: 10));
      expect(picker.calls, 0);

      answer.complete(result(['/tmp/a.jpg']));
      await tester.pump();
      debugDefaultTargetPlatformOverride = null;

      expect(pages, ['/tmp/a.jpg']);
    });

    testWidgets('a short glance away before the scanner opens is no loss', (
      tester,
    ) async {
      // The scanner can take a while to open, for example while Play
      // services download it; a pulled-down notification shade only makes
      // the app inactive.
      final answer = Completer<Object?>();
      answerScanner((_) => answer.future);
      final picker = _FakePicker();
      List<String>? pages;

      unawaited(
        scanDocumentPages(
          maxPages: 1,
          fallbackPicker: picker,
        ).then((value) => pages = value),
      );
      await tester.pump();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 10));
      expect(picker.calls, 0);

      answer.complete(result(['/tmp/a.jpg']));
      await tester.pump();

      expect(pages, ['/tmp/a.jpg']);
    });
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
