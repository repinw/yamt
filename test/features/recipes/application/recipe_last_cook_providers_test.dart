import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../last_cook/last_cook_harness.dart';

/// Counts how often the household's last cookings are listened to.
class _CountingRepository extends RecipeLastCookRepository {
  new({required super.scope}) : super();

  int watches = 0;

  @override
  Stream<List<RecipeLastCook>> watchAll() {
    watches++;
    return super.watchAll();
  }
}

ProviderContainer _container(HouseholdDataScope? scope, {Object? repository}) {
  final container = ProviderContainer(
    overrides: [
      householdDataScopeProvider.overrideWithValue(scope),
      if (repository case final RecipeLastCookRepository repository)
        recipeLastCookRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

HouseholdDataScope _scope(LastCookHarness h) =>
    (householdId: 'h1', firestore: h.firestore, cipher: h.cipher);

void main() {
  test(
    'the three providers share one listener and update after a write',
    () async {
      final h = await LastCookHarness.open();
      final repository = _CountingRepository(scope: _scope(h));
      final container = _container(_scope(h), repository: repository)
        ..listen(
          newestRecipeLastCooksProvider,
          (_, _) {},
          fireImmediately: true,
        )
        ..listen(
          recipeLastCookProvider('linsen', null),
          (_, _) {},
          fireImmediately: true,
        )
        ..listen(recipeLastCooksProvider, (_, _) {}, fireImmediately: true);
      expect(await container.read(recipeLastCooksProvider.future), isEmpty);
      expect(
        await container.read(newestRecipeLastCooksProvider.future),
        isEmpty,
      );
      expect(
        await container.read(recipeLastCookProvider('linsen', null).future),
        isNull,
      );

      await h.save(
        h.model('linsen', cookedAt: DateTime.utc(2026, 12, 20), kcal: 466),
      );
      await h.settle();

      final all = await container.read(recipeLastCooksProvider.future);
      expect(all.map((last) => last.recipeId), ['linsen']);
      expect(
        (await container.read(newestRecipeLastCooksProvider.future)).keys,
        ['linsen'],
      );
      final last = await container.read(
        recipeLastCookProvider('linsen', null).future,
      );
      expect(perPortion(last!)['kcal'], 466);
      expect(
        await container.read(recipeLastCookProvider('linsen', 'scharf').future),
        isNull,
        reason: 'another version was never cooked',
      );
      expect(repository.watches, 1, reason: 'one listener for all three');
    },
  );

  test(
    'a watch that the rules deny gives an empty list and no error',
    () async {
      final container = _container((
        householdId: 'h1',
        firestore: _DeniedFirestore(),
        cipher: PayloadCipher(await PayloadCipher.newDataKey()),
      ));
      final states = <AsyncValue<List<RecipeLastCook>>>[];
      container.listen(
        recipeLastCooksProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      expect(await container.read(recipeLastCooksProvider.future), isEmpty);
      expect(
        await container.read(newestRecipeLastCooksProvider.future),
        isEmpty,
      );
      expect(
        await container.read(recipeLastCookProvider('linsen', null).future),
        isNull,
      );
      expect(states.where((state) => state.hasError), isEmpty);
    },
  );
}

/// Denies every read, like the rules before their deploy.
class _DeniedFirestore extends Fake implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _DeniedCollection();
}

// ignore: subtype_of_sealed_class, a fake that only fails the read.
class _DeniedCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _DeniedDocument();

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => Stream.error(
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
  );
}

// ignore: subtype_of_sealed_class, a fake that only fails the read.
class _DeniedDocument extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _DeniedCollection();
}
