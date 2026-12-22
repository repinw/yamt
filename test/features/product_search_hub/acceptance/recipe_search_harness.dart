// Harness of the acceptance tests of the search for a recipe line (K44): the
// real recipe search page over the fake search server, so that typed plain
// foods and brand hits come from the data layer. The popped result is
// recorded as in `recipe_plain_food_harness.dart`.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../support/fake_product_search_sources.dart';
import 'recipe_plain_food_harness.dart';

const _openKey = ValueKey<String>('open');

/// Opens the search for the recipe line of [args] in German on a phone, over
/// the search server [off] and the Vorrat [stock]. The plain-food lookup of
/// "Egal, irgendeins" knows nothing and the AI fails, so any request to
/// either shows in the returned run.
Future<PickRun> openRecipeSearch(
  WidgetTester tester, {
  required ProductSearchHubRouteArgs args,
  required FakeOffProductSearchRepository off,
  List<InventoryItem> stock = const [],
}) async {
  final run = PickRun()
    ..foods = FakeGenericFoods(const ServerWord.knowsNothing())
    ..estimates = FakeEstimates(null);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(800, 1600);
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: TextButton(
            key: _openKey,
            onPressed: () async {
              final result = await context.push<Object?>(
                AppRoutes.homeProductSearchHub,
              );
              run
                ..popped = result
                ..closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.homeProductSearchHub,
        builder: (context, state) => ProductSearchHubPage(args: args),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
        deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
        globalFoodItemRepositoryProvider.overrideWithValue(
          FakeGlobalFoodItemRepository(),
        ),
        offProductSearchRepositoryProvider.overrideWithValue(off),
        authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(stock),
        ),
        genericFoodRepositoryProvider.overrideWithValue(run.foods),
        foodEstimateRepositoryProvider.overrideWithValue(run.estimates),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.byKey(_openKey));
  await tester.pumpAndSettle();
  return run;
}
