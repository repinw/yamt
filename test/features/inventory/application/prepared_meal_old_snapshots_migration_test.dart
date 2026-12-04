import 'dart:async';
import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_templates_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meals_controller.dart';

import '../../../support/prepared_meal_test_data.dart';

const _household = 'household-1';

/// A meal as it was stored before 3.11.1: each component's
/// `source_item_snapshot` has no `never_stocked`. Two components, so that
/// "each component" counts.
Map<String, dynamic> _oldMeal(String id, {String name = 'Rice bowl'}) {
  final json = jsonDecode(
    jsonEncode(preparedMealTestData(id: id, name: name).toJson()),
  ) as Map<String, dynamic>;
  final components = json['components'] as List<dynamic>;
  components.add(jsonDecode(jsonEncode(components.single)));
  for (final component in components) {
    ((component as Map<String, dynamic>)['source_item_snapshot']
            as Map<String, dynamic>)
        .remove('never_stocked');
  }
  return json;
}

/// The same meal as the app stores it now: the field is in each snapshot.
Map<String, dynamic> _currentMeal(String id) {
  final json = _oldMeal(id);
  for (final component in json['components'] as List<dynamic>) {
    ((component as Map<String, dynamic>)['source_item_snapshot']
            as Map<String, dynamic>)['never_stocked'] =
        false;
  }
  return json;
}

class _FailingMealStore extends FirestorePreparedMealStore {
  const new({required super.firestore, required super.cipher});

  @override
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  }) async => false;

  @override
  Future<bool> delete({
    required String householdId,
    required String id,
  }) async => false;
}

class _FailingTemplateStore extends FirestorePreparedMealTemplateStore {
  const new({required super.firestore, required super.cipher});

  @override
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  }) async => false;

  @override
  Future<bool> update({
    required String householdId,
    required String id,
    required Map<String, dynamic>? Function(Map<String, dynamic> current)
    change,
  }) async => false;

  @override
  Future<bool> delete({
    required String householdId,
    required String id,
  }) async => false;
}

/// The two kinds of document that hold snapshots, run through the same tests.
class _Kind {
  const new({
    required this.label,
    required this.collection,
    required this.start,
    required this.overrides,
    required this.store,
    required this.failingStore,
    required this.save,
    required this.read,
  });

  final String label;
  final String collection;

  /// The start of the app that loads this kind of document: the controller
  /// that the pass has to be started from.
  final Future<int> Function(ProviderContainer container) start;
  final List<Override> Function(Object store) overrides;
  final Object Function(FirebaseFirestoreAndCipher) store;
  final Object Function(FirebaseFirestoreAndCipher) failingStore;

  /// Writes stored data as it is, and reads the decrypted documents.
  final Future<void> Function(
    FirebaseFirestoreAndCipher world,
    String id,
    Map<String, dynamic> data,
  )
  save;
  final Future<Map<String, Map<String, dynamic>>> Function(
    FirebaseFirestoreAndCipher world,
  )
  read;
}

class FirebaseFirestoreAndCipher {
  const new(this.firestore, this.cipher);

  final FakeFirebaseFirestore firestore;
  final PayloadCipher cipher;
}

final List<_Kind> _kinds = [
  _Kind(
    label: 'meal',
    collection: 'prepared_meals',
    start: (container) async {
      container.listen(preparedMealsControllerProvider, (_, _) {});
      return (await container.read(preparedMealsControllerProvider.future))
          .length;
    },
    overrides: (store) => [
      preparedMealRepositoryProvider.overrideWithValue(
        FirestorePreparedMealRepository(
          household: (
            householdId: _household,
            store: store as PreparedMealStore,
          ),
          sessionShutdownSignal: SessionShutdownSignal(),
        ),
      ),
    ],
    store: (w) =>
        FirestorePreparedMealStore(firestore: w.firestore, cipher: w.cipher),
    failingStore: (w) =>
        _FailingMealStore(firestore: w.firestore, cipher: w.cipher),
    save: (w, id, data) async {
      await FirestorePreparedMealStore(
        firestore: w.firestore,
        cipher: w.cipher,
      ).save(householdId: _household, id: id, data: data);
    },
    read: (w) async => {
      for (final doc in await FirestorePreparedMealStore(
        firestore: w.firestore,
        cipher: w.cipher,
      ).readAll(householdId: _household))
        doc.id: Map<String, dynamic>.from(doc.data),
    },
  ),
  _Kind(
    label: 'template',
    collection: 'prepared_meal_templates',
    start: (container) async {
      container.listen(preparedMealTemplatesControllerProvider, (_, _) {});
      return (await container.read(
        preparedMealTemplatesControllerProvider.future,
      )).length;
    },
    overrides: (store) => [
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FirestorePreparedMealTemplateRepository(
          household: (
            householdId: _household,
            store: store as PreparedMealTemplateStore,
          ),
          sessionShutdownSignal: SessionShutdownSignal(),
        ),
      ),
    ],
    store: (w) => FirestorePreparedMealTemplateStore(
      firestore: w.firestore,
      cipher: w.cipher,
    ),
    failingStore: (w) =>
        _FailingTemplateStore(firestore: w.firestore, cipher: w.cipher),
    save: (w, id, data) async {
      await FirestorePreparedMealTemplateStore(
        firestore: w.firestore,
        cipher: w.cipher,
      ).save(householdId: _household, id: id, data: data);
    },
    read: (w) async => {
      for (final doc in await FirestorePreparedMealTemplateStore(
        firestore: w.firestore,
        cipher: w.cipher,
      ).readAll(householdId: _household))
        doc.id: Map<String, dynamic>.from(doc.data),
    },
  ),
];

