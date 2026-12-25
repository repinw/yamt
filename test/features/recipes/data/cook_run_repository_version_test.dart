import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../kochmodus/acceptance/acceptance_harness.dart'
    show RecordingFirestore;
import '../cook_run_fixtures.dart';
import '../cook_run_version_fixtures.dart';

// The two plaintext fields of step 1 of #1028 next to `payload` and
// `generation`: `version_id` (the Fassung a cooking started with, left out
// for the Original) and `not_weighed` (the ids of the lines "nicht gewogen",
// in the order of the lines).

/// A database whose batches wait in [waiting] once [holds] is on, as a posted
/// commit that a following read overtakes.
class _HoldingFirestore extends FakeFirebaseFirestore {
  bool holds = false;

  final waiting = <WriteBatch>[];

  Future<void> landOne() => waiting.removeAt(0).commit();

  Future<void> landAll() async {
    while (waiting.isNotEmpty) {
      await landOne();
    }
  }

  @override
  WriteBatch batch() =>
      holds ? _HeldBatch(super.batch(), waiting) : super.batch();
}

abstract class _ForwardingBatch implements WriteBatch {
  new(this._batch);

  final WriteBatch _batch;

  @override
  void delete(DocumentReference<Object?> document) => _batch.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _batch.set(document, data, options);

  @override
  void update<T>(DocumentReference<T> document, T data) =>
      _batch.update(document, data);
}

class _HeldBatch extends _ForwardingBatch {
  new(super._batch, this._waiting);

  final List<WriteBatch> _waiting;

  @override
  Future<void> commit() async => _waiting.add(_batch);
}

/// A database whose commits stay open until [landAll].
class _SlowFirestore extends FakeFirebaseFirestore {
  bool slow = false;

  final open = <({WriteBatch batch, Completer<void> done})>[];

  Future<void> landAll() async {
    while (open.isNotEmpty) {
      final commit = open.removeAt(0);
      await commit.batch.commit();
      commit.done.complete();
    }
    await Future<void>.delayed(Duration.zero);
  }

  @override
  WriteBatch batch() => slow ? _SlowBatch(super.batch(), open) : super.batch();
}

class _SlowBatch extends _ForwardingBatch {
  new(super._batch, this._open);

  final List<({WriteBatch batch, Completer<void> done})> _open;

  @override
  Future<void> commit() {
    final done = Completer<void>();
    _open.add((batch: _batch, done: done));
    return done.future;
  }
}

// line-0 Linsen (open), line-1 "Paprikapulver" (nicht gewogen), line-2
// "Salz" ("weggelassen": left out, not marked).
CookRun _versioned() => cookRunWith(
  buildCookRun(
    lines: [
      textLine('line-0', '200 g Linsen'),
      textLine('line-1', 'Paprikapulver', settlement: const LineIgnored()),
      textLine('line-2', 'Salz', settlement: const LineIgnored()),
    ],
  ),
  versionId: 'v-1',
  notWeighed: {'line-1'},
);

// An old stored cooking (before P43): a left-out "Salz" is read as "nicht
// gewogen" by its text. A new cooking starts "Salz" open.
CookRun _ordinary() => buildCookRun(
  lines: [
    textLine('line-0', '200 g Linsen'),
    textLine('line-1', 'Salz', settlement: const LineIgnored()),
  ],
);

