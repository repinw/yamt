import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Platform side of url_launcher: answers the plugin's method channel and
/// records what the app asks for.
class FakeUrlLauncher {
  /// Answer of "launch": false means "the phone cannot open it".
  bool opens = true;

  /// When true, "launch" throws a [PlatformException], as Android does when no
  /// app opens the address.
  bool throws = false;

  /// Every address handed over, in order.
  final List<String> urls = <String>[];

  /// True for each hand-over that asked for the browser outside the app, that
  /// is neither the in-app browser view (useSafariVC) nor a web view.
  final List<bool> outsideApp = <bool>[];

  static const _channel = MethodChannel('plugins.flutter.io/url_launcher');

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, _handle);
  }

  void uninstall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  }

  Future<Object?> _handle(MethodCall call) async {
    switch (call.method) {
      case 'canLaunch':
        return opens;
      case 'launch':
        final args = Map<Object?, Object?>.from(call.arguments as Map);
        urls.add(args['url']! as String);
        outsideApp.add(
          args['useSafariVC'] == false && args['useWebView'] == false,
        );
        if (throws) {
          throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
        }
        return opens;
    }
    return null;
  }
}
