import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../recipes/cook_run_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// R1 (review 2026-12-04): when the server refuses a waiting change (a mutate)
// of the stored cooking, the page keeps showing the stored cooking, saved,
// and the next edit is a change of it, not a new create.
const _recipe = KochmodusTarget.recipe(recipeId: 't1');
const _runId = 'recipe-t1';
const _path = 'households/h1/cook_runs/$_runId';

/// Firestore whose update batches wait for [gate] while [holds] is on and
/// then fail, as the server refusing a queued change.
class _RefusingUpdates extends FakeFirebaseFirestore {
  bool holds = false;
  Completer<void>? gate;
  final creates = <String>[];

  @override
  WriteBatch batch() => _Batch(super.batch(), this);
}

class _Batch implements WriteBatch {
  new(this._inner, this._firestore);

  final WriteBatch _inner;
  final _RefusingUpdates _firestore;
  bool _hasUpdate = false;

  @override
  Future<void> commit() async {
    if (_hasUpdate && _firestore.holds) {
      await _firestore.gate!.future;
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    await _inner.commit();
  }

  @override
  void delete(DocumentReference<Object?> document) => _inner.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    _firestore.creates.add(document.path);
    _inner.set(document, data, options);
  }

  @override
  void update<T>(DocumentReference<T> document, T data) {
    _hasUpdate = true;
    _inner.update(document, data);
  }
}

void main() {
  late KochmodusHarness harness;
  late _RefusingUpdates firestore;
  late CookRunRepository repository;
  late StreamController<List<CookRun>> runStream;

  setUp(() async {
    harness = await KochmodusHarness.open();
    firestore = _RefusingUpdates();
    repository = CookRunRepository(
      scope: (
        householdId: 'h1',
        firestore: firestore,
        cipher: harness.cook.cipher,
      ),
    );
    await repository.create(buildCookRun());
    await repository.pending;
    runStream = StreamController<List<CookRun>>.broadcast();
    addTearDown(runStream.close);
    final stored = (await repository.load(_runId))!;
    harness
      ..runsOverride = repository
      ..shownRunStream = (() async* {
        yield [stored];
        yield* runStream.stream;
      })();
  });

  Future<Object?> storedGeneration() async =>
      (await firestore.doc(_path).get()).data()?['generation'];

  for (final refusalFirst in [true, false]) {
    final order = refusalFirst
        ? 'before the stored run is emitted again'
        : 'after the stored run is emitted again';

    test('R1: a refused change $order keeps the stored run shown and '
        'saved', () async {
      final controller = await harness.openPage(_recipe);
      final generation = await storedGeneration();
      firestore
        ..holds = true
        ..gate = Completer<void>();
      expect(await controller.setGuide(on: true), isTrue);
      final stored = (await repository.load(_runId))!;

      Future<void> refuse() async {
        firestore.gate!.complete();
        await harness.settle();
        // Also between the refusal and the next emission of the stream.
        expect(harness.view(_recipe)!.saved, isTrue);
      }

      Future<void> emitStoredAgain() async {
        runStream.add([stored]);
        await harness.settle();
      }

      if (refusalFirst) {
        await refuse();
        await emitStoredAgain();
      } else {
        await emitStoredAgain();
        await refuse();
      }

      final view = harness.view(_recipe)!;
      expect(view.saved, isTrue);
      expect(view.ended, isFalse);
      expect(await storedGeneration(), generation);
    });

    test('R1: after a refused change $order the next edit is a change of '
        'the stored run, not a create', () async {
      final controller = await harness.openPage(_recipe);
      final generation = await storedGeneration();
      firestore
        ..holds = true
        ..gate = Completer<void>();
      expect(await controller.setGuide(on: true), isTrue);
      final stored = (await repository.load(_runId))!;
      firestore.creates.clear();

      Future<void> refuse() async {
        firestore.gate!.complete();
        await harness.settle();
      }

      Future<void> emitStoredAgain() async {
        runStream.add([stored]);
        await harness.settle();
      }

      if (refusalFirst) {
        await refuse();
        await emitStoredAgain();
      } else {
        await emitStoredAgain();
        await refuse();
      }

      firestore.holds = false;
      expect(await controller.setToCookbook(on: true), isTrue);
      await harness.settle();

      expect(firestore.creates, isEmpty);
      expect(await storedGeneration(), generation);
      final after = (await repository.load(_runId))!;
      expect(after.toCookbook, isTrue);
      expect(harness.view(_recipe)!.saved, isTrue);
    });
  }
}
