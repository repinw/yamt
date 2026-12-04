import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

void main() {
  group('recipeIdIn', () {
    final runs = [
      buildCookRun(),
      buildCookRun(id: 'recipe-t2', recipeId: 't2'),
    ];

    test('of a recipe target is the recipe itself, whatever the runs', () {
      expect(
        const KochmodusTarget.recipe(recipeId: 't9').recipeIdIn(runs),
        't9',
      );
      expect(
        const KochmodusTarget.recipe(recipeId: 't9').recipeIdIn(const []),
        't9',
      );
    });

    test('of a run target is the recipe of that run', () {
      expect(const KochmodusTarget.run('recipe-t2').recipeIdIn(runs), 't2');
    });

    test('of a run target whose run is not there is null', () {
      expect(const KochmodusTarget.run('recipe-t3').recipeIdIn(runs), isNull);
      expect(
        const KochmodusTarget.run('recipe-t1').recipeIdIn(const []),
        isNull,
      );
    });

    test('of free cooking is null, also when its run is there', () {
      final free = freeRun(const []);

      expect(KochmodusTarget.free(free.id).recipeIdIn([free]), isNull);
      expect(const KochmodusTarget.free('free-x').recipeIdIn(runs), isNull);
    });
  });
}
