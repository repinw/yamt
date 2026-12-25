import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

import 'version_cooking_harness.dart';

// F22: while the Fassung loads, the page waits like for the recipe; it never
// shows the Original's lines first.
const _hack = KochmodusTarget.recipe(
  recipeId: versionCookingRecipeId,
  versionId: 'v-hack',
);

void main() {
  test('F22: while the Fassung loads the page is loading and never shows the '
      'Original', () async {
    final household = await VersionCookingHarness.open(held: true);
    await household.save(cookVersion(id: 'v-hack'));
    final provider = kochmodusControllerProvider(_hack);
    household.container.listen(
      provider,
      (_, next) => household.states.add(next),
    );

    final opened = household.container.read(provider.future);
    await pumpEventQueue();

    expect(household.container.read(provider), isA<AsyncLoading<Object?>>());
    expect(household.states.where((state) => state.hasValue), isEmpty);

    household.release();
    await opened;

    final run = household.view(_hack)!.run;
    expect(run.lines.map((line) => line.text), [
      '500 g Hähnchenhack',
      '200 g Reis',
    ]);
    expect(run.versionId, 'v-hack');
    for (final state in household.states.where((state) => state.hasValue)) {
      expect(state.requireValue!.run.versionId, 'v-hack');
    }
  });
}
