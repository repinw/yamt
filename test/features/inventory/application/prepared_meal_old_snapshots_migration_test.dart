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
import 'package:yamt/features/inventory/application/prepared_meal_snapshots_migration.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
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

/// How the store behaves when the pass writes.
enum _Mode { works, refuses, throws }

class _InterferingMealStore extends FirestorePreparedMealStore {
  const new({
    required super.firestore,
    required super.cipher,
    required this.mode,
    required this.updateCalls,
  });

  final _Mode mode;
  final List<String> updateCalls;

  @override
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  }) async =>
      mode == _Mode.works &&
      await super.save(householdId: householdId, id: id, data: data);

  @override
  Future<bool> delete({
    required String householdId,
    required String id,
  }) async =>
      mode == _Mode.works &&
      await super.delete(householdId: householdId, id: id);

  @override
  Future<bool> update({
    required String householdId,
    required String id,
    required Map<String, dynamic>? Function(Map<String, dynamic> current)
    change,
  }) async {
    updateCalls.add(id);
    if (mode == _Mode.throws) throw StateError('transaction failed');
    if (mode == _Mode.refuses) return false;
    return await super.update(householdId: householdId, id: id, change: change);
  }
}

class _InterferingTemplateStore extends FirestorePreparedMealTemplateStore {
  const new({
    required super.firestore,
    required super.cipher,
    required this.mode,
    required this.updateCalls,
  });

  final _Mode mode;
  final List<String> updateCalls;

  @override
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  }) async =>
      mode == _Mode.works &&
      await super.save(householdId: householdId, id: id, data: data);

  @override
  Future<bool> delete({
    required String householdId,
    required String id,
  }) async =>
      mode == _Mode.works &&
      await super.delete(householdId: householdId, id: id);

  @override
  Future<bool> update({
    required String householdId,
    required String id,
    required Map<String, dynamic>? Function(Map<String, dynamic> current)
    change,
  }) async {
    updateCalls.add(id);
    if (mode == _Mode.throws) throw StateError('transaction failed');
    if (mode == _Mode.refuses) return false;
    return await super.update(householdId: householdId, id: id, change: change);
  }
}

/// The repository of the household that the app is in now.
class _Household {
  new(this.repository);

  PreparedMealTemplateRepository repository;
}

class _ThrowingReadTemplateStore extends FirestorePreparedMealTemplateStore {
  const new({required super.firestore, required super.cipher});

  @override
  Future<List<PreparedMealTemplateDocument>> readAll({
    required String householdId,
  }) async => throw StateError('read failed');
}

/// The two kinds of document that hold snapshots, run through the same tests.
class _Kind {
  const new({
    required this.label,
    required this.collection,
    required this.start,
    required this.count,
    required this.overrides,
    required this.store,
    required this.rebuild,
    required this.delete,
    required this.save,
    required this.read,
  });

  final String label;
  final String collection;

  /// The start of the app that loads this kind of document: the controller
  /// that the pass has to be started from.
  final Future<void> Function(ProviderContainer container) start;

  /// How many documents the app reads after the start.
  final Future<int> Function(ProviderContainer container) count;
  final List<Override> Function(Object store) overrides;

