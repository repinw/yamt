import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/application/cook_run_start_service.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../application/cook_services_harness.dart';

/// The recipe "Linsensuppe" of the acceptance tests.
PreparedMeal linsensuppe({String id = 't1'}) =>
    preparedMealTestData(
      id: id,
      name: 'Linsensuppe',
      totalPortions: 4,
    ).copyWith(
      recipeIngredients: const ['200 g Linsen', 'Salz'],
      recipeInstructions: const ['Kochen'],
    );

/// The start service of a signed-in member.
CookRunStartService startService() {
  final container = ProviderContainer(
    overrides: [
      firebaseAuthProvider.overrideWithValue(
        FakeSignedInAuth(FakeSignedInUser('uid-1', displayName: 'Ada')),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 4, 12)),
    ],
  );
  addTearDown(container.dispose);
  return container.read(cookRunStartServiceProvider);
}

/// The raw stored document of the cooking [id] in the household of
/// [household]; `null` when none is stored. Holds the plaintext
/// `generation` next to the encrypted `payload`.
Future<Map<String, dynamic>?> rawRun(CookHarness household, String id) async =>
    (await household.firestore.doc('households/h1/cook_runs/$id').get()).data();

/// The plaintext generation of the stored cooking [id]; `null` when it has
/// none or is gone.
Future<Object?> storedGeneration(CookHarness household, String id) async =>
    (await rawRun(household, id))?['generation'];

/// Stores [run] as another device or an older app version left it: sealed as
/// the repository does, with the plaintext `generation` next to the
/// `payload` when [generation] is given.
Future<void> seedRun(
  CookHarness household,
  CookRun run, {
  String? generation,
}) async {
  final reference = household.firestore
      .collection('households')
      .doc('h1')
      .collection('cook_runs');
  final sealed = await SealedCollection(
    reference,
    cipher: household.cipher,
  ).seal(run.id, run.toJson());
  await reference.doc(run.id).set({...sealed, 'generation': ?generation});
}

/// Firestore that records the data of every `update` its batches send, to
/// see which `generation` a change carries.
class RecordingFirestore extends FakeFirebaseFirestore {
  /// Every update sent so far: the document path and the data.
  final updates = <({String path, Map<Object, Object?> data})>[];

  @override
  WriteBatch batch() => _RecordingBatch(super.batch(), updates);

  /// The data of the updates of the document [path], oldest first.
  List<Map<Object, Object?>> updatesOf(String path) => [
    for (final update in updates)
      if (update.path == path) update.data,
  ];
}

class _RecordingBatch implements WriteBatch {
  new(this._inner, this._updates);

  final WriteBatch _inner;
  final List<({String path, Map<Object, Object?> data})> _updates;

  @override
  Future<void> commit() => _inner.commit();

  @override
  void delete(DocumentReference document) => _inner.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _inner.set(document, data, options);

  @override
  void update<T>(DocumentReference<T> document, T data) {
    _updates.add((
      path: document.path,
      data: Map<Object, Object?>.of(data! as Map<Object, Object?>),
    ));
    _inner.update(document, data);
  }
}

/// A household whose cook runs go through [RecordingFirestore].
Future<
  ({CookRunRepository runs, RecordingFirestore firestore, PayloadCipher cipher})
>
openRecordingHousehold() async {
  final firestore = RecordingFirestore();
  final cipher = PayloadCipher(await PayloadCipher.newDataKey());
  return (
    runs: CookRunRepository(
      scope: (householdId: 'h1', firestore: firestore, cipher: cipher),
    ),
    firestore: firestore,
    cipher: cipher,
  );
}

/// Stores [run] sealed in a [openRecordingHousehold] household, with the
/// plaintext [generation].
Future<void> seedRecorded(
  ({CookRunRepository runs, RecordingFirestore firestore, PayloadCipher cipher})
  household,
  CookRun run, {
  required String generation,
}) async {
  final reference = household.firestore
      .collection('households')
      .doc('h1')
      .collection('cook_runs');
  final sealed = await SealedCollection(
    reference,
    cipher: household.cipher,
  ).seal(run.id, run.toJson());
  await reference.doc(run.id).set({...sealed, 'generation': generation});
}
