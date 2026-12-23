// K17, G13 (Fund F10): the picture of a row without a photo is the icon the
// household knows for the name, else for a brand hit the icon of the plain
// food with the same name in the same answer, else the letter. Never a name of
// a row goes to the icon server. The icon shows the first time the hits show.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_product_search_sources.dart';
import 'collect_scenario.dart' show settle;
import 'generic_scenario.dart';
import 'recipe_plain_food_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _photo = 'https://images.example.org/dole-birne.jpg';

OffProductSearchResult _dole({String? image}) => OffProductSearchResult(
  code: 'f10-dole',
  name: 'Birne',
  brand: 'Dole',
  imageUrl: image,
  score: 1,
  nutrition: fullLabel(52),
);

/// The search over a server that answers [hits] and the plain foods [foods].
Future<FakeItemIconServer> _open(
  WidgetTester tester,
  String way, {
  List<Map<String, Object?>> foods = const [],
  List<OffProductSearchResult> hits = const [],
  List<InventoryItem> vorrat = const [],
}) async {
  final server = FakeItemIconServer();
  await openSearchHub(
    tester,
    ways[way]!,
    catalog: FakeGlobalFoodItemRepository(),
    off: await serverWith(eaten: foods, raw: foods, hits: hits),
    vorrat: vorrat,
    extraOverrides: [
      iconServerOverride(server),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
    ],
  );
  return server;
}

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K17/G13: $way, a brand hit "Birne" by Dole without photo or '
        'known icon, with the plain food Birne in the same answer: the pear '
        'icon, the first time, and no name goes to the server', (tester) async {
      final server = await _open(
        tester,
        way,
        foods: [serverBirne],
        hits: [_dole()],
      );
      await typeSearch(tester, 'Birne');

      expect(rowOf('Dole'), findsOneWidget);
      expect(
        iconIn(rowOf('Dole'), 'birne'),
        findsOneWidget,
        reason: 'the icon of the plain food with the same name',
      );
      expect(letterIn(rowOf('Dole'), 'D'), findsNothing);
      expect(server.askedNames, isEmpty, reason: 'no name of a row is sent');
    });
  }

  searchTest('K17/G13: a brand hit "Birne" without a plain food Birne in the '
      'answer (only Apfel): the letter "D"', (tester) async {
    final server = await _open(
      tester,
      'Essen',
      foods: [serverApfel],
      hits: [_dole()],
    );
    await typeSearch(tester, 'Birne');

    expect(letterIn(rowOf('Dole'), 'D'), findsOneWidget);
    expect(anyIconIn(rowOf('Dole')), findsNothing);
    expect(server.askedNames, isEmpty);
  });

  searchTest('K17/G13: the photo wins over the icon of the plain food', (
    tester,
  ) async {
    await _open(
      tester,
      'Essen',
      foods: [serverBirne],
      hits: [_dole(image: _photo)],
    );
    await typeSearch(tester, 'Birne');

    final picture = find.descendant(
      of: rowOf('Dole'),
      matching: find.byType(AppItemPicture),
    );
    expect(tester.widget<AppItemPicture>(picture).imageUrl, _photo);
    expect(iconIn(rowOf('Dole'), 'birne'), findsNothing);
  });

  searchTest('K17/G12/G13: the icon the household already knows for "Birne" '
      'wins over the icon of the plain food', (tester) async {
    await _open(
      tester,
      'Essen',
      foods: [serverBirne],
      hits: [_dole()],
      vorrat: [
        withStoredIcon(
          vorratFood('Birne', left: 0, initial: 500, manual: true),
          'saft',
        ),
      ],
    );
    await typeSearch(tester, 'Birne');

    expect(iconIn(rowOf('Dole'), 'saft'), findsOneWidget);
    expect(iconIn(rowOf('Dole'), 'birne'), findsNothing);
  });

  searchTest('K17/G13: "Zuletzt": a food with a known icon shows it, one '
      'without shows its letter, and no name goes to the server', (
    tester,
  ) async {
    final server = await _open(
      tester,
      'Essen',
      vorrat: [
        withStoredIcon(
          vorratFood('Saftmix', left: 0, initial: 500, manual: true),
          'saft',
        ),
        vorratFood('Pandanblatt', left: 0, initial: 500, manual: true),
      ],
    );
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    expect(iconIn(rowOf('Saftmix'), 'saft'), findsOneWidget);
    expect(letterIn(rowOf('Pandanblatt'), 'P'), findsOneWidget);
    expect(server.askedNames, isEmpty);
  });

  group('the recipe search', () {
    Future<void> openRecipe(
      WidgetTester tester, {
      required List<Map<String, Object?>> foods,
      required List<OffProductSearchResult> hits,
    }) async {
      final run = PickRun()
        ..foods = FakeGenericFoods(const ServerWord.knowsNothing())
        ..estimates = FakeEstimates(null);
      final server = FakeItemIconServer();
      addTearDown(() => expect(server.askedNames, isEmpty));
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
                key: const Key('open'),
                onPressed: () => unawaited(
                  context.push<Object?>(AppRoutes.homeProductSearchHub),
                ),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.homeProductSearchHub,
            builder: (context, state) =>
                ProductSearchHubPage(args: recipeLineArgs('200 g Birne')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            voiceSearchServiceProvider.overrideWithValue(
              FakeVoiceSearchService(),
            ),
            deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
            globalFoodItemRepositoryProvider.overrideWithValue(
              FakeGlobalFoodItemRepository(),
            ),
            offProductSearchRepositoryProvider.overrideWithValue(
              await serverWith(eaten: foods, raw: foods, hits: hits),
            ),
            authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
            inventoryItemRepositoryProvider.overrideWithValue(
              FakeInventoryItemRepository(const []),
            ),
            genericFoodRepositoryProvider.overrideWithValue(run.foods),
            foodEstimateRepositoryProvider.overrideWithValue(run.estimates),
            iconServerOverride(server),
            appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      await typeSearch(tester, 'Birne');
    }

    searchTest('K17/G13: a brand hit Birne by Dole without photo shows the '
        'pear icon of the plain food Birne, as the plain food does', (
      tester,
    ) async {
      await openRecipe(tester, foods: [serverBirne], hits: [_dole()]);

      expect(find.text('Dole'), findsOneWidget, reason: 'the hit shows');
      expect(
        iconOnScreen('birne'),
        findsNWidgets(2),
        reason: 'the plain food row and the brand hit show the pear',
      );
    });

    searchTest('K17/G13: without a plain food Birne the brand hit shows the '
        'letter "D"', (tester) async {
      await openRecipe(tester, foods: [serverApfel], hits: [_dole()]);

      expect(find.text('Dole'), findsOneWidget);
      expect(iconOnScreen('birne'), findsNothing);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('D'), findsNothing);
    });
  });
}
