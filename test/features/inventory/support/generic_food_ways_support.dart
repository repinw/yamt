// Support of the acceptance tests of the ways a plain food is kept (#967,
// GF1, GF6 to GF9). Every way starts where the search page hands over its
// result: an InventoryReceiptManualProductResult from `genericFoodResult`.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_item_edit_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form_details.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/direct_diary_eat_harness.dart'
    show DirectDiaryEatApp, pumpDirectDiaryEat;
import '../../../helpers/fake_barcode_sources.dart'
    show FakeGlobalBarcodeCandidateRepository;
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../scanner/acceptance/acceptance_harness.dart'
    show InMemoryAliasRepository;
import '../../scanner/acceptance/share_harness.dart' show InMemoryBarcodeStore;
import '../acceptance/acceptance_harness.dart';
import 'generic_food_server_examples.dart';

export 'generic_food_server_examples.dart';

/// The key of the field that asks for a missing barcode.
const barcodeQuestionKey = Key('inventory_manual_add_missing_barcode_field');

/// Serving suggestions, as the repository for all users keeps them: the
/// calls with `share` true are what other users read.
class RecordingServings implements GlobalFoodServingSuggestionRepository {
  /// Every `recordSelection`, in order.
  final List<({String fingerprint, double amount, bool share})> calls = [];

  /// The calls that other users could read.
  Iterable<({String fingerprint, double amount, bool share})> get shared =>
      calls.where((call) => call.share);

  /// Only the portions the user named.
  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async => const <ServingSizeSuggestion>[];

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async => const GlobalFoodServingSuggestionSet.empty();

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {
    calls.add((fingerprint: foodFingerprint, amount: amount, share: share));
  }

  @override
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) async {}

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) async {}
}

/// Everything that other users read: the shared catalog, the barcode records
/// and the shared serving suggestions.
///
/// In the rig of `pumpDirectDiaryEat`, which fakes the catalog and the
/// barcode records itself, they are read from its fakes after [pumpDirect];
/// in the Vorrat page rig the fakes of this object take their place.
class WhatOthersRead {
  /// The shared catalog (the Vorrat page rig).
  final FakeGlobalFoodItemRepository catalog = FakeGlobalFoodItemRepository();

  /// The barcode records (the Vorrat page rig).
  final InMemoryBarcodeStore barcodes = InMemoryBarcodeStore();

  /// The serving suggestions.
  final RecordingServings servings = RecordingServings();

  DirectDiaryEatApp? _direct;

  /// Opens the app of `pumpDirectDiaryEat` and watches its catalog and its
  /// barcode records.
  Future<DirectDiaryEatApp> pumpDirect(
    WidgetTester tester, {
    List<InventoryItem> items = const [],
  }) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: items,
      extraOverrides: [
        globalFoodServingSuggestionRepositoryProvider.overrideWithValue(
          servings,
        ),
      ],
    );
    _direct = app;
    return app;
  }

  /// Overrides for the Vorrat page rig, which fakes neither the catalog nor
  /// the barcode records.
  List<Override> get hubOverrides => [
    globalFoodItemRepositoryProvider.overrideWithValue(catalog),
    globalBarcodeCandidateRepositoryProvider.overrideWithValue(barcodes),
    globalFoodServingSuggestionRepositoryProvider.overrideWithValue(servings),
  ];

  List<GlobalFoodItem> get _catalogWrites => switch (_direct) {
    final app? => (app.container.read(
      globalFoodItemRepositoryProvider,
    ) as FakeGlobalFoodItemRepository).appendedItems,
    null => catalog.appendedItems,
  };

  List<({String barcode, String productId})> get _barcodeRecords =>
      switch (_direct) {
        final app? => (app.container.read(
          globalBarcodeCandidateRepositoryProvider,
        ) as FakeGlobalBarcodeCandidateRepository).recorded,
        null => barcodes.calls,
      };

  /// Nothing reached other users. Call it after a positive check that the
  /// step happened.
  void expectNothing() {
    expect(_catalogWrites, isEmpty, reason: 'no product in the shared catalog');
    expect(_barcodeRecords, isEmpty, reason: 'no barcode record');
    expect(
      servings.shared,
      isEmpty,
      reason: 'no serving suggestion for other users',
    );
  }

  /// The rig sees sharing at all: a brand product with a barcode was written
  /// to the catalog and its barcode recorded.
  void expectBrandProductShared() {
    expect(_catalogWrites, isNotEmpty, reason: 'control: the catalog');
    expect(_barcodeRecords, isNotEmpty, reason: 'control: barcode records');
  }
}

