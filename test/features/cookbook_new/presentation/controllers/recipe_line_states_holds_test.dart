import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_line_states.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../kochmodus/kochmodus_fixtures.dart';
import '../../../recipes/cook_run_fixtures.dart';

// P28 (user 2026-12-26, "abziehen"): the recipe page shows what is left of a
// jar for this cooking. Another cooking whose "nicht gewogen" line took the
// same jar holds only what the firm takes leave of it.

InventoryItem _jar() => InventoryItem.create(
  id: 'jar',
  name: 'Paprikapulver',
  entryDate: DateTime.utc(2026, 10, 9),
  storeName: 'Store',
  quantity: 1,
  initialAmount: 100,
  currentAmount: 100,
  amountUnit: InventoryAmountUnit.gram,
);

void main() {
  test('the 96 g are there (not short) while another cooking has a '
      '"nicht gewogen" '
      'line of 6 g on it', () async {
    final mine = buildCookRun(
      lines: [
        textLine(
          'line-0',
          '96 g Paprikapulver',
          settlement: assigned({'jar': 96}),
        ),
      ],
    );
    final other = buildCookRun(
      id: 'recipe-t2',
      recipeId: 't2',
      lines: [
        textLine('a', '6 g Paprikapulver', settlement: assigned({'jar': 6})),
      ],
    ).withEstimateNotWeighed('a');
    final container = ProviderContainer(
      overrides: [
        cookRunsProvider.overrideWith((ref) => Stream.value([mine, other])),
        cookRunReservationsProvider.overrideWith(
          (ref) => Stream.value(reservationsOf([mine, other])),
        ),
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems(Stream.value([_jar()])),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(recipeLineStatesProvider('t1'), (_, _) {})
      ..listen(inventoryItemsProvider, (_, _) {})
      ..listen(cookRunReservationsProvider, (_, _) {});
    await container.read(recipeCookRunProvider('t1').future);
    await container.read(inventoryItemsProvider.future);
    await container.read(cookRunReservationsProvider.future);
    await pumpEventQueue();

    final states = container.read(recipeLineStatesProvider('t1'));

    final line = states!['line-0']! as RecipeLineAssigned;
    // The cooking needs 96 g and the jar has 100 g: it is not short.
    expect(line.stock?.amount, greaterThanOrEqualTo(96));
    expect(line.stock?.unit, InventoryAmountUnit.gram);
  });

  test('the same cooking, one jar of 10 g: line A (6 g) shows 10 g left while '
      'line B of the same cooking is "nicht gewogen", not 4 g', () async {
    final run = buildCookRun(
      lines: [
        textLine(
          'line-0',
          '6 g Paprikapulver',
          settlement: assigned({'jar': 6}),
        ),
        textLine(
          'line-1',
          '6 g Paprikapulver',
          settlement: assigned({'jar': 6}),
        ),
      ],
    ).withEstimateNotWeighed('line-1');
    final jar = InventoryItem.create(
      id: 'jar',
      name: 'Paprikapulver',
      entryDate: DateTime.utc(2026, 10, 9),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 10,
      currentAmount: 10,
      amountUnit: InventoryAmountUnit.gram,
    );
    final container = ProviderContainer(
      overrides: [
        cookRunsProvider.overrideWith((ref) => Stream.value([run])),
        cookRunReservationsProvider.overrideWith(
          (ref) => Stream.value(reservationsOf([run])),
        ),
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems(Stream.value([jar])),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(recipeLineStatesProvider('t1'), (_, _) {})
      ..listen(inventoryItemsProvider, (_, _) {})
      ..listen(cookRunReservationsProvider, (_, _) {});
    await container.read(recipeCookRunProvider('t1').future);
    await container.read(inventoryItemsProvider.future);
    await container.read(cookRunReservationsProvider.future);
    await pumpEventQueue();

    final states = container.read(recipeLineStatesProvider('t1'));

    final line = states!['line-0']! as RecipeLineAssigned;
    expect(line.stock?.amount, 10);
  });
}
