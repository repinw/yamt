import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:yamt/features/feedback/data/feedback_repository.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';

import '../../../helpers/failing_firestore.dart';
import '../../../helpers/fake_firebase_storage.dart';

const FeedbackContext _context = (
  appVersion: '3.12.0+88',
  platform: 'android',
  page: '/home/recipe/:recipeId',
  language: 'de',
);

void main() {
  late FailingFirestore firestore;
  late FakeFirebaseStorage storage;
  late FeedbackRepository repository;
  final picture = img.encodePng(img.Image(width: 30, height: 40));

  FeedbackRepository repositoryOf(String? uid) =>
      FeedbackRepository(firestore: firestore, storage: storage, uid: uid);

  Future<StoredFeedback> send(
    String id, {
    List<Uint8List> pictures = const [],
  }) => repository.sendReport(
    id: id,
    text: ' Der Scanner geht nicht. ',
    pictures: {
      for (final picture in pictures) repository.newPictureName(): picture,
    },
    context: _context,
  );

  setUp(() {
    firestore = FailingFirestore();
    storage = FakeFirebaseStorage()..refuseOverwrites = true;
    repository = repositoryOf('ada');
  });

  test('K13: stores exactly the named fields', () async {
    await send('m1', pictures: [picture]);

    final data = (await firestore.doc('feedback/m1').get()).data()!;
    expect(data.keys, {
      'uid',
      'text',
      'pictures',
      'app_version',
      'platform',
      'page',
      'language',
      'created_at',
      'status',
    });
    expect(data['uid'], 'ada');
    expect(data['text'], 'Der Scanner geht nicht.');
    expect(data['status'], 'new');
    expect(data['page'], '/home/recipe/:recipeId');
    final name = (data['pictures'] as List).single as String;
    expect(storage.files, {'feedback/ada/m1/$name'});
    expect(name, matches(RegExp(r'^[A-Za-z0-9_-]{1,64}\.jpg$')));
    expect(storage.contentTypes['feedback/ada/m1/$name'], 'image/jpeg');
  });

  test('K12: a picture loses its metadata and stays under 2 MB', () async {
    final photo = img.Image(width: 2400, height: 3200)
      ..exif.gpsIfd.data[1] = img.IfdValueAscii('N')
      ..exif.imageIfd.make = 'Kamera'
      ..exif.imageIfd['DateTime'] = img.IfdValueAscii('2026:12:01 10:00:00');
    for (final pixel in photo) {
      // Noise, which a JPEG packs worst.
      pixel.setRgb(
        (pixel.x * 7919 + pixel.y * 104729) % 256,
        (pixel.x * 31 + pixel.y * 6151) % 256,
        (pixel.x * 389 + pixel.y * 97) % 256,
      );
    }
    await send('m1', pictures: [img.encodeJpg(photo)]);

    final sent = storage.contents.values.single;
    expect(sent.length, lessThan(2 * 1024 * 1024));
    expect(img.decodeJpg(sent)!.exif.isEmpty, isTrue);
    expect(String.fromCharCodes(sent), isNot(contains('Kamera')));
    expect(String.fromCharCodes(sent), isNot(contains('2026:12:01')));
  });

  test('K16: a failed upload leaves no report and no picture', () async {
    storage.uploadError = StateError('no network');
    await expectLater(send('m1', pictures: [picture]), throwsStateError);

    expect((await firestore.collection('feedback').get()).docs, isEmpty);
    expect(storage.files, isEmpty);
  });

  test('K16: a refused report takes its pictures away again', () async {
    firestore.failNext = permissionDenied();
    await expectLater(send('m1', pictures: [picture]), throwsException);

    expect((await firestore.collection('feedback').get()).docs, isEmpty);
    expect(storage.files, isEmpty);
  });

  test('K16: the second try sends one report with the new picture', () async {
    firestore.failure = unavailable();
    await expectLater(send('m1', pictures: [picture]), throwsException);
    // Nothing tells whether the server has the report, so the pictures stay.
    final leftover = storage.files.single;
    firestore.failure = null;

    await send(
      'm1',
      pictures: [img.encodePng(img.Image(width: 10, height: 10))],
    );

    final docs = (await firestore.collection('feedback').get()).docs;
    final name = (docs.single.data()['pictures'] as List).single as String;
    expect(storage.files, {'feedback/ada/m1/$name'});
    expect(storage.files, isNot(contains(leftover)));
  });

  test('K16: a report whose answer got lost counts as sent', () async {
    firestore.afterCommit = () => throw unavailable();

    final arrived = await send('m1', pictures: [picture]);

    final data = (await firestore.doc('feedback/m1').get()).data()!;
    final name = (data['pictures'] as List).single as String;
    expect(storage.files, {'feedback/ada/m1/$name'});
    expect(arrived.text, data['text']);
    expect(arrived.pictures, [name]);
  });

  test('K16: a try after one that got through keeps the first', () async {
    await send('m1', pictures: [picture]);
    final sent = {...storage.files};

    final arrived = await send('m1', pictures: [picture]);
    expect(sent, {'feedback/ada/m1/${arrived.pictures.single}'});

    expect((await firestore.collection('feedback').get()).docs, hasLength(1));
    expect(storage.files, sent);
  });

  test('K16: an upload that never ends fails after the time limit', () async {
    storage.uploadGates.add(Completer<void>().future);
    repository = FeedbackRepository(
      firestore: firestore,
      storage: storage,
      uid: 'ada',
      uploadTimeout: const Duration(milliseconds: 20),
    );

    await expectLater(
      send('m1', pictures: [picture]),
      throwsA(isA<TimeoutException>()),
    );
    expect((await firestore.collection('feedback').get()).docs, isEmpty);
  });

  test('K18: lists only the own reports, newest first', () async {
    Future<void> seed(String id, String uid, int day) =>
        firestore.doc('feedback/$id').set({
          'uid': uid,
          'text': id,
          'pictures': <String>[],
          'created_at': DateTime(2026, 12, day),
          'status': 'new',
        });
    await seed('old', 'ada', 1);
    await seed('new', 'ada', 5);
    await seed('foreign', 'bob', 7);

    final reports = await repository.watchReports().first;
    expect(reports.map((report) => report.id), ['new', 'old']);
    expect(reports.first.status, FeedbackStatus.sent);
  });

  test('signed out it lists nothing and sends nothing', () async {
    repository = repositoryOf(null);
    expect(await repository.watchReports().first, isEmpty);
    await expectLater(send('m1'), throwsStateError);
  });
}