/// The plans of the diary in [app].
FakePlannedEntryRepository plansOf(DirectDiaryEatApp app) =>
    app.container.read(plannedEntryRepositoryProvider)
        as FakePlannedEntryRepository;

/// The base of a result: household and store context, no product yet.
InventoryItem plainFoodBase() => InventoryItem.create(
  id: 'item-1',
  name: '',
  entryDate: DateTime.now(),
  storeName: '',
  quantity: 1,
);

/// What eating [amount] now (or planning it for [plannedFor]) asks.
InventoryItemEatRequest eatRequestOf(int amount, {DateTime? plannedFor}) =>
    InventoryItemEatRequest(
      inventoryAmount: amount,
      loggedAt: plannedFor ?? DateTime.now(),
      mealType: MealType.lunch,
      isPlan: plannedFor != null,
    );

/// The result that the search page hands over for the plain food of
/// [server], as `genericFoodResult` builds it.
Future<InventoryReceiptManualProductResult> plainFoodResult(
  Map<String, Object?> server, {
  required String name,
  required GenericFoodAmount amount,
  InventoryReceiptManualProductAction action =
      InventoryReceiptManualProductAction.addToInventory,
  InventoryItemEatRequest? eatRequest,
}) async => genericFoodResult(
  baseItem: plainFoodBase(),
  food: await genericFoodFromServer(server),
  name: name,
  amount: amount,
  action: action,
  eatRequest: eatRequest,
);

/// The result that eats [grams] of the plain food now.
Future<InventoryReceiptManualProductResult> plainFoodEaten(
  Map<String, Object?> server, {
  required String name,
  required double grams,
}) => plainFoodResult(
  server,
  name: name,
  amount: GenericFoodMeasure(grams),
  action: InventoryReceiptManualProductAction.eatNow,
  eatRequest: eatRequestOf(grams.round()),
);

/// A brand product, as a catalog hit hands it over: it is shared (control).
InventoryReceiptManualProductResult brandProductEaten({
  String? barcode = '4000000000017',
  bool skipsBarcodeQuestion = true,
}) => InventoryReceiptManualProductResult(
  item: InventoryItem.create(
    id: 'found-vollmilch',
    name: 'Vollmilch',
    brand: 'Ja!',
    barcode: barcode,
    entryDate: DateTime.now(),
    storeName: 'Manual',
    quantity: 1,
    weight: '100 g',
    initialAmount: 100,
    currentAmount: 100,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 64,
      per100Fat: 3.5,
      per100Carbs: 4.8,
      per100Protein: 3.4,
    ),
  ),
  action: InventoryReceiptManualProductAction.eatNow,
  skipMissingBarcodePrompt: skipsBarcodeQuestion,
  eatRequest: eatRequestOf(100),
);

/// The one entry that [entries] must hold.
CalorieEntry theEntry(List<CalorieEntry> entries) {
  expect(entries, hasLength(1), reason: 'one diary entry');
  return entries.single;
}

/// The Vorrat page of the acceptance harness, with the routes of the hub and
/// of the product editor: the hub is a stub whose one button hands over
/// [handOver] as the result of the search page.
class HubRig {
  new _(this.app, this.container, this.others);

  /// The fake data layer of the Vorrat page.
  final VorratAcceptance app;

  /// The providers of the app.
  final ProviderContainer container;

  /// What other users read.
  final WhatOthersRead others;

  /// What the stub search page hands over when its button is tapped.
  InventoryReceiptManualProductResult? handOver;

  /// What the stub search page hands over, made from the request it got.
  /// It wins over [handOver].
  InventoryReceiptManualProductResult Function(
    InventoryManualProductSearchRequest request,
  )?
  handOverFrom;

  /// The request that the stub search page was opened with.
  InventoryManualProductSearchRequest? request;

  /// The key of the stub's button.
  static const handOverKey = Key('gf_hub_stub_hand_over');

  static const _openKey = Key('gf_hub_open_item');

