// GF12, K14: the search that fills an open line of a meal (the eat page of a
// meal, "Zeile füllen") asks the search server for plain foods raw first,
// like the Vorrat. "Kombinieren" asks eaten first (gf12_gf13).
//
// The page is opened the way the app opens it: the real route table, called
// by `PreparedMealPendingFoodFlow.fill`, the flow behind an open line.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_food_source.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_pending_food_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_voice_search_service.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

final _routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: TextButton(
            key: const Key('open_line'),
            onPressed: () => PreparedMealPendingFoodFlow.fill(
              context: context,
              source: PreparedMealFoodSource.search,
              onFill: (item, amount) async => true,
            ),
            child: const Text('open'),
          ),
        ),
      ),
      // The real routes of the app, without its start route.
      ...buildAppRoutes(ref).skip(1),
    ],
  ),
);

Future<FakeOffProductSearchRepository> _openLine(WidgetTester tester) async {
  final off = await serverWith(
    eaten: [serverReisGekocht, serverReisRoh],
    raw: [serverReisRoh, serverReisGekocht],
    perWord: true,
  );
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = const Size(411 * 3, 900 * 3);
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
      deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
      globalFoodItemRepositoryProvider.overrideWithValue(
        FakeGlobalFoodItemRepository(),
      ),
      offProductSearchRepositoryProvider.overrideWithValue(off),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      inventoryItemRepositoryProvider.overrideWithValue(FakeSearchVorrat([])),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: container.read(_routerProvider),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open_line')));
  await tester.pumpAndSettle();
  return off;
}

void main() {
  searchTest('GF12/K14: the search of an open line of a meal asks raw first '
      'and shows Reis, roh before Reis, gekocht', (tester) async {
    final off = await _openLine(tester);
    await typeSearch(tester, 'Reis');

    expect(off.askedOrders, isNotEmpty);
    expect(off.askedOrders.toSet(), {GenericFoodOrder.raw});
    expect(rowOrder(tester, ['Reis, roh', 'Reis, gekocht']), [
      'Reis, roh',
      'Reis, gekocht',
    ]);
  });
}
