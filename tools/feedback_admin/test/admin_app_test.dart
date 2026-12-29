import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:feedback_admin/src/access.dart';
import 'package:feedback_admin/src/admin_app.dart';
import 'package:feedback_admin/src/report.dart';
import 'package:feedback_admin/src/report_reply.dart';
import 'package:feedback_admin/src/report_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Gate implements AccessGate {
  new(this.access);

  final Access access;
  int signIns = 0;

  @override
  Stream<Access> watch() => Stream.value(access);

  @override
  Future<void> signIn() async => signIns++;

  @override
  Future<void> signOut() async {}
}

class _Server extends FakeFirebaseFirestore {
  bool fails = false;
  bool hangs = false;

  @override
  Future<void> maybeThrowSecurityException(String path, Object? method) async {
    if (hangs) await Completer<void>().future;
    if (fails) throw FirebaseException(plugin: 'cloud_firestore', code: 'x');
  }
}

Future<void> _seed(
  _Server server,
  String id, {
  required int day,
  String status = 'new',
  List<String> pictures = const [],
  String? fixedVersion,
}) => server.doc('feedback/$id').set({
  'uid': 'k3FqAbC9xT',
  'text': 'Text $id',
  'pictures': pictures,
  'app_version': '3.12.0',
  'platform': 'android',
  'page': '/home/calories',
  'language': 'de',
  'created_at': Timestamp.fromDate(DateTime(2026, 11, day, 18, 42)),
  'status': status,
  'fixed_version': ?fixedVersion,
});

Future<_Gate> _pump(
  WidgetTester tester,
  _Server server, {
  Access access = Access.granted,
  Size size = const Size(1400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final gate = _Gate(access);
  await tester.pumpWidget(
    AdminApp(
      gate: gate,
      store: ReportStore(
        firestore: server,
        pictureUrl: (path) async => 'https://example.test/$path',
      ),
      now: () => DateTime(2026, 11, 9, 20),
    ),
  );
  await tester.pumpAndSettle();
  return gate;
}

/// A store whose saves end when the test says so.
class _SlowStore extends ReportStore {
  new() : super(firestore: _Server(), pictureUrl: (path) async => path);

  final save = Completer<void>();

  @override
  Future<void> saveAnswer(Report report, String answer) => save.future;

  @override
  Future<void> markFixed(Report report, String version) => save.future;
}

Report _report({
  String status = 'read',
  String? answer,
  String? version,
  bool isPending = false,
}) => Report.fromStored('x', {
  'uid': 'u',
  'text': 'Text x',
  'pictures': <String>[],
  'app_version': '3.12.0',
  'platform': 'android',
  'page': '/home/calories',
  'language': 'de',
  'created_at': Timestamp.fromDate(DateTime(2026, 11, 3)),
  'status': status,
  'answer': answer,
  'fixed_version': version,
}, isPending: isPending);

Future<void> _pumpReply(
  WidgetTester tester,
  ReportStore store,
  Report report,
) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: ReportReply(report: report, store: store),
      ),
    ),
  ),
);