  /// Opens the item on its eat page.
  Future<void> openItem(WidgetTester tester) async {
    await tester.tap(find.byKey(_openKey));
    await settle(tester);
  }

  /// "Bearbeiten" on the eat page of the item, the fields of [fields] typed
  /// into the editor of the app, then "Änderungen speichern".
  Future<void> edit(
    WidgetTester tester,
    Map<ManualProductFormField, String> fields,
  ) async {
    await openItem(tester);
    final edit = find.byKey(const Key('eat_item_action_edit'));
    expect(edit, findsOneWidget, reason: 'the eat page offers "Bearbeiten"');
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await settle(tester);
    for (final MapEntry(:key, :value) in fields.entries) {
      await tester.ensureVisible(find.byKey(key.key));
      await tester.enterText(
        find.descendant(
          of: find.byKey(key.key),
          matching: find.byType(EditableText),
        ),
        value,
      );
      await tester.pump();
    }
    final save = find.byKey(ManualProductDetailsForm.saveKey);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);
  }

  /// "Produkt ersetzen" on the open eat page (K68: the search sheet opens at
  /// once, no sheet "Produkt auswählen" before it), then the search hands
  /// over [result].
  Future<void> swapTo(
    WidgetTester tester,
    InventoryReceiptManualProductResult? result,
  ) async {
    handOver = result;
    await openItem(tester);
    final replace = find.byKey(const Key('eat_item_action_replace'));
    expect(replace, findsOneWidget, reason: 'the eat page offers the swap');
    await tester.ensureVisible(replace);
    await tester.tap(replace);
    await settle(tester);
    await tester.tap(find.byKey(handOverKey));
    await settle(tester);
  }
}

/// Opens the Vorrat page over [items] with the hub stub and the editor
/// routes, in German. The picker of the swap finds no suggestion.
Future<HubRig> pumpVorratWithHub(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required String openItemId,
}) async {
  final others = WhatOthersRead();
  final app = await pumpVorrat(
    tester,
    items: items,
    openItemId: openItemId,
    withRouter: true,
    extraOverrides: [
      ...others.hubOverrides,
      offProductSearchRepositoryProvider.overrideWithValue(
        FakeOffProductSearchRepository(),
      ),
      globalFoodReceiptAliasRepositoryProvider.overrideWithValue(
        InMemoryAliasRepository(),
      ),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  final rig = HubRig._(app, container, others);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: Consumer(
            builder: (context, ref, _) => FilledButton(
              key: HubRig._openKey,
              onPressed: () => InventoryItemHubFlow.open(
                context: context,
                ref: ref,
                item: items.firstWhere((item) => item.id == openItemId),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.homeProductSearchHub,
        builder: (context, state) {
          rig.request = state.extra as InventoryManualProductSearchRequest?;
          return Scaffold(
            body: FilledButton(
              key: HubRig.handOverKey,
              onPressed: () =>
                  context.pop(switch ((rig.handOverFrom, rig.request)) {
                    (final make?, final request?) => make(request),
                    _ => rig.handOver,
                  }),
              child: const Text('hand over'),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.homeInventoryItemEdit,
        builder: (_, state) => ProductSearchHubItemEditPage(
          itemId: state.pathParameters['itemId'] ?? '',
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await settle(tester);
  return rig;
}

/// A brand product that the search page hands over for a swap.
InventoryReceiptManualProductResult langkornreisFromSearch() {
  const barcode = '4000000000024';
  const image = 'https://example.com/langkornreis.jpg';
  const nutrition = GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 349,
    per100Fat: 0.6,
    per100Carbs: 77,
    per100Protein: 7.5,
  );
  return InventoryReceiptManualProductResult(
    item: InventoryItem.create(
      id: 'found-langkornreis',
      name: 'Langkornreis',
      brand: 'Ja!',
      barcode: barcode,
      imageUrl: image,
      entryDate: DateTime.now(),
      storeName: 'Manual',
      quantity: 1,
      weight: '1000 g',
      nutrition: nutrition,
    ),
    action: InventoryReceiptManualProductAction.addToInventory,
    selectedProduct: const OffProductSearchResult(
      code: barcode,
      name: 'Langkornreis',
      score: 1,
      brand: 'Ja!',
      imageUrl: image,
      packageWeight: '1000 g',
      nutrition: nutrition,
    ),
  );
}
