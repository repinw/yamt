import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_image_generator.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_repository.dart';
import 'package:yamt/features/cookbook_new/application/recipe_ai_picture_service.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_ai_picture_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';

import '../../../helpers/fake_ai_chef.dart' show fakePictureBytes;
import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';

const _cover = 'households/h1/recipes/r1/images/cover.jpg';
const _coverUrl = 'https://example.test/$_cover';

/// A database that runs one transaction after the other, as the server does,
/// and fails the transactions with the numbers in [failing] (1 is the first).
class _ServerFirestore extends FakeFirebaseFirestore {
  final failing = <int>{};
  int transactions = 0;
  Future<void> _last = Future.value();

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) {
    final number = ++transactions;
    final turn = _last.then((_) {
      if (failing.contains(number)) {
        throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      }
      return super.runTransaction(
        transactionHandler,
        timeout: timeout,
        maxAttempts: maxAttempts,
      );
    });
    _last = turn.then((_) {}, onError: (Object _) {});
    return turn;
  }
}

PreparedMeal _recipe({
  String id = 'r1',
  String name = 'Omas Linsensuppe',
  List<String> lines = const ['200 g Linsen', '1 Zwiebel'],
  List<String> steps = const ['Linsen kochen'],
  String? imageUrl,
  String? imageAssetId,
}) => preparedMealTestData(id: id, name: name, imageAssetId: imageAssetId)
    .copyWith(
      recipeIngredients: lines,
      recipeInstructions: steps,
      imageUrl: imageUrl,
    );

/// One phone: the service over the shared [firestore], [storage] and
/// [templates], with its own AI that counts and keeps what it was asked.
class _Phone {
  new({
    required this.firestore,
    required this.storage,
    required this.templates,
    required this.cipher,
    DateTime Function()? clock,
    this.aiFails = false,
    this.aiHold,
  }) {
    final scope = (householdId: 'h1', firestore: firestore, cipher: cipher);
    ledger = RecipeAiPictureRepository(scope: scope);
    service = RecipeAiPictureService(
      templates: templates,
      ledger: ledger,
      covers: FirebaseAiChefRepository(storage: storage, householdId: 'h1'),
      images: AiChefImageGenerator(
        imageBytesClient: (prompt) async {
          prompts.add(prompt);
          await aiHold;
          if (aiFails) throw Exception('no picture');
          return Uint8List.fromList(fakePictureBytes);
        },
      ),
      pictures: RecipePictureService(
        templates: templates,
        lastCooks: RecipeLastCookRepository(scope: scope),
        meals: FakePreparedMealRepository(),
        photos: const RecipePhotoRepository(storage: null, householdId: null),
      ),
      clock: clock ?? () => _start,
    );
  }

  final _ServerFirestore firestore;
  final FakeFirebaseStorage storage;
  final FakePreparedMealTemplateRepository templates;
  final PayloadCipher cipher;
  final bool aiFails;
  final Future<void>? aiHold;
  final prompts = <String>[];
  late final RecipeAiPictureRepository ledger;
  late final RecipeAiPictureService service;
}

final _start = DateTime.utc(2026, 12, 20, 12);