Finder _row(String id) => find.byKey(Key('report_$id'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<Map<String, dynamic>> _stored(_Server server, String id) async =>
    (await server.doc('feedback/$id').get()).data()!;

bool _isOn(WidgetTester tester, String key) =>
    tester.widget<ButtonStyleButton>(find.byKey(Key(key))).enabled;

void main() {
  late _Server server;

  setUp(() async {
    server = _Server();
    await _seed(server, 'a', day: 3);
    await _seed(server, 'b', day: 9, status: 'read', pictures: ['p1', 'p2']);
    await _seed(server, 'c', day: 5, status: 'fixed', fixedVersion: '3.11');
  });

  testWidgets('W1: signed out shows only the sign-in', (tester) async {
    final gate = await _pump(tester, server, access: Access.signedOut);
    expect(find.text('Mit Google anmelden'), findsOneWidget);
    expect(find.textContaining('Text '), findsNothing);
    await _tap(tester, find.byKey(const Key('change_account')));
    expect(gate.signIns, 1);
  });

  testWidgets('W1: without the claim it says "Kein Zugang"', (tester) async {
    await _pump(tester, server, access: Access.denied);
    expect(find.text('Kein Zugang'), findsOneWidget);
    expect(find.textContaining('Text '), findsNothing);
  });

  testWidgets('W2: newest first, "Offen" at first, with the filters', (
    tester,
  ) async {
    await _pump(tester, server);
    expect(_row('c'), findsNothing);
    expect(
      tester.getTopLeft(_row('b')).dy,
      lessThan(tester.getTopLeft(_row('a')).dy),
    );
    expect(
      find.text('Gelesen · Heute, 18:42 · 2 Bilder · 3.12.0'),
      findsOneWidget,
    );

    expect(find.text('Neu · 3. Nov. 2026, 18:42 · 3.12.0'), findsOneWidget);

    await _tap(tester, find.byKey(const Key('filter_fixed')));
    expect(_row('c'), findsOneWidget);
    expect(_row('a'), findsNothing);

    await _tap(tester, find.byKey(const Key('filter_all')));
    for (final id in ['a', 'b', 'c']) {
      expect(_row(id), findsOneWidget);
    }
  });

  testWidgets('W3: an open Meldung shows everything that came along', (
    tester,
  ) async {
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    expect(find.widgetWithText(SelectableText, 'Text b'), findsOneWidget);
    for (final value in [
      'Heute, 18:42',
      '3.12.0 · Android',
      'Tagebuch',
      'Deutsch',
      'k3FqAbC9xT',
    ]) {
      expect(find.widgetWithText(SelectableText, value), findsOneWidget);
    }
    final pictures = tester.widgetList<Image>(find.byType(Image));
    expect(pictures.map((picture) => (picture.image as NetworkImage).url), [
      'https://example.test/feedback/k3FqAbC9xT/b/p1',
      'https://example.test/feedback/k3FqAbC9xT/b/p2',
    ]);
    await _tap(tester, find.byKey(const Key('picture_1')));
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('W4: opening marks only a new Meldung as read', (tester) async {
    await _pump(tester, server);
    await _tap(tester, find.byKey(const Key('filter_all')));
    for (final (id, after) in [('a', 'read'), ('b', 'read'), ('c', 'fixed')]) {
      await _tap(tester, _row(id));
      expect((await _stored(server, id))['status'], after, reason: id);
    }
  });

  testWidgets('W5: "Behoben" needs a version', (tester) async {
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    await _tap(tester, find.text('Behoben').last);
    expect(_isOn(tester, 'save_version'), isFalse);
    expect((await _stored(server, 'b'))['status'], 'read');

    await tester.enterText(find.byKey(const Key('version')), ' 3.12 ');
    await tester.pump();
    await _tap(tester, find.byKey(const Key('save_version')));
    final stored = await _stored(server, 'b');
    expect(stored['status'], 'fixed');
    expect(stored['fixed_version'], '3.12');
    expect(stored['news_at'], isNotNull);
  });

  testWidgets('W5: stores the answer, and keeps the text when it fails', (
    tester,
  ) async {
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    expect(_isOn(tester, 'save_answer'), isFalse, reason: 'nothing changed');
    await tester.enterText(find.byKey(const Key('answer')), 'Danke!');
    await tester.pump();

    server.fails = true;
    await _tap(tester, find.byKey(const Key('save_answer')));
    expect(find.byKey(const Key('save_error')), findsOneWidget);
    expect(find.text('Danke!'), findsOneWidget);

    server.fails = false;
    await _tap(tester, find.byKey(const Key('save_answer')));
    expect(find.byKey(const Key('save_error')), findsNothing);
    final stored = await _stored(server, 'b');
    expect(stored['answer'], 'Danke!');
    expect(stored['news_at'], isNotNull);
    expect(stored['status'], 'read');
  });

  testWidgets('W5: "Gelesen" takes the version back, a failure does not', (
    tester,
  ) async {
    await server.doc('feedback/c').update({'news_at': Timestamp.now()});
    await _pump(tester, server);
    await _tap(tester, find.byKey(const Key('filter_all')));
    await _tap(tester, _row('c'));
    bool isFixed() => tester
        .widget<SegmentedButton<bool>>(find.byKey(const Key('state')))
        .selected
        .single;

    server.fails = true;
    await _tap(tester, find.text('Gelesen').last);
    expect(find.byKey(const Key('save_error')), findsOneWidget);
    expect(isFixed(), isTrue);

    server.fails = false;
    await _tap(tester, find.text('Gelesen').last);
    expect(isFixed(), isFalse);
    final stored = await _stored(server, 'c');
    expect(stored['status'], 'read');
    expect(stored.containsKey('fixed_version'), isFalse);
    expect(stored.containsKey('news_at'), isFalse);
  });

  testWidgets('W5: a failed "Behoben" keeps the version', (tester) async {
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    await _tap(tester, find.text('Behoben').last);
    await tester.enterText(find.byKey(const Key('version')), '3.12');
    await tester.pump();
    server.fails = true;
    await _tap(tester, find.byKey(const Key('save_version')));
    expect(find.byKey(const Key('save_error')), findsOneWidget);
    expect(find.text('3.12'), findsOneWidget);
    server.fails = false;
    expect((await _stored(server, 'b'))['status'], 'read');
  });

  testWidgets('W5: an empty answer takes the answer back without news', (
    tester,
  ) async {
    await server.doc('feedback/b').update({
      'answer': 'Alt',
      'news_at': Timestamp.now(),
    });
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    await tester.enterText(find.byKey(const Key('answer')), ' ');
    await tester.pump();
    await _tap(tester, find.byKey(const Key('save_answer')));
    final stored = await _stored(server, 'b');
    expect(stored.containsKey('answer'), isFalse);
    expect(stored.containsKey('news_at'), isFalse);
  });

  testWidgets('W5: without a connection it says that the change waits', (
    tester,
  ) async {
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    await tester.enterText(find.byKey(const Key('answer')), 'Danke!');
    await tester.pump();
    server.hangs = true;
    await _tap(tester, find.byKey(const Key('save_answer')));
    await tester.pump(const Duration(seconds: 16));
    expect(find.textContaining('Noch keine Verbindung'), findsOneWidget);
    expect(find.text('Danke!'), findsOneWidget);
  });

  testWidgets('W5: a typed answer survives scrolling and a wider window', (
    tester,
  ) async {
    await _pump(tester, server, size: const Size(390, 800));
    await _tap(tester, _row('b'));
    final answer = find.byKey(const Key('answer'));
    await tester.ensureVisible(answer);
    await tester.enterText(answer, 'Entwurf');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 3000),
    );
    await tester.pumpAndSettle();
    expect(find.text('Entwurf'), findsOneWidget);

    tester.view.physicalSize = const Size(1400, 900);
    await tester.pumpAndSettle();
    expect(_row('a'), findsOneWidget);
    expect(find.text('Entwurf'), findsOneWidget);
  });

  testWidgets('W5: a refused save keeps the answer and the version', (
    tester,
  ) async {
    // The browser shows our change at once and takes it back when the server
    // refuses it.
    for (final (key, button, text, pending) in [
      (
        'answer',
        'save_answer',
        'Danke!',
        _report(answer: 'Danke!', isPending: true),
      ),
      (
        'version',
        'save_version',
        '3.12',
        _report(status: 'fixed', version: '3.12', isPending: true),
      ),
    ]) {
      final store = _SlowStore();
      await tester.pumpWidget(const SizedBox());
      await _pumpReply(tester, store, _report());
      if (key == 'version') await _tap(tester, find.text('Behoben'));
      await tester.enterText(find.byKey(Key(key)), text);
      await tester.pump();
      await _tap(tester, find.byKey(Key(button)));
      await _pumpReply(tester, store, pending);
      await _pumpReply(tester, store, _report());
      store.save.completeError(StateError('refused'));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget, reason: key);
      expect(find.byKey(const Key('save_error')), findsOneWidget);
      expect(_isOn(tester, button), isTrue, reason: key);
    }
  });

  testWidgets('W5: a late "read" leaves a chosen "Behoben" alone', (
    tester,
  ) async {
    final store = _SlowStore();
    await _pumpReply(tester, store, _report(status: 'new'));
    await _tap(tester, find.text('Behoben'));
    await tester.enterText(find.byKey(const Key('version')), '3.12');
    await _pumpReply(tester, store, _report());
    await tester.pumpAndSettle();
    expect(find.text('3.12'), findsOneWidget);
    expect(_isOn(tester, 'save_version'), isTrue);

    // A fix from another tab, and its end, do show up.
    await _pumpReply(tester, store, _report(status: 'fixed', version: '3.12'));
    await _pumpReply(tester, store, _report());
    expect(find.byKey(const Key('version')), findsNothing);
  });

  testWidgets('W5: says when an answer or a version is too long', (
    tester,
  ) async {
    await _pumpReply(tester, _SlowStore(), _report());
    // One family for the eye, eight for String.length.
    await tester.enterText(
      find.byKey(const Key('answer')),
      '${'a' * 1999}\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}',
    );
    await tester.pump();
    expect(find.textContaining('Zu lang: 2007 von'), findsOneWidget);
    expect(_isOn(tester, 'save_answer'), isFalse);
    await tester.enterText(find.byKey(const Key('answer')), 'a' * 2000);
    await tester.pump();
    expect(_isOn(tester, 'save_answer'), isTrue);

    await _tap(tester, find.text('Behoben'));
    await tester.enterText(find.byKey(const Key('version')), '3' * 33);
    await tester.pump();
    expect(_isOn(tester, 'save_version'), isFalse);
  });

  testWidgets('W4: a fix from elsewhere wins over a late "read"', (
    tester,
  ) async {
    final store = ReportStore(firestore: server, pictureUrl: (p) async => p);
    await store.markRead(
      Report.fromStored('c', {...await _stored(server, 'c'), 'status': 'new'}),
    );
    expect((await _stored(server, 'c'))['status'], 'fixed');
  });

  testWidgets('W5: a change from another tab never replaces a draft', (
    tester,
  ) async {
    await _pump(tester, server);
    await _tap(tester, _row('b'));
    await server.doc('feedback/b').update({'answer': 'Aus Tab 2'});
    await tester.pumpAndSettle();
    expect(find.text('Aus Tab 2'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('answer')), 'Entwurf');
    await server.doc('feedback/b').update({'answer': 'Noch neuer'});
    await tester.pumpAndSettle();
    expect(find.text('Entwurf'), findsOneWidget);
  });

  testWidgets('W6: on a narrow window the Meldung follows the list', (
    tester,
  ) async {
    await _pump(tester, server, size: const Size(390, 800));
    await _tap(tester, _row('b'));
    expect(_row('a'), findsNothing);
    await _tap(tester, find.byType(BackButton));
    expect(_row('a'), findsOneWidget);
  });
}
