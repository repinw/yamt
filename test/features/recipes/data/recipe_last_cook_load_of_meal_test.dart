// The last cooking of a meal is read from the server first, and from the cache
// only when that read fails. A cached record can be out of date: Ben's cache
// holds meal-1 of a recipe, Anna cooked it again, and the server now holds
// meal-2. "Anders teilen" on meal-1 must not change Anna's cooking.
//
// fake_cloud_firestore cannot tell a cache read from a server read, so the
// order shows in the number of reads: a cipher counts the documents that open.
// The server's answer is final, so a miss costs one read, not two.
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/failing_firestore.dart';

/// Opens like the household's cipher and counts the documents that open.
class _CountingCipher extends PayloadCipher {
  new(List<int> keyBytes) : super(SecretKeyData(keyBytes));

  /// How many documents opened.
  int opens = 0;

  @override
  Future<Map<String, dynamic>> decryptJson(
    String payload, {
    required String aad,
  }) async {
    opens++;
    return await super.decryptJson(payload, aad: aad);
  }
}

RecipeLastCook _last(String recipeId, String mealId, {String? versionId}) =>
    RecipeLastCook(
      recipeId: recipeId,
      versionId: versionId,
      cookedAt: DateTime.utc(2026, 12, 20),
      cookingId: 'cooking-$recipeId',
      runPortions: 4,
      meals: [RecipeLastCookMeal(mealId: mealId, portions: 4, inPieces: false)],
      total: const NutritionFacts(kcal: 700),
      lines: const [],
    );

class _Phone {
  new(this.firestore, this.cipher, this.writer, this.reader);

  static Future<_Phone> open() async {
    final key = await PayloadCipher.newDataKey();
    final firestore = FailingFirestore();
    final cipher = _CountingCipher(await key.extractBytes());
    RecipeLastCookRepository repository(PayloadCipher cipher) =>
        RecipeLastCookRepository(
          scope: (householdId: 'h1', firestore: firestore, cipher: cipher),
        );
    return _Phone(
      firestore,
      cipher,
      repository(PayloadCipher(key)),
      repository(cipher),
    );
  }

  final FailingFirestore firestore;
  final _CountingCipher cipher;

  /// Another phone of the household, with the same data.
  final RecipeLastCookRepository writer;

  /// This phone.
  final RecipeLastCookRepository reader;

  Future<void> land(RecipeLastCook last) async {
    await writer.save(last);
    await pumpEventQueue();
  }
}

void main() {
  test(
    'the server holds the record of another cooking of the recipe: the '
    'meal is not found, and the cache is not read after the answer',
    () async {
      final phone = await _Phone.open();
      // Ben's cache may hold meal-1; the server holds Anna's meal-2.
      await phone.land(_last('linsen', 'meal-2'));
      phone.cipher.opens = 0;

      final found = await phone.reader.loadOfMeal('meal-1');

      expect(found, isEmpty);
      expect(phone.cipher.opens, 1, reason: 'one read, the server answered');
    },
  );

  test('a record that only the server holds is found', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-linsen'));
    await phone.land(_last('koshari', 'meal-k'));

    final found = await phone.reader.loadOfMeal('meal-k');

    expect(found.single.recipeId, 'koshari');
  });

  test('offline, the server read fails: the cached match is found', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-1'));
    phone.firestore.failNext = unavailable();

    final found = await phone.reader.loadOfMeal('meal-1');

    expect(found.single.recipeId, 'linsen');
  });

  test('offline, the server read fails and the cache has no match: no throw, '
      'nothing found', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-linsen'));
    phone.firestore.failNext = unavailable();

    expect(await phone.reader.loadOfMeal('meal-k'), isEmpty);
  });

  test('a meal with two records, the cooking and its kept Fassung: both come '
      'back from the server', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-1'));
    await phone.land(_last('linsen', 'meal-1', versionId: 'v-kept'));
    await phone.land(_last('koshari', 'meal-k'));

    final found = await phone.reader.loadOfMeal('meal-1');

    expect(
      found.map((last) => last.versionId),
      unorderedEquals([null, 'v-kept']),
    );
    expect(found.every((last) => last.recipeId == 'linsen'), isTrue);
  });

  test('a meal with two records, the server read fails: both come back from '
      'the cache', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-1'));
    await phone.land(_last('linsen', 'meal-1', versionId: 'v-kept'));
    phone.firestore.failNext = unavailable();

    final found = await phone.reader.loadOfMeal('meal-1');

    expect(
      found.map((last) => last.versionId),
      unorderedEquals([null, 'v-kept']),
    );
  });
}
