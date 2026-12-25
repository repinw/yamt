import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_line_states.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../recipes/cook_run_fixtures.dart';
import '../../../recipes/cook_run_version_fixtures.dart';

Future<Map<String, RecipeLineState>?> _states(CookRun run) async {
  final container = ProviderContainer(
    overrides: [
      cookRunsProvider.overrideWith((ref) => Stream.value([run])),
      inventoryItemsProvider.overrideWith(
        () => FakeInventoryItems(Stream.value(const [])),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(recipeLineStatesProvider('t1'), (_, _) {})
    ..listen(inventoryItemsProvider, (_, _) {});
  await container.read(recipeCookRunProvider('t1').future);
  await container.read(inventoryItemsProvider.future);
  final states = container.read(recipeLineStatesProvider('t1'));
  return states;
}

bool _notCounted(Map<String, RecipeLineState>? states, int index) =>
    (states!['line-$index']! as RecipeLineIgnored).notCounted;

CookRun _run({Set<String>? notWeighed}) {
  final run = buildCookRun(
    lines: [
      textLine('line-0', 'Salz', settlement: const LineIgnored()),
      textLine('line-1', '2 TL Paprikapulver', settlement: const LineIgnored()),
    ],
  );
  return notWeighed == null ? run : cookRunWith(run, notWeighed: notWeighed);
}

// P31, P28 on the recipe page: "nicht gewogen" (kochmodus P43; was "zählt
// nicht mit") is what the run holds in
// `notWeighed`; "weggelassen" is any other left-out line.
void main() {
  test(
    'P31: a "weggelassen" Salz reads as left out, not as not counted',
    () async {
      final states = await _states(_run(notWeighed: {'line-1'}));

      expect(_notCounted(states, 0), isFalse);
    },
  );

  test('P28: a "Nicht wiegen" Paprikapulver reads as not counted', () async {
    final states = await _states(_run(notWeighed: {'line-1'}));

    expect(_notCounted(states, 1), isTrue);
  });

  test('P31: a run without the field goes by the text, as today', () async {
    final states = await _states(_run());

    expect(_notCounted(states, 0), isTrue);
    expect(_notCounted(states, 1), isFalse);
  });
}
