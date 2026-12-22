import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A fake of the icon server of #967 (`POST` and `GET https://api.yamt.de/icons`).
///
/// No test may reach the real server: every unknown name asked there is stored
/// for everyone and costs the daily quota. Give [client] to the app through
/// `itemIconHttpClientProvider` (in `lib/core/data/item_icon_repository.dart`).
/// This file imports nothing of `lib/`, so it compiles before the code does.
///
/// What the fake does:
/// - `POST /icons` with `{"names": [...]}`: for each asked name it answers
///   from [answers] (an icon name), `null` (nothing fits; also for a name that
///   [answers] does not hold) or "later" (names in [later]). The answer is
///   `{"ok", "generation", "pictures", "icons", "later"}`.
/// - A request that the real server would refuse (0 names, more than 50
///   names, a name of 0 or more than 100 characters, a body over 32 KB) is
///   answered with status 400 and listed in [refusedPosts]. Tests assert that
///   it stays empty ("never sent").
/// - `GET /icons` answers `{"ok", "pictures", "icons": {icon: {svg, de, en}}}`
///   with [drawings].
/// - Any other method or address is answered with 404 and listed in
///   [strangeRequests]; the fake fails the test at tear-down if it is not
///   empty.
///
/// What a test can set: [answers], [later], [generation], [pictures],
/// [drawings] (including a broken drawing), [postFault] and [getFault], and
/// [hold] / [release] to keep the answers back while the test looks at the
/// letter.
///
/// What a test reads: [requests] (all, in order), [posts], [gets],
/// [askedBatches] (the names of each POST), [askedNames] (all names, in
/// order). Never assert the total number of requests: a `GET` for new
/// drawings is allowed whenever [pictures] differs from the drawings the app
/// carries. Look at [askedNames] and [askedBatches] for "what was sent".
class FakeItemIconServer {
  /// Creates the fake. [pictures] is the state of the drawings the server
  /// names; the default is the state the app carries (the bundled file).
  new({
    this.generation = 1,
    this.pictures = bundledPictures,
    Map<String, String?>? answers,
    Set<String>? later,
    Map<String, String>? drawings,
    this.answerForOthers,
  }) : answers = {...?answers},
       later = {...?later},
       drawings = {...?drawings} {
    addTearDown(() {
      expect(
        strangeRequests,
        isEmpty,
        reason: 'the app only talks to POST and GET $address',
      );
    });
    client = MockClient(_handle);
  }

  /// The one address of the server.
  static final Uri address = Uri.parse('https://api.yamt.de/icons');

  /// The state of the drawings in the file that the app carries.
  static const bundledPictures = '1b5e68521682';

  /// The client for `itemIconHttpClientProvider`.
  late final http.Client client;

  /// What the server names as the state of its list. A test raises it to
  /// mean "the server asked again for everything" (G5).
  int generation;

  /// What the server names as the state of its drawings. Another value than
  /// [bundledPictures] tells the app to fetch the drawings (G9).
  String pictures;

  /// The icon for each name, by the name as sent. A name that is not here
  /// (or has the value null) is answered "nothing fits".
  final Map<String, String?> answers;

  /// The icon for a name that [answers] does not hold; null: "nothing fits".
  String? answerForOthers;

  /// Names answered "later" (not now, ask again at the next start).
  final Set<String> later;

  /// The drawings of `GET /icons`: icon name to SVG text. [drawingOf] makes a
  /// small valid one.
  final Map<String, String> drawings;

  /// What `POST` does instead of answering. null: it answers.
  IconServerFault? postFault;

  /// What `GET` does instead of answering. null: it answers.
  IconServerFault? getFault;

  /// How long a [IconServerFault.silent] answer takes: longer than any time
  /// the app waits. The test pumps past it before it ends, because a pending
  /// timer fails a test.
  Duration silentFor = const Duration(minutes: 10);

  /// Every request, in order.
  final List<IconRequest> requests = [];

  /// Posts that the real server would refuse; kept apart.
  final List<IconRequest> refusedPosts = [];

  /// Requests to another address or with another method.
  final List<IconRequest> strangeRequests = [];

  Completer<void>? _gate;

  /// The `POST` requests, in order.
  List<IconRequest> get posts => [
    for (final request in requests)
      if (request.method == 'POST') request,
  ];

  /// The `GET` requests, in order.
  List<IconRequest> get gets => [
    for (final request in requests)
      if (request.method == 'GET') request,
  ];

  /// The names of each `POST`, in order.
  List<List<String>> get askedBatches => [
    for (final request in posts) request.names,
  ];

  /// All names asked, in order, with repeats.
  List<String> get askedNames => [for (final batch in askedBatches) ...batch];

