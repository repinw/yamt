// An HTTP client that answers every request with a small valid picture,
// because flutter_test answers every request with status 400, so that no
// photo could ever load in a widget test.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// While set, no photo request is answered until it completes, so that a
/// photo is "still loading" (U12, U21). Reset at the end of every test.
Completer<void>? photoGate;

/// Makes every HTTP request of the test return a picture, until the test
/// ends.
void servePhotos() {
  final bytes = img.encodePng(
    img.fill(img.Image(width: 8, height: 8), color: img.ColorRgb8(200, 40, 40)),
  );
  HttpOverrides.global = _PhotoOverrides(bytes);
  addTearDown(() {
    photoGate = null;
    HttpOverrides.global = null;
  });
}

/// A small picture whose colours depend on [url], so that photos differ.
List<int> _pictureFor(Uri url) {
  final seed = url.path.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0xffff);
  final picture = img.Image(width: 64, height: 64);
  img.fill(
    picture,
    color: img.ColorRgb8(60 + seed % 160, 60 + seed ~/ 7 % 160, 90),
  );
  img.fillCircle(
    picture,
    x: 32,
    y: 32,
    radius: 20,
    color: img.ColorRgb8(240 - seed % 90, 230, 200),
  );
  return img.encodePng(picture);
}

class _PhotoOverrides extends HttpOverrides {
  new(this.bytes);

  final List<int> bytes;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(bytes);
}

class _Client extends Fake implements HttpClient {
  new(this.bytes);

  final List<int> bytes;

  @override
  bool autoUncompress = true;

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = const Duration(seconds: 15);

  @override
  int? maxConnectionsPerHost;

  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _Request(_pictureFor(url), url, method);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async =>
      _Request(_pictureFor(url), url, 'GET');

  @override
  void close({bool force = false}) {}
}

class _Request extends Fake implements HttpClientRequest {
  new(this.bytes, this.uri, this.method);

  final List<int> bytes;

  @override
  final Uri uri;

  @override
  final String method;

  @override
  final HttpHeaders headers = _Headers();

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  int contentLength = -1;

  @override
  bool persistentConnection = true;

  @override
  bool bufferOutput = true;

  @override
  void add(List<int> data) {}

  @override
  void write(Object? object) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();

  @override
  Future<HttpClientResponse> close() async {
    await photoGate?.future;
    return _Response(bytes);
  }

  @override
  Future<HttpClientResponse> get done async {
    await photoGate?.future;
    return _Response(bytes);
  }

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {}
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  new(this.bytes);

  final List<int> bytes;

  @override
  int get statusCode => 200;

  @override
  String get reasonPhrase => 'OK';

  @override
  int get contentLength => bytes.length;

  @override
  bool get isRedirect => false;

  @override
  bool get persistentConnection => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _Headers()..set('content-type', 'image/png');

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Headers extends Fake implements HttpHeaders {
  final Map<String, List<String>> _map = {};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _map[name.toLowerCase()] = [value.toString()];
  }

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    (_map[name.toLowerCase()] ??= []).add(value.toString());
  }

  @override
  String? value(String name) => _map[name.toLowerCase()]?.join(',');

  @override
  List<String>? operator [](String name) => _map[name.toLowerCase()];

  @override
  void forEach(void Function(String name, List<String> values) action) =>
      _map.forEach(action);

  @override
  ContentType? get contentType => ContentType('image', 'png');

  @override
  int get contentLength => -1;

  @override
  void noFolding(String name) {}
}
