import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_lookup.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_results/product_search_hub_search_results.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/fake_connectivity.dart';
import '../../../../../helpers/inventory_item_whole_list_writes.dart';

Widget _buildHarness({
  List<OffProductSearchResult> searchResults = const <OffProductSearchResult>[],
  ProductSearchHubRouteArgs args = const ProductSearchHubRouteArgs.inventory(),
  ProductSearchHubSearchLookup? lookupProducts,
  List<InventoryItem> recentItems = const <InventoryItem>[],
  FakeConnectivity? connectivity,
}) {
  return UncontrolledProviderScope(
    container: ProviderContainer.test(
      overrides: [
        if (connectivity != null)
          connectivityProvider.overrideWithValue(connectivity),
        voiceSearchServiceProvider.overrideWithValue(_FakeVoiceSearchService()),
        inventoryItemRepositoryProvider.overrideWithValue(
          _FakeInventoryItemRepository(recentItems),
        ),
      ],
    ),
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ProductSearchHubPage(
        args: args,
        lookupProducts:
            lookupProducts ??
            ({required query, required limit, store, brand, weight}) async {
              return ProductSearchHubSearchLookupResult.success(
                List<OffProductSearchResult>.from(searchResults.take(limit)),
              );
            },
      ),
    ),
  );
}

