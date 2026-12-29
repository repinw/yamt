// The camera under the search field, for the tests of the search (#350).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../helpers/fake_mobile_scanner_platform.dart';

/// Shows [code] to the camera under the search field and lets the search
/// answer. Taps "Scannen" first unless the camera is already open.
Future<void> scanUnderField(WidgetTester tester, String code) async {
  final platform = MobileScannerPlatform.instance;
  final camera = platform is FakeMobileScannerPlatform
      ? platform
      : FakeMobileScannerPlatform.install();
  if (!camera.isRunning) {
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settleCamera(tester);
  }
  camera.scan(code);
  await settleCamera(tester);
}

/// Lets camera, search and pages settle.
Future<void> settleCamera(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Answers the phone's question for the camera with [answer]; [onRequest]
/// runs when the app asks. [couldAsk] is whether the phone may still ask.
/// Returns the calls the app makes, in order.
List<String> fakeCameraPermission(
  WidgetTester tester, {
  PermissionStatus answer = PermissionStatus.granted,
  bool couldAsk = true,
  void Function()? onRequest,
}) {
  const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'shouldShowRequestPermissionRationale':
          return couldAsk;
        case 'requestPermissions':
          onRequest?.call();
          return {Permission.camera.value: answer.index};
        case 'openAppSettings':
          return true;
      }
      return null;
    });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return calls;
}
