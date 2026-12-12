import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yamt/core/device/document_scanner.dart';

// Written against the planned named parameter `throwOnLostAnswer` (default
// false) of scanDocumentPages: it does not exist yet, so this file does not
// compile until the builder adds it. Fold it into document_scanner_test.dart
// afterwards.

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
  final binding = TestWidgetsFlutterBinding.instance;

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

  Future<void> awayAndBack(WidgetTester tester) async {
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
  }

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() => answerScanner((_) async => null));

  testWidgets('a caller that opts in gets the lost-answer error', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    answerScanner((_) => Completer<Object?>().future);
    Object? error;

    unawaited(
      scanDocumentPages(
        maxPages: 1,
        throwOnLostAnswer: true,
        fallbackPicker: _FakePicker(),
      ).then<void>((_) {}, onError: (Object e) => error = e),
    );
    await tester.pump();
    await awayAndBack(tester);
    await tester.pump(const Duration(seconds: 6));

    expect(error, isA<DocumentScanLostException>());
  });

  testWidgets('after a lost-looking wait of a caller that did not opt in, a '
      'later opted-in scan is not silently null', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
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
    await awayAndBack(tester);
    await tester.pump(const Duration(seconds: 6));

    final pages = await scanDocumentPages(
      maxPages: 1,
      throwOnLostAnswer: true,
      fallbackPicker: picker,
    );

    expect(pages, ['/tmp/fallback.jpg']);
    expect(picker.calls, 1);
  });
}
