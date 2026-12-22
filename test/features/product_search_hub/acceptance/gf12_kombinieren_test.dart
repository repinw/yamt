// GF12, K14: "Kombinieren" asks the search server for plain foods eaten first,
// through the real route, as the Vorrat selection opens it. The open line of
// a meal asks raw first (gf12_open_line_test.dart); the two stay apart.
//
// The page is opened the way the app opens it: the real route table, called
// by `PreparedMealPendingFoodFlow.fill`, the flow behind an open line.
import 'dart:async';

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
import 'package:yamt/features/inventory/presentation/'
    'inventory_selection_catalog_flow.dart';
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
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => Scaffold(
            body: TextButton(
              key: const Key('open_line'),
              onPressed: () => unawaited(
                InventorySelectionCatalogFlow.search(
                  context: context,
                  ref: ref,
                  query: '',
                ),
              ),
              child: const Text('open'),
            ),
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
  searchTest('GF12/K14: Kombinieren asks eaten first and shows Reis, gekocht '
      'before Reis, roh', (tester) async {
    final off = await _openLine(tester);
    await typeSearch(tester, 'Reis');

    expect(off.askedOrders, isNotEmpty);
    expect(off.askedOrders.toSet(), {GenericFoodOrder.eaten});
    expect(rowOrder(tester, ['Reis, roh', 'Reis, gekocht']), [
      'Reis, gekocht',
      'Reis, roh',
    ]);
  });
}
