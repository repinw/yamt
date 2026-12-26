// R1: the state of each row of a running cooking is found by the id of the
// cooking's line, so a Fassung with fewer or more lines than the Original
// never shows a state on the wrong row; a swapped line knows its new food.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import 'shown_harness.dart';

void main() {
  final kohl = vorratItem('i-kohl', kcal: 50, protein: 2, carbs: 5, fat: 1);

  Future<Map<String, RecipeLineState>?> statesOf(CookRun? run) async {
    final app = await ShownApp.open(runs: [?run], items: [kohl]);
    final container = app.container;
    final subscription = container.listen(
      recipeLineStatesProvider(recipeId),
      (_, _) {},
    );
    try {
      await container.read(recipeCookRunProvider(recipeId).future);
      await container.read(inventoryItemsProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return subscription.read();
    } finally {
      subscription.close();
    }
  }

  test('R1: without a cooking there are no states', () async {
    expect(await statesOf(null), isNull);
  });

  test('R1: the states of the Original cooking are keyed by line id', () async {
    final states = await statesOf(
      runOf(
        originalLines,
        settle: {
          1: takes('i-kohl', 800),
          2: const LineShopping(),
          4: const LineIgnored(),
        },
      ),
    );
    expect(states!.keys, [for (var i = 0; i < 5; i++) 'line-$i']);
    expect(states['line-0'], isA<RecipeLineOpen>());
    expect(states['line-1'], isA<RecipeLineAssigned>());
    expect(states['line-2'], isA<RecipeLineShopping>());
    expect(states['line-3'], isA<RecipeLineOpen>());
    expect(states['line-4'], isA<RecipeLineIgnored>());
    for (final (i, text) in originalLines.indexed) {
      expect(states['line-$i']!.text, text);
    }
  });

  test('R1: a Fassung with fewer lines: each state is on its own line and '
      'there is none for the line it lacks', () async {
    final states = await statesOf(
      runOf(
        hackLines,
        versionId: 'v-hack',
        steps: hackSteps,
        settle: {
          0: const LineIgnored(),
          1: takes('i-kohl', 800),
          2: const LineShopping(),
        },
      ),
    );
    expect(states!.keys, ['line-0', 'line-1', 'line-2', 'line-3']);
    expect(states['line-0'], isA<RecipeLineIgnored>());
    expect(states['line-0']!.text, '500 g Hähnchenhack');
    expect(states['line-1'], isA<RecipeLineAssigned>());
    expect(states['line-1']!.text, '800 g Spitzkohl');
    expect(states['line-2'], isA<RecipeLineShopping>());
    expect(states['line-2']!.text, '200 g Möhren');
    expect(states['line-3'], isA<RecipeLineOpen>());
    expect(states['line-3']!.text, '1 Zwiebel');
  });

  test('R1: a Fassung with more lines: its added line has a state of its '
      'own and shifts no other', () async {
    final states = await statesOf(
      runOf(
        reisLines,
        versionId: 'v-reis',
        basePortions: 6,
        settle: {0: takes('i-kohl', 100), 2: const LineShopping()},
      ),
    );
    expect(states!.keys, [for (var i = 0; i < 6; i++) 'line-$i']);
    expect(states['line-0'], isA<RecipeLineAssigned>());
    expect(states['line-0']!.text, '100 g Reis');
    expect(states['line-1'], isA<RecipeLineOpen>());
    expect(states['line-1']!.text, '500 g Rinderhack');
    expect(states['line-2'], isA<RecipeLineShopping>());
    expect(states['line-2']!.text, '800 g Spitzkohl');
    expect(states['line-5'], isA<RecipeLineOpen>());
    expect(states['line-5']!.text, '1 TL Kümmel');
  });

  test('R1: a line the cooking added stays out', () async {
    final states = await statesOf(
      runOf(originalLines, extra: [addedLine('line-added-1', '1 Ei')]),
    );
    expect(states!.keys, [for (var i = 0; i < 5; i++) 'line-$i']);
  });

  test('R1: a swapped line knows its new food, in every state, and no other '
      'line does', () async {
    final states = await statesOf(
      runOf(
        originalLines,
        settle: {
          1: takes('i-kohl', 800),
          2: const LineShopping(),
          3: const LineIgnored(),
        },
        swaps: {0: 'Hähnchenhack', 1: 'Chinakohl', 2: 'Süßkartoffeln'},
      ),
    );
    expect(states!['line-0']!.swappedTo, 'Hähnchenhack');
    expect(states['line-1']!.swappedTo, 'Chinakohl');
    expect(states['line-2']!.swappedTo, 'Süßkartoffeln');
    expect(states['line-3']!.swappedTo, isNull);
    expect(states['line-4']!.swappedTo, isNull);
    // The line keeps its own text; "statt Kartoffeln" needs it.
    expect(states['line-0']!.text, '500 g Rinderhack');
  });

  test('R1: a cooking stored by app 3.11.1 has no swapped line', () async {
    final stored = CookRun.fromJson(runOf(originalLines).toJson());
    final states = await statesOf(stored);
    for (final state in states!.values) {
      expect(state.swappedTo, isNull);
    }
  });
}