class _World {
  const new(this.kind, this.firestore, this.cipher);

  final _Kind kind;
  final FakeFirebaseFirestore firestore;
  final PayloadCipher cipher;

  FirebaseFirestoreAndCipher get _parts =>
      FirebaseFirestoreAndCipher(firestore, cipher);

  Object get seedStore => kind.store(_parts);

  Future<void> put(String id, Map<String, dynamic> data) =>
      kind.save(_parts, id, data);

  /// The decrypted documents, by id.
  Future<Map<String, Map<String, dynamic>>> docs() => kind.read(_parts);

  /// The raw sealed payloads: a document that is written again gets a new one.
  Future<Map<String, Object?>> payloads() async {
    final snapshot = await firestore
        .collection('households/$_household/${kind.collection}')
        .get();
    return {for (final doc in snapshot.docs) doc.id: doc.data()['payload']};
  }

  Future<ProviderContainer> start({
    AppUpdateStatus? status = const AppUpToDate(),
    Stream<AppUpdateStatus>? statusStream,
    bool failingWrites = false,
  }) async {
    final store = failingWrites ? kind.failingStore(_parts) : seedStore;
    final container = ProviderContainer(
      overrides: [
        ...kind.overrides(store),
        appUpdateStatusProvider.overrideWith(
          (ref) => statusStream ?? Stream.value(status!),
        ),
      ],
    );
    addTearDown(container.dispose);
    await kind.start(container);
    return container;
  }
}

Future<void> _time() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await pumpEventQueue();
  }
}

Future<_World> _world(_Kind kind) async => _World(
  kind,
  FakeFirebaseFirestore(),
  PayloadCipher(await PayloadCipher.newDataKey()),
);

List<Map<String, dynamic>> _snapshots(Map<String, dynamic> doc) => [
  for (final component in doc['components'] as List<dynamic>)
    (component as Map<String, dynamic>)['source_item_snapshot']
        as Map<String, dynamic>,
];

// Source: architecture/hygiene.md ("a change that leaves stored data that the
// new app cannot read needs a migration that rewrites the stored data"; the
// users' data must survive every release). Meals and Kochbuch templates
// stored before 3.11.1 hold snapshots without never_stocked: the temporary
// migration writes the field (false) into each snapshot, once the update
// status is known and not "update required".
void main() {
  for (final kind in _kinds) {
    group(kind.label, () {
      test('every snapshot of every old document gets never_stocked false, '
          'nothing else changes, nothing is deleted', () async {
        final world = await _world(kind);
        await world.put('a', _oldMeal('a'));
        await world.put('b', _oldMeal('b', name: 'Soup'));

        await world.start();
        await _time();

        final docs = await world.docs();
        expect(docs.keys.toSet(), {'a', 'b'});
        for (final id in ['a', 'b']) {
          expect(_snapshots(docs[id]!), hasLength(2));
          for (final snapshot in _snapshots(docs[id]!)) {
            expect(snapshot['never_stocked'], isFalse, reason: id);
          }
          expect(docs[id], _currentMeal(id)..['name'] = docs[id]!['name']);
        }
        expect(docs['b']!['name'], 'Soup');
      });

      test(
        'a document that has the field in all snapshots is not written',
        () async {
          final world = await _world(kind);
          await world.put('old', _oldMeal('old'));
          await world.put('current', _currentMeal('current'));
          final before = await world.payloads();

          await world.start();
          await _time();

          final after = await world.payloads();
          expect(after['current'], before['current'], reason: 'not written');
          expect(after['old'], isNot(before['old']), reason: 'written');
        },
      );

      test('below the minimum version nothing is written', () async {
        final world = await _world(kind);
        await world.put('a', _oldMeal('a'));
        final before = await world.payloads();

        await world.start(status: const AppUpdateRequired());
        await _time();

        expect(await world.payloads(), before);
      });

      test(
        'a failed write leaves everything and the list still loads',
        () async {
          final world = await _world(kind);
          await world.put('a', _oldMeal('a'));
          final before = await world.payloads();

          final container = await world.start(failingWrites: true);
          await _time();

          expect(await world.payloads(), before);
          expect(
            await kind.start(container),
            1,
            reason: 'the list loads with the document',
          );
        },
      );

      test('a second start writes nothing', () async {
        final world = await _world(kind);
        await world.put('a', _oldMeal('a'));
        await world.start();
        await _time();
        final afterFirst = await world.payloads();

        await world.start();
        await _time();

        expect(await world.payloads(), afterFirst);
      });

      test('a document changed on the server meanwhile keeps the newer '
          'content', () async {
        final world = await _world(kind);
        await world.put('a', _oldMeal('a'));
        final status = StreamController<AppUpdateStatus>();
        addTearDown(status.close);
        await world.start(statusStream: status.stream);
        // Someone else renames it after the list was read, before the pass.
        await world.put('a', _oldMeal('a', name: 'Newer name'));

        status.add(const AppUpToDate());
        await _time();

        final doc = (await world.docs())['a']!;
        expect(doc['name'], 'Newer name');
        for (final snapshot in _snapshots(doc)) {
          expect(snapshot['never_stocked'], isFalse);
        }
      });
    });
  }
}
