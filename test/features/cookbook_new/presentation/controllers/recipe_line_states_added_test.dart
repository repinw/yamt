import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_line_states.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../kochmodus/kochmodus_fixtures.dart';
import '../../../recipes/cook_run_fixtures.dart';

// F16: the lines a cooking added itself, and the own amount of a recipe line.
ProviderContainer _open(CookRun? run) {
  final container = ProviderContainer(
    overrides: [
      cookRunsProvider.overrideWith((ref) => Stream.value([?run])),
      inventoryItemsProvider.overrideWith(
        () => FakeInventoryItems(Stream.value(const [])),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(recipeLineStatesProvider('t1'), (_, _) {})
    ..listen(recipeAddedLineStatesProvider('t1'), (_, _) {})
    ..listen(inventoryItemsProvider, (_, _) {});
  return container;
}

Future<List<RecipeLineState>> _added(CookRun? run) async {
  final container = _open(run);
  await container.read(recipeCookRunProvider('t1').future);
  await container.read(inventoryItemsProvider.future);
  return container.read(recipeAddedLineStatesProvider('t1')).values.toList();
}

Future<Map<String, RecipeLineState>?> _states(CookRun run) async {
  final container = _open(run);
  await container.read(recipeCookRunProvider('t1').future);
  await container.read(inventoryItemsProvider.future);
  return await container.read(recipeLineStatesProvider('t1'));
}

CookRunLine _addedLine(String id, String text, [LineSettlement? s]) => textLine(
  id,
  text,
  origin: CookLineOrigin.added,
  settlement: s ?? const LineOpen(),
);

void main() {
  test('without a cooking there are no added lines', () async {
    expect(await _added(null), isEmpty);
  });

  test('the added lines come in their order, open, and the recipe lines are '
      'not among them', () async {
    final states = await _added(
      buildCookRun(
        lines: [
          textLine('line-0', '500 g Hack'),
          _addedLine('a1', '50 g Sahne'),
          _addedLine('a2', '1 Zwiebel', const LineIgnored()),
        ],
      ),
    );

    expect(states.map((state) => state.text), ['50 g Sahne', '1 Zwiebel']);
    expect(states[0], isA<RecipeLineOpen>());
    expect(states[1], isA<RecipeLineIgnored>());
  });

  test(
    'the rest of a line on the shopping list is not an added line',
    () async {
      final states = await _added(
        buildCookRun(
          lines: [
            textLine('line-0', '500 g Hack'),
            _addedLine(
              cookRestLineId('line-0'),
              '100 g Hack',
              const LineShopping(),
            ),
          ],
        ),
      );

      expect(states, isEmpty);
    },
  );

  test('an added line is no entry of the recipe lines by id', () async {
    final states = await _states(
      buildCookRun(
        lines: [
          textLine('line-0', '500 g Hack'),
          _addedLine('a1', '50 g Sahne'),
        ],
      ),
    );

    expect(states!.keys, ['line-0']);
  });

  test('an own amount shows on an open line and on a left-out one, for the '
      'portions of the run', () async {
    final states = await _states(
      buildCookRun(
        portions: 6,
        lines: [
          textLine('line-0', '500 g Hack', amount: 400),
          textLine(
            'line-1',
            '1 TL Kümmel',
            amount: 2,
            settlement: const LineIgnored(),
          ),
        ],
      ),
    );

    // Set for 4 portions, shown for 6.
    expect(states!['line-0']!.own, (amount: 600, unit: null));
    expect(states['line-1']!.own, (amount: 3, unit: null));
  });

  test('a line without an own amount has none', () async {
    final states = await _states(
      buildCookRun(lines: [textLine('line-0', '500 g Hack')]),
    );

    expect(states!['line-0']!.own, isNull);
  });
}
