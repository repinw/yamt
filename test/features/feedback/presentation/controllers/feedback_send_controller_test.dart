import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:yamt/features/feedback/data/feedback_repository.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_send_controller.dart';

import '../../../../helpers/failing_firestore.dart';
import '../../../../helpers/fake_firebase_storage.dart';

const FeedbackContext _context = (
  appVersion: '3.12.0',
  platform: 'android',
  page: '/home/inventory',
  language: 'de',
);

void main() {
  test('goes from loading to an error and, on a retry, to data', () async {
    final firestore = FailingFirestore();
    final container = ProviderContainer(
      overrides: [
        feedbackRepositoryProvider.overrideWithValue(
          FeedbackRepository(
            firestore: firestore,
            storage: FakeFirebaseStorage(),
            uid: 'ada',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final states = <AsyncValue<void>>[];
    container.listen(
      feedbackSendControllerProvider,
      (_, next) => states.add(next),
    );
    final controller = container.read(feedbackSendControllerProvider.notifier);
    Future<bool> send() =>
        controller.send(text: 'x', pictures: const [], context: _context);

    firestore.failure = unavailable();
    expect(await send(), isFalse);
    firestore.failure = null;
    final retry = send();
    expect(await send(), isFalse, reason: 'one is running');
    expect(await retry, isTrue);

    expect(states, [
      isA<AsyncLoading<void>>(),
      isA<AsyncError<void>>(),
      isA<AsyncLoading<void>>(),
      isA<AsyncData<void>>(),
    ]);
  });

  group('K16: a try arrived, but nobody could tell', () {
    late FailingFirestore firestore;
    late FakeFirebaseStorage storage;
    late FeedbackSendController controller;
    final open = img.encodePng(img.Image(width: 30, height: 40));
    final blackedOut = img.encodePng(img.Image(width: 10, height: 10));

    Future<bool> send(String text, Uint8List picture) =>
        controller.send(text: text, pictures: [picture], context: _context);

    Future<Map<String, int>> stored() async => {
      for (final doc in (await firestore.collection('feedback').get()).docs)
        doc.data()['text'] as String: (doc.data()['pictures'] as List).length,
    };

    setUp(() {
      firestore = FailingFirestore();
      storage = FakeFirebaseStorage();
      final container = ProviderContainer(
        overrides: [
          feedbackRepositoryProvider.overrideWithValue(
            FeedbackRepository(
              firestore: firestore,
              storage: storage,
              uid: 'ada',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(feedbackSendControllerProvider, (_, _) {});
      controller = container.read(feedbackSendControllerProvider.notifier);
    });

    /// The server gets it, but neither the answer nor a question gets through.
    Future<void> sendUnnoticed(String text, Uint8List picture) async {
      firestore.afterCommit = () {
        firestore.failure = unavailable();
        throw unavailable();
      };
      expect(await send(text, picture), isFalse);
      firestore.failure = null;
    }

    test('a changed second try that arrived goes only once', () async {
      firestore.failure = unavailable();
      expect(await send('alt', open), isFalse);
      firestore.failure = null;
      await sendUnnoticed('neu', blackedOut);

      expect(await send('neu', blackedOut), isTrue);
      expect((await firestore.collection('feedback').get()).docs, hasLength(1));
      expect(await stored(), {'neu': 1});
      expect(storage.files, hasLength(1));
    });

    test('the same again stays one report', () async {
      await sendUnnoticed('alt', open);
      expect(await send('alt', open), isTrue);
      expect(await stored(), {'alt': 1});
      expect(storage.files, hasLength(1));
    });

    test('a new text and picture go as their own report', () async {
      await sendUnnoticed('alt', open);
      expect(await send('neu', blackedOut), isTrue);
      expect(await stored(), {'alt': 1, 'neu': 1});
      expect(storage.files, hasLength(2));
      final sizes = [
        for (final bytes in storage.contents.values)
          img.decodeJpg(bytes)!.width,
      ];
      expect(sizes, unorderedEquals([30, 10]));
    });

    test('changed and changed back stays one report', () async {
      await sendUnnoticed('alt', open);
      firestore.failure = unavailable();
      expect(await send('neu', blackedOut), isFalse);
      firestore.failure = null;
      expect(await send('alt', open), isTrue, reason: 'changed back');
      expect(await stored(), {'alt': 1});
      expect(storage.files, hasLength(1));
    });

    test('back to one that arrived, after its successor failed', () async {
      await sendUnnoticed('alt', open);
      // The server answers that it has "alt"; then the line breaks.
      firestore.afterCommit = () => storage.uploadError = StateError('gone');
      expect(await send('neu', blackedOut), isFalse);
      storage.uploadError = null;

      expect(await send('alt', open), isTrue);
      expect((await firestore.collection('feedback').get()).docs, hasLength(1));
      expect(storage.files, hasLength(1));
    });

    test('only a blacked out picture is a change too', () async {
      await sendUnnoticed('alt', open);
      expect(await send('alt', blackedOut), isTrue);
      expect((await firestore.collection('feedback').get()).docs, hasLength(2));
    });
  });
}
