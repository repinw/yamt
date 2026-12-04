import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/sealed_collection.dart';

import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

const _path = 'households/h1/cook_runs/recipe-t1';

// R3 (Dart side): a cooking stored without a generation keeps none, so its
// change must carry no `generation` key at all (not a null value): the rules
// refuse any generation on a change of such a cooking.
void main() {
  test('R3: a change of a cooking stored without a generation sends no '
      'generation key', () async {
    final household = await openRecordingHousehold();
    final reference = household.firestore
        .collection('households')
        .doc('h1')
        .collection('cook_runs');
    final run = buildCookRun();
    await reference
        .doc(run.id)
        .set(
          await SealedCollection(
            reference,
            cipher: household.cipher,
          ).seal(run.id, run.toJson()),
        );

    await household.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 6),
    );
    await household.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(portions: 7),
    );
    await household.runs.pending;

    final sent = household.firestore.updatesOf(_path);
    expect(sent, hasLength(2));
    for (final data in sent) {
      expect(data.containsKey('generation'), isFalse);
    }
    final stored = (await household.firestore.doc(_path).get()).data()!;
    expect(stored.containsKey('generation'), isFalse);
  });
}
