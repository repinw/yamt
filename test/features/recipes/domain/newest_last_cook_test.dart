// F7: the newest last cooking of a recipe; records of the same time (a Fassung
// kept from a cooking) pick the same one in any order.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../cookbook_new/acceptance/f_last_time_harness.dart';
import '../../cookbook_new/acceptance/recipe_page_harness.dart' show recipeId;

void main() {
  String? picked(List<RecipeLastCook> records) =>
      newestLastCookPerRecipe(records)[recipeId]?.versionId;

  test('F7: the newest record wins', () {
    final older = lastCook(versionId: 'v-a', at: DateTime.utc(2026, 12, 20));

    expect(picked([older, lastCook(versionId: 'v-b')]), 'v-b');
    expect(picked([lastCook(versionId: 'v-b'), older]), 'v-b');
  });

  test('F7: a tie takes the Original, else "Wie letztes Mal", else the '
      'lowest id, whatever the order', () {
    final all = [
      lastCook(versionId: 'v-b'),
      lastCook(versionId: 'v-a'),
      sixCook(),
      lastCook(),
    ];

    expect(picked(all), isNull);
    expect(picked(all.reversed.toList()), isNull);
    expect(picked(all.sublist(0, 3)), lastCookId);
    expect(picked(all.sublist(0, 3).reversed.toList()), lastCookId);
    expect(picked(all.sublist(0, 2)), 'v-a');
    expect(picked(all.sublist(0, 2).reversed.toList()), 'v-a');
  });
}