void main() {
  late PayloadCipher cipher;
  late FakeFirebaseFirestore firestore;

  setUp(() async {
    cipher = PayloadCipher(await PayloadCipher.newDataKey());
    firestore = FakeFirebaseFirestore();
  });

  CollectionReference<Map<String, dynamic>> collection() =>
      firestore.collection('households').doc('h1').collection('cook_runs');

  SealedCollection sealed() => SealedCollection(collection(), cipher: cipher);

  CookRunRepository repository() => CookRunRepository(
    scope: (householdId: 'h1', firestore: firestore, cipher: cipher),
  );

  Future<void> settle(CookRunRepository repo) async {
    await repo.pending;
    await Future<void>.delayed(Duration.zero);
  }

  Future<Map<String, dynamic>> raw(String id) async =>
      (await collection().doc(id).get()).data()!;

  Future<void> store(
    CookRun run, {
    Map<String, Object?> fields = const {},
  }) async {
    await collection().doc(run.id).set({
      ...await sealed().seal(run.id, run.toJson()),
      ...fields,
    });
  }

  test('create writes the Fassung and the lines "nicht gewogen" as '
      'plaintext fields', () async {
    final repo = repository();

    await repo.create(_versioned());
    await settle(repo);

    final stored = await raw('recipe-t1');
    expect(stored['version_id'], 'v-1');
    expect(stored['not_weighed'], ['line-1']);
    expect(stored.keys.toSet(), {
      'payload',
      'generation',
      'version_id',
      'not_weighed',
    });
    expect(await repo.load('recipe-t1'), _versioned());
  });

  test('create of an old cooking writes exactly the fields of today, '
      'although its left-out "Salz" reads "nicht gewogen"', () async {
    final repo = repository();

    await repo.create(_ordinary());
    await settle(repo);

    expect((await raw('recipe-t1')).keys.toSet(), {'payload', 'generation'});
    expect((await repo.load('recipe-t1'))!.notWeighed, {'line-1'});
  });

  test('create writes `not_weighed` also as an empty list when the set is '
      'not what a missing field would mean', () async {
    final repo = repository();
    final run = _ordinary().settle('line-1', const LineIgnored());

    await repo.create(run);
    await settle(repo);

    expect((await raw('recipe-t1'))['not_weighed'], <Object?>[]);
    expect((await repo.load('recipe-t1'))!.notWeighed, isEmpty);
  });

  test('create of a Fassung without a line "nicht gewogen" writes no '
      '`not_weighed`', () async {
    final repo = repository();
    final run = cookRunWith(buildCookRun(), versionId: 'last-cook');

    await repo.create(run);
    await settle(repo);

    final stored = await raw('recipe-t1');
    expect(stored['version_id'], 'last-cook');
    expect(stored.containsKey('not_weighed'), isFalse);
  });

  test('an unrelated mutate keeps both fields', () async {
    final repo = repository();
    await repo.create(_versioned());
    await settle(repo);

    final changed = await repo.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 6),
    );
    await settle(repo);

    final stored = await raw('recipe-t1');
    expect(stored['version_id'], 'v-1');
    expect(stored['not_weighed'], ['line-1']);
    expect(changed.versionId, 'v-1');
    expect(changed.notWeighed, {'line-1'});
    expect(await repo.load('recipe-t1'), changed);
  });

  test('every mutate sends the Fassung and a stored `not_weighed` again, as '
      'the generation', () async {
    final recording = RecordingFirestore();
    firestore = recording;
    final repo = repository();
    await repo.create(_versioned());
    await settle(repo);

    await repo.mutate('recipe-t1', (run) => run.copyWith(portions: 6));
    await repo.mutate('recipe-t1', (run) => run.copyWith(portions: 7));
    await settle(repo);

    final sent = recording.updatesOf('households/h1/cook_runs/recipe-t1');
    expect(sent, hasLength(2));
    for (final data in sent) {
      expect(data['version_id'], 'v-1');
      expect(data['not_weighed'], ['line-1']);
      expect(data['generation'], isNotNull);
    }
  });

  test(
    'a mutate of a cooking stored without the fields sends neither',
    () async {
      final recording = RecordingFirestore();
      firestore = recording;
      final repo = repository();
      await store(buildCookRun(), fields: const {'generation': 'g1'});

      await repo.mutate('recipe-t1', (run) => run.copyWith(portions: 6));
      await settle(repo);

      final sent = recording.updatesOf('households/h1/cook_runs/recipe-t1');
      expect(sent, hasLength(1));
      expect(sent.single.containsKey('version_id'), isFalse);
      expect(sent.single.containsKey('not_weighed'), isFalse);
    },
  );

  test('a run stored without the field with "Salz" left out still has "Salz" '
      'not weighed after a portions change', () async {
    final repo = repository();
    await store(_ordinary(), fields: const {'generation': 'g1'});

    final changed = await repo.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 6),
    );
    await settle(repo);

    expect(changed.isNotWeighed('line-1'), isTrue);
    expect((await repo.load('recipe-t1'))!.isNotWeighed('line-1'), isTrue);
    expect((await repo.watchAll().first).single.isNotWeighed('line-1'), isTrue);
    expect((await raw('recipe-t1')).containsKey('not_weighed'), isFalse);
  });

  test(
    'a change of the set on a run stored without the field writes it',
    () async {
      final repo = repository();
      await store(_ordinary(), fields: const {'generation': 'g1'});

      await repo.mutate('recipe-t1', (run) => run.withNotWeighed('line-0'));
      await settle(repo);

      expect((await raw('recipe-t1'))['not_weighed'], ['line-0', 'line-1']);
      expect((await repo.load('recipe-t1'))!.notWeighed, {'line-0', 'line-1'});
    },
  );

  test('"Weglassen" of the last line "nicht gewogen" writes an empty '
      '`not_weighed`', () async {
    final repo = repository();
    await repo.create(_versioned());
    await settle(repo);

    await repo.mutate(
      'recipe-t1',
      (run) => run.settle('line-1', const LineIgnored()),
    );
    await settle(repo);

    expect((await raw('recipe-t1'))['not_weighed'], <Object?>[]);
    expect((await repo.load('recipe-t1'))!.isNotWeighed('line-1'), isFalse);
  });

  test('a stored field of a stored run decides, also for "Salz"', () async {
    final repo = repository();
    await store(
      _versioned(),
      fields: const {
        'generation': 'g1',
        'version_id': 'v-1',
        'not_weighed': <String>['line-1'],
      },
    );

    final read = (await repo.load('recipe-t1'))!;

    expect(read.notWeighed, {'line-1'});
    expect(read.isNotWeighed('line-2'), isFalse);
  });

  group('a malformed field is an unreadable run', () {
    final malformed = <String, Map<String, Object?>>{
      'not_weighed is a string': {'not_weighed': 'line-1'},
      'not_weighed holds a number': {
        'not_weighed': <Object?>['line-1', 7],
      },
      'not_weighed is a number': {'not_weighed': 3},
      'version_id is a number': {'version_id': 7},
    };

    for (final MapEntry(:key, :value) in malformed.entries) {
      test('$key: watchAll skips it and keeps the others', () async {
        final good = buildCookRun(id: 'recipe-good', recipeId: 'good');
        await store(good, fields: const {'generation': 'g1'});
        await store(
          _versioned(),
          fields: {'generation': 'g1', 'version_id': 'v-1', ...value},
        );

        final runs = await repository().watchAll().first;

        expect([for (final run in runs) run.id], ['recipe-good']);
      });

      test('$key: load throws', () async {
        await store(
          _versioned(),
          fields: {'generation': 'g1', 'version_id': 'v-1', ...value},
        );

        await expectLater(repository().load('recipe-t1'), throwsA(anything));
      });

      test('$key: mutate does not write', () async {
        await store(
          _versioned(),
          fields: {'generation': 'g1', 'version_id': 'v-1', ...value},
        );
        final before = await raw('recipe-t1');

        await expectLater(
          repository().mutate('recipe-t1', (run) => run.copyWith(portions: 2)),
          throwsA(anything),
        );

        expect(await raw('recipe-t1'), before);
      });
    }
  });

  test('after `not_weighed: []` is stored and a line is marked again, the '
      'field is still written', () async {
    final repo = repository();
    await store(
      _ordinary(),
      fields: const {'generation': 'g1', 'not_weighed': <String>[]},
    );

    await repo.mutate('recipe-t1', (run) => run.withNotWeighed('line-1'));
    await settle(repo);

    // The set now equals what a missing field would mean ("Salz"), but the
    // stored document has the field, so it is written, not left out.
    expect((await raw('recipe-t1'))['not_weighed'], ['line-1']);
    expect((await repo.load('recipe-t1'))!.notWeighed, {'line-1'});
  });

  test('a cooking from 3.11.1 without the field, "Salz" left out by the '
      "user's own tap: it reads as \"nicht gewogen\" (nothing can tell the "
      'two apart), and "Weglassen" afterwards writes the field', () async {
    final repo = repository();
    // 3.11.1 knows only "ignored": the tap on "Salz" and the start both
    // store the same payload, so the new app reads it as "nicht gewogen".
    await store(_ordinary(), fields: const {'generation': 'g1'});
    expect((await repo.load('recipe-t1'))!.isNotWeighed('line-1'), isTrue);

    await repo.mutate(
      'recipe-t1',
      (run) => run.settle('line-1', const LineIgnored()),
    );
    await settle(repo);

    expect((await raw('recipe-t1'))['not_weighed'], <Object?>[]);
    expect((await repo.load('recipe-t1'))!.isNotWeighed('line-1'), isFalse);
  });

  group('a read that overtakes a posted write, with both fields', () {
    late _HoldingFirestore holding;
    late CookRunRepository repo;
    final run = _versioned();

    setUp(() async {
      holding = _HoldingFirestore();
      firestore = holding;
      repo = repository();
      await repo.create(run);
      await settle(repo);
      holding.holds = true;
    });

    test('two quick mutates lose nothing', () async {
      await repo.mutate(run.id, (r) => r.copyWith(portions: 8));
      final changed = await repo.mutate(
        run.id,
        (r) => r.settle('line-0', const LineShopping()),
      );

      expect(changed.portions, 8);
      await holding.landAll();
      final loaded = (await repo.load(run.id))!;
      expect(loaded.portions, 8);
      expect(loaded.lineOf('line-0')!.settlement, const LineShopping());
      expect(loaded.versionId, 'v-1');
      expect(loaded.notWeighed, {'line-1'});
      expect((await raw(run.id))['version_id'], 'v-1');
      expect((await raw(run.id))['not_weighed'], ['line-1']);
    });

    test('a read that finds only the earlier of two writes goes on', () async {
      await repo.mutate(run.id, (r) => r.copyWith(portions: 8));
      await repo.mutate(
        run.id,
        (r) => r.settle('line-0', const LineShopping()),
      );
      await holding.landOne();

      final loaded = (await repo.load(run.id))!;
      final changed = await repo.mutate(
        run.id,
        (r) => r.withNotWeighed('line-2'),
      );
      await holding.landAll();

      expect(loaded.lineOf('line-0')!.settlement, const LineShopping());
      expect(changed.portions, 8);
      expect(changed.lineOf('line-0')!.settlement, const LineShopping());
      expect(changed.notWeighed, {'line-1', 'line-2'});
      expect(changed.versionId, 'v-1');
      expect(await repo.load(run.id), changed);
    });

    test(
      'a change of the set goes on from the write the read missed',
      () async {
        await repo.mutate(run.id, (r) => r.withNotWeighed('line-2'));
        final changed = await repo.mutate(
          run.id,
          (r) => r.copyWith(portions: 5),
        );

        expect(changed.notWeighed, {'line-1', 'line-2'});
        await holding.landAll();
        final loaded = (await repo.load(run.id))!;
        expect(loaded, changed);
        expect((await raw(run.id))['not_weighed'], ['line-1', 'line-2']);
      },
    );
  });

  group('a write right after create, with both fields', () {
    late _SlowFirestore slow;
    late CookRunRepository repo;
    final run = _versioned();

    setUp(() {
      slow = _SlowFirestore();
      firestore = slow;
      repo = repository();
    });

    test('two quick mutates while the create is still posted lose '
        'nothing', () async {
      slow.slow = true;
      await repo.create(run);

      await repo.mutate(run.id, (r) => r.copyWith(portions: 8));
      final changed = await repo.mutate(
        run.id,
        (r) => r.settle('line-0', const LineShopping()),
      );

      expect(changed.portions, 8);
      expect(changed.versionId, 'v-1');
      expect(changed.notWeighed, {'line-1'});
      expect(await repo.load(run.id), changed);
      await slow.landAll();
      final loaded = (await repo.load(run.id))!;
      expect(loaded, changed);
      expect((await raw(run.id))['version_id'], 'v-1');
      expect((await raw(run.id))['not_weighed'], ['line-1']);
    });

    test('a mutate that finds the landed create goes on', () async {
      slow.slow = true;
      await repo.create(run);
      await slow.landAll();
      slow.slow = true;

      await repo.mutate(run.id, (r) => r.copyWith(portions: 8));
      final changed = await repo.mutate(
        run.id,
        (r) => r.withNotWeighed('line-2'),
      );
      await slow.landAll();

      expect(changed.portions, 8);
      expect(changed.notWeighed, {'line-1', 'line-2'});
      expect(await repo.load(run.id), changed);
    });
  });
}
