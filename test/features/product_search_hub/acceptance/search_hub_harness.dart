import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
    'product_search_hub_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../support/fake_product_search_sources.dart';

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
}) async {
  final realSources = catalog != null || off != null;
  tester.view.physicalSize = const Size(411 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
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
          authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
        ],
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(const <InventoryItem>[]),
        ),
      ],
      child: MaterialApp(
        theme: theme,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProductSearchHubPage(
          args: args,
          lookupProducts: realSources
              ? null
              : ({
                  required query,
                  required limit,
                  store,
                  brand,
                  weight,
                }) async =>
                    ProductSearchHubSearchLookupResult.success(const []),
        ),
      ),
    ),
  );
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
