// Shared by the tests of round 2 of #940 (U13 to U15, S68 to S71): the search
// page over the fake data layer, with the fake icon server, so that a test
// can see which names go to the icon server.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_product_search_sources.dart';
import 'collect_scenario.dart';
import 'search_hub_harness.dart';

export '../../../helpers/item_icon_finders.dart'
    show anyIconIn, iconIn, letterIn, withStoredIcon;

/// Opens the search over the fake sources and the fake icon server. Returns
/// the server, so that a test can read the names that were asked.
Future<FakeItemIconServer> openWithIcons(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  List<OffProductSearchResult> hits = const [],
  List<InventoryItem> vorrat = const [],
  Map<String, String?> answers = const {},
  double width = 411,
  double textScale = 1,
}) async {
  final server = FakeItemIconServer(answers: answers);
  await openSearchHub(
    tester,
    args,
    catalog: FakeGlobalFoodItemRepository(),
    off: FakeOffProductSearchRepository(results: hits),
    vorrat: vorrat,
    width: width,
    textScale: textScale,
    extraOverrides: [
      iconServerOverride(server),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
    ],
  );
  return server;
}

/// The key of the section that holds the two actions.
const actionsSectionKey = Key('product_search_hub_search_actions_section');

/// The key of "Mit KI schätzen".
const aiActionKey = Key('product_search_hub_search_ai_action');

/// The key of "Selbst eintragen".
const ownActionKey = Key('product_search_hub_search_create_own_action');

/// Collects the food [name] with its plus. In the way in Vorrat the plus asks
/// for the amount first (K36); the answer is the choice "500 g".
Future<void> collectFood(WidgetTester tester, String way, String name) async {
  await collect(tester, name);
  if (way == 'Vorrat') {
    await tester.tap(find.text('500 g').last);
    await settle(tester);
    await tester.tap(find.text('Dazunehmen'));
    await settle(tester);
  }
}
