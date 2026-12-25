import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';

// #1028, F22: the path of "Vorbereiten" carries the id of the shown Fassung
// in the query parameter `version`; without one the paths are as before.
void main() {
  test('homeCookPath carries the Fassung in the query parameter version', () {
    final uri = Uri.parse(
      AppRoutes.homeCookPath('t1', portions: 3, line: 1, versionId: 'v-7'),
    );

    expect(uri.path, '/home/cook/t1');
    expect(uri.queryParameters, {
      AppRoutes.homeCookPortionsParam: '3',
      AppRoutes.homeCookLineParam: '1',
      'version': 'v-7',
    });
  });

  test('homeCookPath without a Fassung is as today', () {
    expect(AppRoutes.homeCookPath('t1'), '/home/cook/t1');
    expect(
      AppRoutes.homeCookPath('t1', portions: 3),
      '/home/cook/t1?${AppRoutes.homeCookPortionsParam}=3',
    );
  });

  test('homeCookRecipePath starts a new cooking with the Fassung', () {
    expect(
      Uri.parse(
        AppRoutes.homeCookRecipePath(
          't1',
          runId: null,
          portions: 3,
          versionId: 'v-7',
        ),
      ).queryParameters['version'],
      'v-7',
    );
  });

  test('homeCookRecipePath opens a running cooking as it is, whatever '
      'Fassung is shown', () {
    expect(
      AppRoutes.homeCookRecipePath(
        't1',
        runId: 'recipe-t1',
        portions: 3,
        versionId: 'v-7',
      ),
      AppRoutes.homeCookRunPath('recipe-t1'),
    );
  });

  test('homeCookRecipePath without a Fassung is as today', () {
    expect(
      AppRoutes.homeCookRecipePath('t1', runId: null, portions: 3),
      AppRoutes.homeCookPath('t1', portions: 3),
    );
  });
}
