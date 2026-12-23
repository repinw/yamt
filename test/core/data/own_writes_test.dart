import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/own_writes.dart';

void main() {
  late OwnWrites<String> writes;
  // Each stored document is its own instance, as every seal is unique.
  Map<String, dynamic> doc(String name) => {'payload': name};

  setUp(() => writes = OwnWrites<String>());

  test('knows nothing of an id that was never written', () {
    expect(writes.notAppliedYet('x', null), isNull);
    expect(writes.notAppliedYet('x', doc('a')), isNull);
  });

  group('create', () {
    test('a read of no document ran before the create landed', () {
      final sealed = doc('one');
      writes.create('x', sealed, 'one');

      final write = writes.notAppliedYet('x', null);

      expect(write!.value, 'one');
      expect(write.sealed, same(sealed));
    });

    test('a read that shows a document says it landed: no document is gone '
        'from then on', () {
      writes
        ..create('x', doc('one'), 'one')
        ..notAppliedYet('x', doc('one'));

      expect(writes.notAppliedYet('x', null), isNull);
    });

    test('landed with the document of the create ends the wait', () {
      final sealed = doc('one');
      writes
        ..create('x', sealed, 'one')
        ..landed('x', sealed);

      expect(writes.notAppliedYet('x', null), isNull);
    });

    test('landed with another document does nothing', () {
      writes
        ..create('x', doc('one'), 'one')
        ..landed('x', doc('one'));

      expect(writes.notAppliedYet('x', null), isNotNull);
    });
  });

  group('update', () {
    test('a read that returns the replaced document ran before the write', () {
      final old = doc('old');
      writes.update(
        'x',
        overtaken: null,
        stored: old,
        sealed: doc('new'),
        value: 'new',
      );

      expect(writes.notAppliedYet('x', old)!.value, 'new');
    });

    test(
      'any other document wins: the write landed or another device wrote',
      () {
        writes.update(
          'x',
          overtaken: null,
          stored: doc('old'),
          sealed: doc('new'),
          value: 'new',
        );

        expect(writes.notAppliedYet('x', doc('new')), isNull);
        expect(writes.notAppliedYet('x', doc('foreign')), isNull);
      },
    );

    test('a read of no document after an update is no overtaken read', () {
      writes.update(
        'x',
        overtaken: null,
        stored: doc('old'),
        sealed: doc('new'),
        value: 'new',
      );

      expect(writes.notAppliedYet('x', null), isNull);
    });

    test('an update built on an overtaken write keeps both replaced '
        'documents', () {
      final old = doc('old');
      final first = doc('first');
      writes.update(
        'x',
        overtaken: null,
        stored: old,
        sealed: first,
        value: 'first',
      );
      final overtaken = writes.notAppliedYet('x', old);
      writes.update(
        'x',
        overtaken: overtaken,
        stored: old,
        sealed: doc('second'),
        value: 'second',
      );

      expect(writes.notAppliedYet('x', old)!.value, 'second');
      expect(writes.notAppliedYet('x', first)!.value, 'second');
      expect(writes.notAppliedYet('x', doc('third')), isNull);
    });

    test('an update after a create keeps waiting for the create', () {
      writes.create('x', doc('one'), 'one');

      writes.update(
        'x',
        overtaken: writes.notAppliedYet('x', null),
        stored: null,
        sealed: doc('two'),
        value: 'two',
      );

      expect(writes.notAppliedYet('x', null)!.value, 'two');
    });
  });

  test('remove forgets the writes of the id and no other', () {
    final old = doc('old');
    writes
      ..update('x', overtaken: null, stored: old, sealed: doc('n'), value: 'n')
      ..create('y', doc('y'), 'y')
      ..remove('x');

    expect(writes.notAppliedYet('x', old), isNull);
    expect(writes.notAppliedYet('y', null)!.value, 'y');
  });
}