  /// Keeps every answer back until [release] (the page shows the letter).
  void hold() => _gate = Completer<void>();

  /// Lets the held answers go.
  void release() {
    final gate = _gate;
    _gate = null;
    if (gate != null && !gate.isCompleted) gate.complete();
  }

  /// A small valid drawing for the icon [name].
  static String drawingOf(String name) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">\n'
      '<title>$name</title><circle cx="12" cy="12" r="9" fill="#d9822b"/>\n'
      '</svg>';

  /// Adds a small valid drawing for each of [names] to [drawings].
  void drawAll(Iterable<String> names) {
    for (final name in names) {
      drawings[name] = drawingOf(name);
    }
  }

  Future<http.Response> _handle(http.Request request) async {
    final recorded = IconRequest._(
      method: request.method,
      url: request.url,
      body: request.body,
    );
    final isPost = request.method == 'POST';
    final isGet = request.method == 'GET';
    if (request.url != address || !(isPost || isGet)) {
      strangeRequests.add(recorded);
      return http.Response('{"ok":false}', 404);
    }
    requests.add(recorded);
    final gate = _gate;
    if (gate != null) await gate.future;
    final fault = isPost ? postFault : getFault;
    switch (fault) {
      case IconServerFault.unreachable:
        throw const SocketException('no network (fake)');
      case IconServerFault.silent:
        await Future<void>.delayed(silentFor);
        throw TimeoutException('no answer (fake)');
      case IconServerFault.errorStatus:
        return http.Response('{"ok":false}', 500);
      case IconServerFault.unreadableBody:
        return http.Response('this is not json', 200);
      case null:
        break;
    }
    return isPost ? _answerPost(recorded) : _answerGet();
  }

  http.Response _answerPost(IconRequest request) {
    final names = request.namesOrNull;
    final tooBig = utf8.encode(request.body).length > 32 * 1024;
    final invalid =
        names == null ||
        names.isEmpty ||
        names.length > 50 ||
        tooBig ||
        names.any((name) => name.isEmpty || name.length > 100);
    if (invalid) {
      refusedPosts.add(request);
      return http.Response('{"ok":false}', 400);
    }
    final icons = <String, String?>{};
    final laterNames = <String>[];
    for (final name in names) {
      if (later.contains(name)) {
        laterNames.add(name);
      } else {
        icons[name] = answers.containsKey(name)
            ? answers[name]
            : answerForOthers;
      }
    }
    return _json({
      'ok': true,
      'generation': generation,
      'pictures': pictures,
      'icons': icons,
      'later': laterNames,
    });
  }

  http.Response _answerGet() => _json({
    'ok': true,
    'pictures': pictures,
    'icons': {
      for (final entry in drawings.entries)
        entry.key: {'svg': entry.value, 'de': entry.key, 'en': entry.key},
    },
  });

  http.Response _json(Map<String, Object?> body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// What the fake does instead of a proper answer.
enum IconServerFault {
  /// No network: the call throws.
  unreachable,

  /// The server answers status 500.
  errorStatus,

  /// The server answers 200 with a body that is not JSON.
  unreadableBody,

  /// The server does not answer in time (see `silentFor`).
  silent,
}

/// One request that the fake saw.
class IconRequest {
  const new _({required this.method, required this.url, required this.body});

  /// `GET` or `POST`.
  final String method;

  /// The address with query.
  final Uri url;

  /// The raw body, for example `{"names":["Milch"]}`.
  final String body;

  /// The names of a `POST`, or null if the body is no object with `names`.
  List<String>? get namesOrNull {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['names'] is List) {
        return [for (final name in decoded['names'] as List) '$name'];
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  /// The names of a `POST`; empty for anything else.
  List<String> get names => namesOrNull ?? const [];

  /// The keys of the JSON object of the body (to show "only the name goes").
  Set<String> get bodyKeys {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded.keys.toSet();
    } on FormatException {
      return {};
    }
    return {};
  }
}

/// Pumps in steps of 100 ms (fake time) until [done] is true, at most
/// [limit]. Use it where the app asks "in the background": a fixed number of
/// pumps is not safe, because the app may collect names before it asks.
/// Returns whether [done] became true.
Future<bool> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration limit = const Duration(seconds: 15),
}) async {
  var waited = Duration.zero;
  while (!done() && waited < limit) {
    await tester.pump(const Duration(milliseconds: 100));
    waited += const Duration(milliseconds: 100);
  }
  return done();
}

/// Waits the same bound as [pumpUntil] without a condition: for "this name is
/// not sent", look at the server after it.
Future<void> pumpForAsking(WidgetTester tester) async {
  await pumpUntil(tester, () => false);
}
