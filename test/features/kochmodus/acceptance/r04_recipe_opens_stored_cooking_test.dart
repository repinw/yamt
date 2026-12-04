import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../presentation/controllers/kochmodus_controller_harness.dart';
import 'acceptance_harness.dart';

// The harness cookbook has the recipe "t1", the one this file cooks.
const _target = KochmodusTarget.recipe(recipeId: 't1');

void main() {
  late KochmodusHarness harness;

  setUp(() async => harness = await KochmodusHarness.open());

  Future<int> storedCount() async =>
      (await harness.cook.runs.watchAll().first).length;

  test('R4: no stored cooking opens a new draft with the id '
      'recipe-<recipe id>', () async {
    await harness.openPage(_target);

    final view = harness.view(_target)!;
    expect(view.saved, isFalse);
    expect(view.run.id, 'recipe-t1');
    expect(await storedCount(), 0);
  });

  test('R4: a stored cooking of the recipe with a generation opens, with '
      'what was filled in', () async {
    await seedRun(harness.cook, buildCookRun(portions: 6), generation: 'g1');

    await harness.openPage(_target);

    final view = harness.view(_target)!;
    expect(view.saved, isTrue);
    expect(view.run.id, 'recipe-t1');
    expect(view.run.portions, 6);
    expect(await storedCount(), 1);
  });

  test('R4: a stored cooking of the recipe without a generation (older app '
      'version) opens, with what was filled in', () async {
    await seedRun(harness.cook, buildCookRun(portions: 6));

    await harness.openPage(_target);

    final view = harness.view(_target)!;
    expect(view.saved, isTrue);
    expect(view.run.id, 'recipe-t1');
    expect(view.run.portions, 6);
    expect(await storedCount(), 1);
  });

  test('R4: a stored cooking of another recipe only opens a new draft with '
      'the id recipe-<recipe id>', () async {
    await seedRun(
      harness.cook,
      buildCookRun(id: 'recipe-chili', recipeId: 'chili', portions: 6),
      generation: 'g1',
    );

    await harness.openPage(_target);

    final view = harness.view(_target)!;
    expect(view.saved, isFalse);
    expect(view.run.recipeId, 't1');
    expect(view.run.id, 'recipe-t1');
    expect(await storedCount(), 1);
  });
}
