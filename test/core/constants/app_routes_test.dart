import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';

void main() {
  test('the Vorrat path opens the page of a meal by its id', () {
    final uri = Uri.parse(AppRoutes.homeInventoryMealPath('a b/1'));

    expect(uri.path, AppRoutes.homeInventory);
    expect(uri.queryParameters, {AppRoutes.homeInventoryMealParam: 'a b/1'});
  });

  group('homeCookPath', () {
    test('asks the recipe line at the index first', () {
      expect(
        AppRoutes.homeCookPath('t1', line: 2),
        '/home/cook/t1?${AppRoutes.homeCookLineParam}=2',
      );
    });

    test('line 0 is a line, not no line', () {
      expect(
        AppRoutes.homeCookPath('t1', line: 0),
        '/home/cook/t1?${AppRoutes.homeCookLineParam}=0',
      );
    });

    test('carries the portions and the line together', () {
      final uri = Uri.parse(AppRoutes.homeCookPath('t1', portions: 3, line: 1));

      expect(uri.path, '/home/cook/t1');
      expect(uri.queryParameters, {
        AppRoutes.homeCookPortionsParam: '3',
        AppRoutes.homeCookLineParam: '1',
      });
    });

    test('has no query without portions and line', () {
      expect(AppRoutes.homeCookPath('t1'), '/home/cook/t1');
    });
  });

  group('homeCookRecipePath', () {
    test('opens the running cook run of the recipe', () {
      expect(
        AppRoutes.homeCookRecipePath('t1', runId: 'recipe-t1', portions: 3),
        AppRoutes.homeCookRunPath('recipe-t1'),
      );
    });

    test('starts a new cooking with the portions when no run exists', () {
      expect(
        AppRoutes.homeCookRecipePath('t1', runId: null, portions: 3),
        AppRoutes.homeCookPath('t1', portions: 3),
      );
      expect(AppRoutes.homeCookRecipePath('t1', runId: null), '/home/cook/t1');
    });
  });
}
