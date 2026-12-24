import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_voice_search_service.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';

/// Records the routes that the page pushes on top of itself.
class PushedRoutes extends NavigatorObserver {
  /// The routes pushed so far, the first being the page itself.
  final pushed = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

/// Key of the button that opens the page in a pushed harness.
const openPageButtonKey = ValueKey<String>('open_search_page');

/// The shared key of the KI icon, wherever the app shows it. The builder
/// puts `ValueKey('ki_icon')` on the icon widget itself.
const kiIconKey = ValueKey<String>('ki_icon');

/// Icons that stand for a sparkle (Look rules, T9).
final List<IconData> sparkleIcons = <IconData>[
  Icons.auto_awesome,
  Icons.auto_awesome_rounded,
  Icons.auto_awesome_outlined,
  Icons.auto_awesome_sharp,
  Icons.auto_fix_high,
  Icons.auto_fix_high_rounded,
  Icons.auto_fix_normal_rounded,
  Icons.auto_fix_off_rounded,
  Icons.auto_awesome_mosaic_rounded,
  Icons.star_rounded,
];

/// Opens the real product search page with [args] in German on a 411 dp
/// phone, with only the data layer faked.
///
/// Without [catalog] and [off] the page gets a lookup that finds nothing.
/// With them the page runs the real search gateway, and only the two
/// sources are faked. [offline] sets the device offline.
Future<void> openSearchHub(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  FakeGlobalFoodItemRepository? catalog,
  FakeOffProductSearchRepository? off,
  bool offline = false,
  ThemeData? theme,
  List<InventoryItem> vorrat = const <InventoryItem>[],
  double width = 411,
  double textScale = 1,
  bool pushed = false,
  PushedRoutes? routes,
  FakeSearchVorrat? vorratRepo,
  List<Override> extraOverrides = const <Override>[],
  bool router = false,
  bool signedOut = true,
  ProductSearchHubBarcodeScan? scanBarcode,
  Locale locale = const Locale('de'),
}) async {
  final realSources = catalog != null || off != null;
  final page = ProductSearchHubPage(
    args: args,
    scanBarcode: scanBarcode ?? openProductSearchHubBarcodeScanner,
    lookupProducts: realSources
        ? null
        : ({required query, required limit, store, brand, weight}) async =>
              ProductSearchHubSearchLookupResult.success(const []),
  );
  tester.view.physicalSize = Size(width * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.textInput, (_) async => null);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
        deviceOfflineProvider.overrideWith((ref) => Stream.value(offline)),
        if (realSources) ...[
          globalFoodItemRepositoryProvider.overrideWithValue(
            catalog ?? FakeGlobalFoodItemRepository(),
          ),
          offProductSearchRepositoryProvider.overrideWithValue(
            off ?? FakeOffProductSearchRepository(),
          ),
          if (signedOut)
            authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
        ],
        inventoryItemRepositoryProvider.overrideWithValue(
          vorratRepo ?? FakeSearchVorrat(vorrat),
        ),
        ...extraOverrides,
      ],
      child: router
          ? MaterialApp.router(
              theme: theme,
              locale: locale,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: GoRouter(
                observers: [?routes],
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, _) => Scaffold(
                      body: TextButton(
                        key: openPageButtonKey,
                        onPressed: () => unawaited(context.push('/search')),
                        child: const Text('open'),
                      ),
                    ),
                  ),
                  GoRoute(path: '/search', builder: (_, _) => page),
                  // The AI page and the editor open over the search here.
                  GoRoute(
                    path: AppRoutes.productSearchChildFlow,
                    redirect: redirectInvalidManualProductSearchRoute,
                    pageBuilder: buildManualProductSearchRoutePage,
                  ),
                ],
              ),
            )
          : MaterialApp(
              theme: theme,
              navigatorObservers: [?routes],
              locale: locale,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: pushed
                  ? Builder(
                      builder: (context) => Scaffold(
                        body: TextButton(
                          key: openPageButtonKey,
                          onPressed: () => Navigator.of(
                            context,
                          ).push(MaterialPageRoute<void>(builder: (_) => page)),
                          child: const Text('open'),
                        ),
                      ),
                    )
                  : page,
            ),
    ),
  );
  if (pushed || router) {
    await tester.tap(find.byKey(openPageButtonKey));
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// The icons of [action] as `IconData`.
List<IconData> iconsIn(Finder action) => [
  for (final element
      in find.descendant(of: action, matching: find.byType(Icon)).evaluate())
    (element.widget as Icon).icon!,
];

/// Expects that the KI icon, and no wrong one, stands in [entry].
void expectKiIcon(Finder entry, {List<IconData> mustNot = const []}) {
  expect(entry, findsOneWidget, reason: 'the action shows');
  expect(
    find.descendant(of: entry, matching: find.byKey(kiIconKey)),
    findsOneWidget,
    reason: 'the action shows the KI icon (speech bubble with camera badge)',
  );
  final icons = iconsIn(entry);
  for (final wrong in [
    Icons.restaurant_menu_rounded,
    Icons.restaurant_rounded,
    ...sparkleIcons,
    ...mustNot,
  ]) {
    expect(icons, isNot(contains(wrong)), reason: 'not $wrong');
  }
}