void main() {
  late PayloadCipher cipher;
  late _ServerFirestore firestore;
  late FakeFirebaseStorage storage;
  late FakePreparedMealTemplateRepository templates;

  setUp(() async {
    cipher = PayloadCipher(await PayloadCipher.newDataKey());
    firestore = _ServerFirestore();
    storage = FakeFirebaseStorage();
    templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
  });

  _Phone phone({
    DateTime Function()? clock,
    bool aiFails = false,
    Future<void>? aiHold,
  }) => _Phone(
    firestore: firestore,
    storage: storage,
    templates: templates,
    cipher: cipher,
    clock: clock,
    aiFails: aiFails,
    aiHold: aiHold,
  );

  CollectionReference<Map<String, dynamic>> collection() => firestore
      .collection('households')
      .doc('h1')
      .collection('recipe_ai_pictures');

  test(
    'a recipe without a picture is paid for once and gets its cover',
    () async {
      final p = phone();

      final result = await p.service.run('r1');

      expect(result, RecipeAiPictureResult.made);
      expect(p.prompts, hasLength(1));
      expect(storage.uploads, [_cover]);
      expect(templates.templates.single.imageUrl, _coverUrl);
      final stored = await p.ledger.load('r1');
      expect(stored?.tries, 1);
      expect(stored?.url, _coverUrl);
    },
  );

  test('the request holds the lines and steps and not the name', () async {
    final p = phone();

    await p.service.run('r1');

    final prompt = p.prompts.single;
    expect(prompt, contains('200 g Linsen'));
    expect(prompt, contains('1 Zwiebel'));
    expect(prompt, contains('Linsen kochen'));
    expect(prompt, isNot(contains('Oma')));
  });

  test('a second look at the same recipe pays nothing', () async {
    final p = phone();
    await p.service.run('r1');
    // The picture is gone from the recipe again (an older app saved it).
    templates.templates = [_recipe()];

    final again = await p.service.run('r1');

    expect(again, RecipeAiPictureResult.done);
    expect(p.prompts, hasLength(1), reason: 'the AI is asked once');
    expect(templates.templates.single.imageUrl, _coverUrl);
  });

  test('two phones at once pay once', () async {
    final hold = Future<void>.delayed(const Duration(milliseconds: 20));
    final first = phone(aiHold: hold);
    final second = phone(aiHold: hold);

    final results = await Future.wait([
      first.service.run('r1'),
      second.service.run('r1'),
    ]);

    expect(first.prompts.length + second.prompts.length, 1);
    expect(results, contains(RecipeAiPictureResult.made));
    expect(templates.templates.single.imageUrl, _coverUrl);
  });

  test('a recipe with a picture is not paid for and not claimed', () async {
    templates.templates = [_recipe(imageUrl: 'https://example.test/own.jpg')];
    final p = phone();

    final result = await p.service.run('r1');

    expect(result, RecipeAiPictureResult.done);
    expect(p.prompts, isEmpty);
    expect(await p.ledger.load('r1'), isNull);
  });

  test('a recipe with a local photo is not paid for', () async {
    templates.templates = [_recipe(imageAssetId: 'photo-1')];
    final p = phone();

    expect(await p.service.run('r1'), RecipeAiPictureResult.done);
    expect(p.prompts, isEmpty);
  });

  test('a recipe that the server does not have yet is not paid for', () async {
    templates.templates = const [];
    final p = phone();

    final result = await p.service.run('r1');

    expect(result, RecipeAiPictureResult.notThereYet);
    expect(p.prompts, isEmpty);
    expect(await p.ledger.load('r1'), isNull);
  });

  test('an unreadable ledger document pays nothing and stays', () async {
    final foreign = SealedCollection(
      collection(),
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
    await collection()
        .doc('r1')
        .set(
          await foreign.seal(
            'r1',
            RecipeAiPicture(tries: 3, startedAt: _start).toJson(),
          ),
        );
    final p = phone();

    final result = await p.service.run('r1');

    expect(result, RecipeAiPictureResult.done);
    expect(p.prompts, isEmpty);
    expect((await collection().doc('r1').get()).exists, isTrue);
    expect(templates.templates.single.imageUrl, isNull);
  });

  test('paid, but the write of the ledger failed: the next look finds the '
      'cover and pays nothing', () async {
    final p = phone();
    // 1 is the claim, 2 the write of the address, 3 the read of the recipe.
    firestore.failing.add(2);
    await expectLater(p.service.run('r1'), throwsA(anything));
    expect(p.prompts, hasLength(1));
    expect(storage.files, contains(_cover));
    expect(templates.templates.single.imageUrl, isNull);

    final again = await p.service.run('r1');

    expect(again, RecipeAiPictureResult.done);
    expect(p.prompts, hasLength(1), reason: 'the cover file is found');
    expect(templates.templates.single.imageUrl, _coverUrl);
  });

  test('a claim that fails offline costs no try and no money', () async {
    final p = phone();
    firestore.failing.add(1);

    await expectLater(p.service.run('r1'), throwsA(anything));

    expect(p.prompts, isEmpty);
    expect(await p.ledger.load('r1'), isNull);
  });

  test('a failed picture counts a try and is not asked again the same day, '
      'also not by a phone that starts anew', () async {
    final failing = phone(aiFails: true);

    expect(await failing.service.run('r1'), RecipeAiPictureResult.failed);
    expect(failing.prompts, hasLength(1));
    expect((await failing.ledger.load('r1'))?.tries, 1);

    final restarted = phone();
    expect(await restarted.service.run('r1'), RecipeAiPictureResult.done);
    expect(restarted.prompts, isEmpty, reason: 'one try a day');
  });

  test('three failed tries on three days are the end', () async {
    var now = _start;
    for (var day = 0; day < 3; day++) {
      final p = phone(aiFails: true, clock: () => now);
      expect(await p.service.run('r1'), RecipeAiPictureResult.failed);
      now = now.add(const Duration(days: 1));
    }

    final fourth = phone(clock: () => now);
    expect(await fourth.service.run('r1'), RecipeAiPictureResult.done);
    expect(fourth.prompts, isEmpty);
    expect((await fourth.ledger.load('r1'))?.tries, 3);
  });

  test('a Rezeptidee that was saved with its try started is not paid for '
      'again by the runner', () async {
    final p = phone();
    await p.ledger.startSaved('r1', _start);

    final result = await p.service.run('r1');

    expect(result, RecipeAiPictureResult.done);
    expect(p.prompts, isEmpty);
  });

  test('deleted and brought back with Rückgängig: the picture is not paid '
      'for again', () async {
    final p = phone();
    await p.service.run('r1');
    final removed = await p.ledger.load('r1');
    p.ledger.delete('r1');
    await pumpEventQueue();
    // The recipe comes back without its picture address.
    templates.templates = [_recipe()];
    await p.ledger.restore('r1', removed!);
    await pumpEventQueue();

    final result = await p.service.run('r1');

    expect(result, RecipeAiPictureResult.done);
    expect(p.prompts, hasLength(1));
    expect(templates.templates.single.imageUrl, _coverUrl);
  });

  test(
    'an own photo that came during the generation is not replaced',
    () async {
      final hold = Future<void>.delayed(const Duration(milliseconds: 20));
      final p = phone(aiHold: hold);
      final running = p.service.run('r1');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      templates.templates = [_recipe(imageUrl: 'https://example.test/own.jpg')];

      await running;

      expect(
        templates.templates.single.imageUrl,
        'https://example.test/own.jpg',
      );
    },
  );

  test('while signed out no paid call follows', () async {
    final prompts = <String>[];
    final scope = (householdId: 'h1', firestore: firestore, cipher: cipher);
    final service = RecipeAiPictureService(
      templates: templates,
      ledger: RecipeAiPictureRepository(scope: null),
      covers: FirebaseAiChefRepository(storage: storage, householdId: 'h1'),
      images: AiChefImageGenerator(
        imageBytesClient: (prompt) async {
          prompts.add(prompt);
          return Uint8List.fromList(fakePictureBytes);
        },
      ),
      pictures: RecipePictureService(
        templates: templates,
        lastCooks: RecipeLastCookRepository(scope: scope),
        meals: FakePreparedMealRepository(),
        photos: const RecipePhotoRepository(storage: null, householdId: null),
      ),
      clock: () => _start,
    );

    try {
      await service.run('r1');
    } on Object {
      // Whether it returns or throws is not the point; paying is.
    }

    expect(prompts, isEmpty, reason: 'nothing is paid for while signed out');
    expect(storage.uploads, isEmpty);
    expect(templates.templates.single.imageUrl, isNull);
  });
}
