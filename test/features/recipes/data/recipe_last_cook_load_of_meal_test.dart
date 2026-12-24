// The last cooking of a meal is found also when this phone's cache does not
// hold it yet: "Anders teilen" on a second phone must change the portions of
// the record, not leave the old ones in it.
//
// fake_cloud_firestore has one store for the cache and the server, so the test
// lets the record reach the household while the cache read is opened: the
// first read sees what the cache holds, and only a later read sees the record.
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/failing_firestore.dart';

/// Opens like the household's cipher and tells what happens while documents
/// open, so a test can act between the cache read and a later read.
class _ObservingCipher extends PayloadCipher {
  new(List<int> keyBytes) : super(SecretKeyData(keyBytes));

  /// How many documents opened.
  int opens = 0;

  /// Runs once, when the first document has opened.
  Future<void> Function()? afterFirstOpen;

  @override
  Future<Map<String, dynamic>> decryptJson(
    String payload, {
    required String aad,
  }) async {
    final json = await super.decryptJson(payload, aad: aad);
    opens++;
    if (afterFirstOpen case final run?) {
      afterFirstOpen = null;
      await run();
    }
    return json;
  }
}

RecipeLastCook _last(String recipeId, String mealId) => RecipeLastCook(
  recipeId: recipeId,
  versionId: null,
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
    final cipher = _ObservingCipher(await key.extractBytes());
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
  final _ObservingCipher cipher;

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
  test('the cache holds other records but not the one of the meal: it asks '
      'the server and finds it', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-linsen'));
    phone.cipher.afterFirstOpen = () => phone.land(_last('koshari', 'meal-k'));

    final found = await phone.reader.loadOfMeal('meal-k');

    expect(found?.recipeId, 'koshari');
  });

  test('offline, the server read fails: no throw, the record is not found '
      'then', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-linsen'));
    phone.cipher.afterFirstOpen = () async =>
        phone.firestore.failure = unavailable();

    expect(await phone.reader.loadOfMeal('meal-k'), isNull);
  });

  test('a cached match is answered from the cache: the server is not asked '
      'again', () async {
    final phone = await _Phone.open();
    await phone.land(_last('linsen', 'meal-linsen'));
    phone.cipher.opens = 0;

    final found = await phone.reader.loadOfMeal('meal-linsen');

    expect(found?.recipeId, 'linsen');
    expect(phone.cipher.opens, 1, reason: 'one read, one document opened');
  });
}