void main() {
  testWidgets('search lists matching products', (tester) async {
    await tester.pumpWidget(
      _buildHarness(
        searchResults: const [
          OffProductSearchResult(
            code: 'search-milk',
            name: 'Whole milk',
            brand: 'Dairy Co',
            score: 1,
            packageWeight: '1 l',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await tester.enterText(
      find.byKey(const Key('product_search_hub_search_field')),
      'Milk',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search_row_hit_search-milk')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data ?? widget.textSpan?.toPlainText() ?? '').replaceAll(
                  RegExp('[\u00A0\u202F]'),
                  ' ',
                ) ==
                'Whole milk Dairy Co',
      ),
      findsOneWidget,
      reason: 'the name alone; no size stands behind it (Zeile K2)',
    );
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('search passes route search context to lookup', (tester) async {
    String? capturedStore;
    String? capturedBrand;
    String? capturedWeight;

    await tester.pumpWidget(
      _buildHarness(
        args: ProductSearchHubRouteArgs.inventory(
          item: _item(
            storeName: 'Aldi Nord',
            brand: 'Dairy Co',
            weight: '500 g',
          ),
        ),
        lookupProducts:
            ({required query, required limit, store, brand, weight}) async {
              capturedStore = store;
              capturedBrand = brand;
              capturedWeight = weight;
              return ProductSearchHubSearchLookupResult.success(
                const <OffProductSearchResult>[],
              );
            },
      ),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await tester.enterText(
      find.byKey(const Key('product_search_hub_search_field')),
      'Milk',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(capturedStore, 'Aldi');
    expect(capturedBrand, 'Dairy Co');
    expect(capturedWeight, '500 g');
  });

  testWidgets('search starts with route item query', (tester) async {
    String? capturedQuery;

    await tester.pumpWidget(
      _buildHarness(
        args: ProductSearchHubRouteArgs.inventory(
          item: _item(
            name: 'Whole milk',
            brand: 'Dairy Co',
            storeName: 'Aldi Nord',
            weight: '500 g',
          ),
        ),
        lookupProducts:
            ({required query, required limit, store, brand, weight}) async {
              capturedQuery = query;
              return ProductSearchHubSearchLookupResult.success(
                const <OffProductSearchResult>[
                  OffProductSearchResult(
                    code: 'initial-milk',
                    name: 'Whole milk',
                    brand: 'Dairy Co',
                    score: 1,
                  ),
                ],
              );
            },
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(capturedQuery, 'Whole milk Dairy Co Aldi Nord');
    expect(
      find.byKey(const Key('search_row_hit_initial-milk')),
      findsOneWidget,
    );
  });

  testWidgets('search ignores stale lookup results', (tester) async {
    final firstLookup = Completer<ProductSearchHubSearchLookupResult>();
    final queries = <String>[];

    await tester.pumpWidget(
      _buildHarness(
        lookupProducts:
            ({required query, required limit, store, brand, weight}) async {
              queries.add(query);
              if (query == 'Milk') {
                return await firstLookup.future;
              }
              return ProductSearchHubSearchLookupResult.success(
                const <OffProductSearchResult>[
                  OffProductSearchResult(
                    code: 'bread',
                    name: 'Bread',
                    score: 1,
                  ),
                ],
              );
            },
      ),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await tester.enterText(
      find.byKey(const Key('product_search_hub_search_field')),
      'Milk',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('product_search_hub_search_field')),
      'Bread',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    firstLookup.complete(
      ProductSearchHubSearchLookupResult.success(const <OffProductSearchResult>[
        OffProductSearchResult(code: 'milk', name: 'Milk', score: 1),
      ]),
    );
    await tester.pumpAndSettle();

    expect(queries, const <String>['Milk', 'Bread']);
    expect(find.byKey(const Key('search_row_hit_bread')), findsOneWidget);
    expect(find.byKey(const Key('search_row_hit_milk')), findsNothing);
  });

  testWidgets('search field can be edited and cleared', (tester) async {
    await tester.pumpWidget(_buildHarness());
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await tester.enterText(
      find.byKey(const Key('product_search_hub_search_field')),
      'Milk',
    );
    await tester.pump();

    expect(find.text('Milk'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('product_search_hub_search_clear_button')),
    );
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('product_search_hub_search_field')),
    );
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('search renders scan, AI, and own entry', (tester) async {
    await tester.pumpWidget(_buildHarness());
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    expect(
      find.byKey(const Key('product_search_hub_search_barcode_action')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('product_search_hub_search_ai_action')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
      findsOneWidget,
    );
    _expectActionEnabled(
      tester,
      const Key('product_search_hub_search_barcode_action'),
    );
    _expectActionEnabled(
      tester,
      const Key('product_search_hub_search_ai_action'),
    );
    _expectActionEnabled(
      tester,
      const Key('product_search_hub_search_create_own_action'),
    );
  });

  testWidgets(
    'focused search searches initial barcode query and renders result',
    (tester) async {
      await tester.pumpWidget(
        _buildHarness(
          args: const ProductSearchHubRouteArgs.inventory(
            initialQuery: '4008400404127',
          ),
          searchResults: const [
            OffProductSearchResult(
              code: '4008400840127',
              name: 'Kinder Chocolate',
              brand: 'Ferrero',
              score: 1,
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      await _pumpFocusedSearchReady(tester);

      expect(find.text('4008400404127'), findsWidgets);
      final searchBar = tester.widget<TextVoiceSearchBar>(
        find.byType(TextVoiceSearchBar).last,
      );
      expect(searchBar.focusNode?.hasFocus, isFalse);
    },
  );

  testWidgets('nothing found shows the given actions under its text', (
    tester,
  ) async {
    var didCreate = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ProductSearchHubSearchResults(
            cardRows: const [],
            brandRows: const [],
            isSearching: false,
            hasFailed: false,
            isOffline: false,
            onRetry: () {},
            nothingFoundActions: TextButton(
              onPressed: () => didCreate = true,
              child: const Text('create'),
            ),
            rowBuilder: (_) => const SizedBox.shrink(),
          ),
        ),
      ),
    );

    expect(find.byKey(_emptyStateKey), findsOneWidget);
    await tester.tap(find.text('create'));

    expect(didCreate, isTrue);
  });

  testWidgets('online, an empty search says that no product matches', (
    tester,
  ) async {
    final connectivity = FakeConnectivity();
    addTearDown(connectivity.dispose);
    await tester.pumpWidget(_buildHarness(connectivity: connectivity));
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await _searchFor(tester, 'Milk');

    expect(find.byKey(_emptyStateKey), findsOneWidget);
    expect(find.text('No matching products found.'), findsOneWidget);
    expect(
      find.byKey(ProductSearchHubSearchResults.offlineStateKey),
      findsNothing,
    );
  });

  testWidgets('offline, an empty search names the missing connection and '
      'searches again once online', (tester) async {
    final connectivity = FakeConnectivity(offline: true);
    addTearDown(connectivity.dispose);
    var online = false;
    final queries = <String>[];
    await tester.pumpWidget(
      _buildHarness(
        connectivity: connectivity,
        lookupProducts:
            ({required query, required limit, store, brand, weight}) async {
              queries.add(query);
              return ProductSearchHubSearchLookupResult.success(
                online ? const [_milk] : const <OffProductSearchResult>[],
              );
            },
      ),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await _searchFor(tester, '4008400404127');

    expect(
      find.byKey(ProductSearchHubSearchResults.offlineStateKey),
      findsOneWidget,
    );
    expect(find.byKey(_emptyStateKey), findsNothing);
    expect(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
      findsOneWidget,
    );

    online = true;
    connectivity.goOnline();
    await tester.pump(connectivitySettleDelay);
    await tester.pumpAndSettle();

    expect(queries, ['4008400404127', '4008400404127']);
    expect(find.byKey(const Key('search_row_hit_search-milk')), findsOneWidget);
    expect(
      find.byKey(ProductSearchHubSearchResults.offlineStateKey),
      findsNothing,
    );
  });

  testWidgets('offline, a failed search names the missing connection', (
    tester,
  ) async {
    final connectivity = FakeConnectivity(offline: true);
    addTearDown(connectivity.dispose);
    await tester.pumpWidget(
      _buildHarness(
        connectivity: connectivity,
        lookupProducts: ({
          required query,
          required limit,
          store,
          brand,
          weight,
        }) async => const ProductSearchHubSearchLookupResult.failed(),
      ),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);

    await _searchFor(tester, 'Milk');

    expect(
      find.byKey(ProductSearchHubSearchResults.offlineStateKey),
      findsOneWidget,
    );
  });

  testWidgets('back online, a search with results does not run again', (
    tester,
  ) async {
    final connectivity = FakeConnectivity();
    addTearDown(connectivity.dispose);
    final queries = <String>[];
    await tester.pumpWidget(
      _buildHarness(
        connectivity: connectivity,
        lookupProducts:
            ({required query, required limit, store, brand, weight}) async {
              queries.add(query);
              return ProductSearchHubSearchLookupResult.success(const [_milk]);
            },
      ),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);
    await _searchFor(tester, 'Milk');

    connectivity.goOffline();
    await tester.pump(connectivitySettleDelay);
    connectivity.goOnline();
    await tester.pump(connectivitySettleDelay);
    await tester.pumpAndSettle();

    expect(queries, ['Milk']);
  });

  testWidgets('search shows recent products while query is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildHarness(recentItems: [_recentItem(id: 'recent-yogurt')]),
    );
    await tester.pumpAndSettle();
    await _pumpFocusedSearchReady(tester);
    await tester.pumpAndSettle();

    expect(find.text('Recent'), findsOneWidget);
    expect(
      find.byKey(const Key('search_row_recent_recent-yogurt')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('product_search_hub_search_field')),
      'Milk',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Recent'), findsNothing);
  });
}

const Key _emptyStateKey = ProductSearchHubSearchResults.emptyStateKey;

const _milk = OffProductSearchResult(
  code: 'search-milk',
  name: 'Whole milk',
  brand: 'Dairy Co',
  score: 1,
);

Future<void> _searchFor(WidgetTester tester, String query) async {
  await tester.enterText(
    find.byKey(const Key('product_search_hub_search_field')),
    query,
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

Future<void> _pumpFocusedSearchReady(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

void _expectActionEnabled(WidgetTester tester, Key actionKey) {
  final buttonFinder = find.descendant(
    of: find.byKey(actionKey),
    matching: find.byType(FilledButton),
    matchRoot: true,
  );
  expect(buttonFinder, findsOneWidget);
  final button = tester.widget<FilledButton>(buttonFinder);
  expect(button.onPressed, isNotNull);
}

InventoryItem _item({
  required String storeName,
  required String weight,
  String name = 'Milk',
  String? brand,
}) {
  return InventoryItem.create(
    id: 'item',
    name: name,
    entryDate: DateTime.utc(2026, 6),
    storeName: storeName,
    quantity: 1,
    weight: weight,
    brand: brand,
  );
}

class _FakeVoiceSearchService implements VoiceSearchService {
  @override
  bool get isListening => false;

  @override
  Future<void> cancelListening() async {}

  @override
  Future<VoiceSearchFailure?> startListening({
    required ValueChanged<VoiceSearchRecognition> onResult,
    required ValueChanged<bool> onListeningStateChanged,
    required ValueChanged<VoiceSearchFailure> onError,
    Duration? pauseFor,
  }) async {
    return VoiceSearchFailure.unavailable;
  }

  @override
  Future<void> stopListening() async {}
}

InventoryItem _recentItem({required String id}) {
  return InventoryItem.create(
    id: id,
    name: 'Greek yogurt',
    entryDate: DateTime.utc(2026),
    storeName: 'Store',
    quantity: 1,
    origin: InventoryItemOrigin.manualAdd,
  );
}

class _FakeInventoryItemRepository
    with InventoryItemWholeListWrites
    implements InventoryItemRecentManualReader {
  const new(this._items);

  final List<InventoryItem> _items;

  @override
  bool get supportsLimitedRecentManualReads => true;

  @override
  Future<bool> appendAll(List<InventoryItem> items) async => true;

  @override
  Future<List<InventoryItem>> readAll() async {
    return List<InventoryItem>.from(_items);
  }

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async {
    return List<InventoryItem>.from(_items.take(limit));
  }

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async => true;

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    yield List<InventoryItem>.from(_items);
  }
}
