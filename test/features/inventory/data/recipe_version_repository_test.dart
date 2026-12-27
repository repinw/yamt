import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';

import '../../../helpers/failing_firestore.dart';
import '../../cookbook_new/acceptance/version_harness.dart';

RecipeVersion _v(String id, {String name = 'Mit Hähnchenhack'}) =>
    versionOf(originalRecipe(), id: id, name: name);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late VersionStore store;
  late RecipeVersionRepository repo;

  setUp(() async {
    store = await VersionStore.open();
    repo = RecipeVersionRepository(scope: store.scope);
  });

  test('F10: a saved version reads back the same, one encrypted document '
      'with only a payload', () async {
    final version = _v('v1');

    await repo.save(version);
    await _settle();

    expect(await repo.readAll(), [version]);
    final raw = (await store.collection.doc('v1').get()).data()!;
    expect(raw.keys, ['payload']);
    expect(raw.toString(), isNot(contains('Hähnchenhack')));
  });

  test('F10: a save of the same id replaces the version', () async {
    await repo.save(_v('v1'));
    await repo.save(_v('v1', name: 'Hähnchen-Pfanne'));
    await _settle();

    expect((await repo.readAll()).single.name, 'Hähnchen-Pfanne');
  });

  test('F10: watchAll shows every version and follows later saves', () async {
    await repo.save(_v('v1'));
    await _settle();
    final seen = StreamIterator(repo.watchAll());

    expect(await seen.moveNext(), isTrue);
    expect(seen.current.map((v) => v.id), ['v1']);
    await repo.save(_v('v2', name: 'Fassung 2'));
    expect(await seen.moveNext(), isTrue);
    expect(seen.current.map((v) => v.id), unorderedEquals(['v1', 'v2']));
    await seen.cancel();
  });

  group('change', () {
    test('F10: applies the change to the stored version', () async {
      await repo.save(_v('v1'));

      await repo.change('v1', (v) => _v('v1', name: 'Hähnchen-Pfanne'));
      await _settle();

      expect((await repo.readAll()).single.name, 'Hähnchen-Pfanne');
    });

    test(
      'F10: a change that gives nothing leaves the version as it is',
      () async {
        await repo.save(_v('v1'));
        await _settle();
        final before = await store.raw();

        await repo.change('v1', (v) => null);
        await _settle();

        expect(await store.raw(), before);
      },
    );

    test(
      'F19: never brings back a version that another member deleted',
      () async {
        await repo.save(_v('v1'));
        await _settle();
        await store.collection.doc('v1').delete();

        await repo
            .change('v1', (v) => _v('v1', name: 'Zurück'))
            .then<void>((_) {}, onError: (Object _) {});
        await _settle();

        expect(await store.raw(), isEmpty);
        expect(await repo.readAll(), isEmpty);
      },
    );

    test(
      'F19: a change of one version leaves the others as they are',
      () async {
        await repo.save(_v('v1'));
        await repo.save(_v('v2', name: 'Fassung 2'));
        await _settle();
        final other = (await store.raw())['v2'];

        await repo.change('v1', (v) => _v('v1', name: 'Neu'));
        await _settle();

        expect((await store.raw())['v2'], other);
      },
    );
  });

  group('delete', () {
    test('F13: deletes the versions of the ids and no other', () async {
      await repo.save(_v('v1'));
      await repo.save(_v('v2', name: 'Fassung 2'));
      await repo.save(_v('v3', name: 'Fassung 3'));
      await _settle();

      await repo.delete(['v1', 'v3', 'missing']);
      await _settle();

      expect((await repo.readAll()).map((v) => v.id), ['v2']);
    });
  });

  group('one unreadable document', () {
    Future<void> seedBroken() async {
      await repo.save(_v('good'));
      await _settle();
      await store.collection.doc('junk').set({'payload': 'not sealed'});
      await store.collection.doc('plain').set({'name': 'no payload'});
    }

    test('F19: readAll skips it and shows the good one', () async {
      await seedBroken();

      expect((await repo.readAll()).map((v) => v.id), ['good']);
    });

    test('F19: watchAll skips it and shows the good one', () async {
      await seedBroken();

      expect((await repo.watchAll().first).map((v) => v.id), ['good']);
    });
  });

  test('F23: a denied watch gives an empty list, the Kochbuch works before '
      'the new rules are live', () async {
    final firestore = FailingFirestore();
    final repo = RecipeVersionRepository(
      scope: (await VersionStore.open(firestore)).scope,
    );
    await repo.save(_v('v1'));
    await _settle();
    firestore.failure = permissionDenied();

    expect(await repo.watchAll().first, isEmpty);
  });

  test('F20: a save, a change, and a delete finish offline, and the phone '
      'shows them at once', () async {
    final offline = await VersionStore.open(OfflineFirestore());
    final repo = RecipeVersionRepository(scope: offline.scope);
    const wait = Duration(seconds: 2);

    await repo.save(_v('v1')).timeout(wait);
    await repo.save(_v('v2', name: 'Fassung 2')).timeout(wait);
    await _settle();
    expect(
      (await repo.readAll()).map((v) => v.id),
      unorderedEquals(['v1', 'v2']),
    );

    await repo.change('v1', (v) => _v('v1', name: 'Neu')).timeout(wait);
    await _settle();
    expect((await repo.readAll()).firstWhere((v) => v.id == 'v1').name, 'Neu');

    await repo.delete(['v2']).timeout(wait);
    await _settle();
    expect((await repo.readAll()).map((v) => v.id), ['v1']);
  });

  test(
    'F20: a write the server rejects later is not thrown at the caller',
    () async {
      final rejecting = await VersionStore.open(RejectingFirestore());
      final repo = RecipeVersionRepository(scope: rejecting.scope);

      await repo.save(_v('v1'));
      await _settle();
      await repo.delete(['v1']);
      await _settle();
    },
  );

  test('F23: a denied read gives an empty list too', () async {
    final firestore = FailingFirestore();
    final repo = RecipeVersionRepository(
      scope: (await VersionStore.open(firestore)).scope,
    );
    await repo.save(_v('v1'));
    await _settle();
    firestore.failure = permissionDenied();

    expect(await repo.readAll(), isEmpty);
  });

  test('F20: a change right after a write that a read overtakes starts from '
      'that write', () async {
    final held = HoldingFirestore();
    final heldStore = await VersionStore.open(held);
    final repo = RecipeVersionRepository(scope: heldStore.scope);
    held.holds = true;
    await repo.save(_v('v1', name: 'Eins'));
    final seen = <String>[];

    await repo.change('v1', (v) {
      seen.add(v.name);
      return _v('v1', name: 'Zwei');
    });
    await _settle();

    expect(seen, ['Eins']);
    held.holds = false;
    await held.landAll();
    await _settle();
    expect((await repo.readAll()).single.name, 'Zwei');
  });

  test('F20: a load right after a save that a read overtakes shows the '
      'version', () async {
    final held = HoldingFirestore();
    final heldStore = await VersionStore.open(held);
    final repo = RecipeVersionRepository(scope: heldStore.scope);
    held.holds = true;

    await repo.save(_v('v1', name: 'Eins'));

    expect((await repo.load('v1'))!.name, 'Eins');
    held.holds = false;
    await held.landAll();
    expect((await repo.load('v1'))!.name, 'Eins');
  });

  test('F19: a version that another member deleted after the save landed '
      'does not come back through change', () async {
    final held = HoldingFirestore();
    final heldStore = await VersionStore.open(held);
    final repo = RecipeVersionRepository(scope: heldStore.scope);
    held.holds = true;
    await repo.save(_v('v1'));
    held.holds = false;
    await held.landAll();
    await heldStore.collection.doc('v1').delete();

    await repo
        .change('v1', (v) => _v('v1', name: 'Zurück'))
        .then<void>((_) {}, onError: (Object _) {});
    await _settle();

    expect(await heldStore.raw(), isEmpty);
    expect(await repo.readAll(), isEmpty);
    expect(await repo.load('v1'), isNull);
  });

  group('without a household', () {
    final signedOut = RecipeVersionRepository(scope: null);

    test('F23: reads are empty', () async {
      expect(await signedOut.readAll(), isEmpty);
      expect(await signedOut.watchAll().first, isEmpty);
    });

    test('F23: writes throw a StateError', () async {
      await expectLater(() => signedOut.save(_v('v1')), throwsStateError);
      await expectLater(
        () => signedOut.change('v1', (v) => v),
        throwsStateError,
      );
      await expectLater(() => signedOut.delete(['v1']), throwsStateError);
    });
  });

  test('F10: changes one after the other end with the last one', () async {
    await repo.save(_v('v1'));
    await repo.change('v1', (v) => _v('v1', name: 'Zwei'));
    await repo.change('v1', (v) => _v('v1', name: 'Drei'));
    await _settle();

    expect((await repo.readAll()).single.name, 'Drei');
  });
}
