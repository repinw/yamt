// F14, P37: a Fassung kept from a cooking gets that cooking's record as its
// own, but only while that cooking is still the last of its Fassung.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

import '../../cookbook_new/acceptance/f_last_time_harness.dart';
import '../../cookbook_new/acceptance/recipe_page_harness.dart';

void main() {
  late RecipeLastCookRepository repository;
  late RecipeLastCookService service;

  setUp(() async {
    final store = await VersionStore.open();
    repository = RecipeLastCookRepository(scope: store.scope);
    service = RecipeLastCookService(
      repository: repository,
      clock: () => DateTime.utc(2026, 12, 23, 12),
    );
  });

  Future<void> keep(String cookingId) => service.keepAs(
    recipeId: recipeId,
    cookedVersionId: null,
    cookingId: cookingId,
    versionId: 'v-kept',
  );

  test(
    'F14: the kept Fassung has the same cooking, time, and values',
    () async {
      await repository.save(lastCook());

      await keep('cook-1');

      final ofKept = await repository.own(
        recipeId: recipeId,
        versionId: 'v-kept',
      );
      final cooked = await repository.own(recipeId: recipeId);
      expect(ofKept, isNotNull);
      expect(ofKept!.cookingId, 'cook-1');
      expect(ofKept.cookedAt, lastDay);
      expect(ofKept.total.kcal, cooked!.total.kcal);
      expect(ofKept.perPortion.kcal, 560);
      expect(cooked.versionId, isNull, reason: 'the Original keeps its record');
    },
  );

  test(
    'P37: the record is of another cooking by now: nothing is written',
    () async {
      await repository.save(lastCook(id: 'cook-2'));

      await keep('cook-1');

      expect(
        await repository.own(recipeId: recipeId, versionId: 'v-kept'),
        isNull,
      );
      expect((await repository.own(recipeId: recipeId))!.cookingId, 'cook-2');
    },
  );

  test(
    'P37: the cooked Fassung has no record at all: nothing is written',
    () async {
      await keep('cook-1');

      expect(await repository.watchAll().first, isEmpty);
    },
  );
}
