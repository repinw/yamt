import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/recipes/data/recipe_ai_picture_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';

/// A database that runs one transaction after the other, as the server does
/// for two phones that claim at once (the fake does not detect a conflict),
/// and whose transactions fail while [offline], as Wi-Fi without internet:
/// the server decides a claim, so none is queued.
class _ServerFirestore extends FakeFirebaseFirestore {
  bool offline = false;

  Future<void> _last = Future.value();

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) {
    if (offline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    final turn = _last.then(
      (_) => super.runTransaction(
        transactionHandler,
        timeout: timeout,
        maxAttempts: maxAttempts,
      ),
    );
    _last = turn.then((_) {}, onError: (Object _) {});
    return turn;
  }
}

void main() {
  final start = DateTime.utc(2026, 12, 20, 12);
  late PayloadCipher cipher;
  late _ServerFirestore firestore;
  late RecipeAiPictureRepository repository;

  setUp(() async {
    cipher = PayloadCipher(await PayloadCipher.newDataKey());
    firestore = _ServerFirestore();
    repository = RecipeAiPictureRepository(
      scope: (householdId: 'h1', firestore: firestore, cipher: cipher),
    );
  });

  CollectionReference<Map<String, dynamic>> collection() => firestore
      .collection('households')
      .doc('h1')
      .collection('recipe_ai_pictures');

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue();
    }
  }

  Future<bool> exists(String id) async =>
      (await collection().doc(id).get()).exists;

  test('a first claim is Claimed and counts one try', () async {
    final claim = await repository.claim('r1', start);

    expect(claim, isA<RecipeAiPictureClaimed>());
    final stored = await repository.load('r1');
    expect(stored?.tries, 1);
    expect(stored?.startedAt.toUtc(), start);
  });

  test('two claims at once give one Claimed', () async {
    final claims = await Future.wait([
      repository.claim('r1', start),
      repository.claim('r1', start),
    ]);

    expect(claims.whereType<RecipeAiPictureClaimed>(), hasLength(1));
    expect(claims.whereType<RecipeAiPictureRefused>(), hasLength(1));
  });

  test('a claim on a later day counts the next try', () async {
    await repository.claim('r1', start);

    final claim = await repository.claim(
      'r1',
      start.add(const Duration(days: 1, hours: 1)),
    );

    expect(claim, isA<RecipeAiPictureClaimed>());
    expect((await repository.load('r1'))?.tries, 2);
  });

  test('a recipe with a picture answers Made with its url', () async {
    await repository.claim('r1', start);
    await repository.saveUrl('r1', 'https://example.test/r1.jpg');

    final claim = await repository.claim(
      'r1',
      start.add(const Duration(days: 5)),
    );

    expect(claim, isA<RecipeAiPictureMade>());
    expect((claim as RecipeAiPictureMade).url, 'https://example.test/r1.jpg');
  });

  test(
    'a document that cannot be read is Refused and load throws, it stays',
    () async {
      final other = PayloadCipher(await PayloadCipher.newDataKey());
      final foreign = SealedCollection(collection(), cipher: other);
      await collection()
          .doc('r1')
          .set(
            await foreign.seal(
              'r1',
              RecipeAiPicture(tries: 1, startedAt: start).toJson(),
            ),
          );

      final claim = await repository.claim('r1', start);

      expect(claim, isA<RecipeAiPictureRefused>());
      await expectLater(repository.load('r1'), throwsA(anything));
      await settle();
      expect(await exists('r1'), isTrue, reason: 'the tries are not forgotten');
    },
  );

  test('saveUrl never revives a deleted document', () async {
    await repository.claim('r1', start);
    repository.delete('r1');
    await settle();

    await repository.saveUrl('r1', 'https://example.test/r1.jpg');

    expect(await exists('r1'), isFalse);
  });

  test('saveUrl keeps the tries and the start of the claim', () async {
    await repository.claim('r1', start);

    await repository.saveUrl('r1', 'https://example.test/r1.jpg');

    final stored = await repository.load('r1');
    expect(stored?.url, 'https://example.test/r1.jpg');
    expect(stored?.tries, 1);
    expect(stored?.startedAt.toUtc(), start);
  });

  test('a claim offline fails and counts nothing', () async {
    firestore.offline = true;

    await expectLater(repository.claim('r1', start), throwsA(anything));

    firestore.offline = false;
    await settle();
    expect(await exists('r1'), isFalse);
    expect(
      await repository.claim('r1', start),
      isA<RecipeAiPictureClaimed>(),
      reason: 'no try was used up by the failed one',
    );
  });

  test(
    'delete removes the document; restore brings it back as it was',
    () async {
      await repository.claim('r1', start);
      await repository.saveUrl('r1', 'https://example.test/r1.jpg');

      final removed = await repository.load('r1');
      repository.delete('r1');
      await settle();

      expect(removed?.url, 'https://example.test/r1.jpg');
      expect(await exists('r1'), isFalse);

      await repository.restore('r1', removed!);
      await settle();

      expect(await exists('r1'), isTrue);
      final again = await repository.load('r1');
      expect(again?.tries, removed.tries);
      expect(again?.startedAt.toUtc(), removed.startedAt.toUtc());
      expect(again?.url, removed.url);
    },
  );

  test('load without a document returns null', () async {
    expect(await repository.load('r1'), isNull);
  });

  test('startSaved counts the try of a new recipe', () async {
    await repository.startSaved('r1', start);
    await settle();

    final stored = await repository.load('r1');
    expect(stored?.tries, 1);
    expect(stored?.startedAt.toUtc(), start);
    expect(stored?.url, isNull);
  });

  test('a signed-out repository throws', () async {
    final signedOut = RecipeAiPictureRepository(scope: null);

    await expectLater(signedOut.claim('r1', start), throwsStateError);
  });

  test('load while signed out returns null: no document is known', () async {
    final signedOut = RecipeAiPictureRepository(scope: null);

    expect(await signedOut.load('r1'), isNull);
  });

  test('the document is sealed, not readable in plain', () async {
    await repository.claim('r1', start);

    final raw = (await collection().doc('r1').get()).data()!;

    expect(raw.containsKey('tries'), isFalse);
  });
}