  /// Builds the controller again, as a rebuild of the app does.
  final Future<void> Function(ProviderContainer container) rebuild;
  final Future<void> Function(FirebaseFirestoreAndCipher world, String id)
  delete;
  final Object Function(FirebaseFirestoreAndCipher, _Mode, List<String>) store;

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
      await container.read(preparedMealsControllerProvider.future);
    },
    count: (container) async =>
        (await container.read(preparedMealsControllerProvider.future)).length,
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
    store: (w, mode, calls) => _InterferingMealStore(
      firestore: w.firestore,
      cipher: w.cipher,
      mode: mode,
      updateCalls: calls,
    ),
    rebuild: (container) async {
      container.invalidate(preparedMealsControllerProvider);
      await container.read(preparedMealsControllerProvider.future);
    },
    delete: (w, id) async {
      await FirestorePreparedMealStore(
        firestore: w.firestore,
        cipher: w.cipher,
      ).delete(householdId: _household, id: id);
    },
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
    // The pass of the templates is its own keep-alive provider: nothing
    // reads the templates controller.
    start: (container) async {
      container.listen(preparedMealTemplatesMigrationProvider, (_, _) {});
      await container.read(preparedMealTemplatesMigrationProvider.future);
    },
    count: (container) async =>
        (await container.read(preparedMealTemplateRepositoryProvider).readAll())
            .length,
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
    store: (w, mode, calls) => _InterferingTemplateStore(
      firestore: w.firestore,
      cipher: w.cipher,
      mode: mode,
      updateCalls: calls,
    ),
    rebuild: (container) async {
      container.invalidate(preparedMealTemplatesMigrationProvider);
      await container.read(preparedMealTemplatesMigrationProvider.future);
    },
    delete: (w, id) async {
      await FirestorePreparedMealTemplateStore(
        firestore: w.firestore,
        cipher: w.cipher,
      ).delete(householdId: _household, id: id);
    },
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
  new(this.kind, this.firestore, this.cipher);

  final _Kind kind;
  final FakeFirebaseFirestore firestore;
  final PayloadCipher cipher;

  FirebaseFirestoreAndCipher get _parts =>
      FirebaseFirestoreAndCipher(firestore, cipher);

  /// What the pass asked the store to update, in order.
  final List<String> updateCalls = <String>[];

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
    _Mode mode = _Mode.works,
  }) async {
    final store = kind.store(_parts, mode, updateCalls);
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

          final container = await world.start(mode: _Mode.refuses);
          await _time();

          expect(await world.payloads(), before);
          expect(
            await kind.count(container),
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

      test(
        'a transaction that throws writes nothing and the list loads',
        () async {
          final world = await _world(kind);
          await world.put('a', _oldMeal('a'));
          final before = await world.payloads();

          final container = await world.start(mode: _Mode.throws);
          await _time();

          expect(world.updateCalls, isNotEmpty, reason: 'it was tried');
          expect(await world.payloads(), before);
          expect(await kind.count(container), 1);
        },
      );

      test('a document deleted on the server meanwhile is not brought back, '
          'the others are written', () async {
        final world = await _world(kind);
        await world.put('a', _oldMeal('a'));
        await world.put('b', _oldMeal('b'));
        final status = StreamController<AppUpdateStatus>();
        addTearDown(status.close);
        await world.start(statusStream: status.stream);
        await kind.delete(world._parts, 'a');

        status.add(const AppUpToDate());
        await _time();

        final docs = await world.docs();
        expect(docs.keys.toSet(), {'b'});
        for (final snapshot in _snapshots(docs['b']!)) {
          expect(snapshot['never_stocked'], isFalse);
        }
      });

      test('a snapshot that already has never_stocked true keeps true, the '
          'missing one gets false', () async {
        final world = await _world(kind);
        final doc = _oldMeal('a');
        _snapshots(doc).first['never_stocked'] = true;
        await world.put('a', doc);

        await world.start();
        await _time();

        final stored = (await world.docs())['a']!;
        expect(_snapshots(stored).map((s) => s['never_stocked']), [
          true,
          false,
        ]);
      });

      test('a rebuild while the pass waits for the status starts no second '
          'pass', () async {
        final world = await _world(kind);
        await world.put('a', _oldMeal('a'));
        final status = StreamController<AppUpdateStatus>();
        addTearDown(status.close);
        final container = await world.start(statusStream: status.stream);
        await kind.rebuild(container);
        await _time();

        status.add(const AppUpToDate());
        await _time();

        expect(world.updateCalls, ['a']);
        for (final snapshot in _snapshots((await world.docs())['a']!)) {
          expect(snapshot['never_stocked'], isFalse);
        }
      });
    });
  }

  group('template migration provider', () {
    final kind = _kinds.last;

    test('runs with no templates controller ever read', () async {
      final world = await _world(kind);
      await world.put('a', _oldMeal('a'));

      await world.start();
      await _time();

      // Nothing here reads the templates controller: the pass runs from
      // the migration provider alone.
      for (final snapshot in _snapshots((await world.docs())['a']!)) {
        expect(snapshot['never_stocked'], isFalse);
      }
    });

    test('runs again for the repository of another household', () async {
      final first = await _world(kind);
      final second = await _world(kind);
      await first.put('a', _oldMeal('a'));
      await second.put('b', _oldMeal('b'));
      PreparedMealTemplateRepository repositoryOf(_World world) =>
          FirestorePreparedMealTemplateRepository(
            household: (
              householdId: _household,
              store: world.kind.store(
                world._parts,
                _Mode.works,
                <String>[],
              ) as PreparedMealTemplateStore,
            ),
            sessionShutdownSignal: SessionShutdownSignal(),
          );
      final household = _Household(repositoryOf(first));
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWith(
            (ref) => household.repository,
          ),
          appUpdateStatusProvider.overrideWith(
            (ref) => Stream.value(const AppUpToDate()),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(preparedMealTemplatesMigrationProvider, (_, _) {});
      await container.read(preparedMealTemplatesMigrationProvider.future);
      await _time();
      expect(
        _snapshots((await first.docs())['a']!).first['never_stocked'],
        isFalse,
      );
      expect(
        _snapshots((await second.docs())['b']!).first['never_stocked'],
        isNull,
      );

      household.repository = repositoryOf(second);
      container.invalidate(preparedMealTemplateRepositoryProvider);
      await container.read(preparedMealTemplatesMigrationProvider.future);
      await _time();

      for (final snapshot in _snapshots((await second.docs())['b']!)) {
        expect(snapshot['never_stocked'], isFalse);
      }
    });

    test('a read that throws surfaces no error and writes nothing', () async {
      final world = await _world(kind);
      await world.put('a', _oldMeal('a'));
      final before = await world.payloads();
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWithValue(
            FirestorePreparedMealTemplateRepository(
              household: (
                householdId: _household,
                store: _ThrowingReadTemplateStore(
                  firestore: world.firestore,
                  cipher: world.cipher,
                ),
              ),
              sessionShutdownSignal: SessionShutdownSignal(),
            ),
          ),
          appUpdateStatusProvider.overrideWith(
            (ref) => Stream.value(const AppUpToDate()),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(preparedMealTemplatesMigrationProvider, (_, _) {});

      await container.read(preparedMealTemplatesMigrationProvider.future);
      await _time();

      expect(
        container.read(preparedMealTemplatesMigrationProvider).hasError,
        isFalse,
      );
      expect(await world.payloads(), before);
    });
  });
}
