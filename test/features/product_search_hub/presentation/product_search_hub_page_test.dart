import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/domain/eat_selection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_page.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_meal_food_pick.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_missing_values_hint.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'inventory_item_eat_sheet_body.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_ai_search_page.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_meal_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/inventory_item_whole_list_writes.dart';
import '../../calories/support/fake_planned_entry_repository.dart';

const _searchFieldKey = Key('product_search_hub_search_field');

class _FakeFoodEstimateRepository implements FoodEstimateRepository {
  @override
  Future<List<FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => const [];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async => const FoodEstimate(
    name: 'Apfel',
    portionGrams: 160,
    kcalLean: 80,
    kcalRich: 90,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 52,
    ),
    ingredients: [],
  );
}

Future<void> _pumpHarness(
  WidgetTester tester, {
  List<InventoryItem> recentItems = const <InventoryItem>[],
  ProductSearchHubRouteArgs args = const ProductSearchHubRouteArgs.inventory(),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceSearchServiceProvider.overrideWithValue(_FakeVoiceSearchService()),
        inventoryItemRepositoryProvider.overrideWithValue(
          _FakeInventoryItemRepository(recentItems),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProductSearchHubPage(args: args),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _pumpKeyboardDelay(tester);
}

/// Opens the page on top of a caller route, like the app does.
Future<void> _pumpRouteHarness(
  WidgetTester tester, {
  required ProductSearchHubRouteArgs args,
  List<InventoryItem> recentItems = const <InventoryItem>[],
  List<OffProductSearchResult> searchResults = const <OffProductSearchResult>[],
  List<InventoryReceiptManualProductResult> childRouteResults =
      const <InventoryReceiptManualProductResult>[],
  InventoryItemsController? inventoryController,
  FirebaseAuth? firebaseAuth,
  InventoryCalorieEntryCommitStore? commitStore,
  PlannedEntryRepository? plannedEntryRepository,
  DateTime? now,
  ValueChanged<ManualProductSearchRouteArgs>? onChildRouteArgs,
  ValueChanged<Object?>? onPagePopped,
  FoodEstimateRepository? foodEstimateRepository,
}) async {
  var childRouteResultIndex = 0;

  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const Scaffold(body: Text('caller')),
      ),
      GoRoute(
        path: AppRoutes.homeProductSearchHub,
        builder: (context, state) => ProductSearchHubPage(
          args: args,
          lookupProducts:
              ({required query, required limit, store, brand, weight}) async {
                return ProductSearchHubSearchLookupResult.success(
                  searchResults,
                );
              },
        ),
      ),
      GoRoute(
        path: AppRoutes.productSearchChildFlow,
        builder: (context, state) {
          final payloadStore = ProviderScope.containerOf(
            context,
            listen: false,
          ).read(manualProductSearchRoutePayloadStoreProvider);
          final childArgs = ManualProductSearchRouteArgs.tryParse(
            state,
            payloadStore,
          );
          if (childArgs != null) {
            onChildRouteArgs?.call(childArgs);
          }
          return Scaffold(
            body: Column(
              children: [
                const Text('product search child route'),
                if (childRouteResults.isNotEmpty)
                  FilledButton(
                    key: const Key('return_child_result'),
                    onPressed: () =>
                        context.pop(childRouteResults[childRouteResultIndex++]),
                    child: const Text('return product'),
                  ),
              ],
            ),
          );
        },
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceSearchServiceProvider.overrideWithValue(_FakeVoiceSearchService()),
        inventoryItemRepositoryProvider.overrideWithValue(
          _FakeInventoryItemRepository(recentItems),
        ),
        if (inventoryController != null)
          inventoryItemsControllerProvider.overrideWith(
            () => inventoryController,
          ),
        if (firebaseAuth != null)
          firebaseAuthProvider.overrideWithValue(firebaseAuth),
        if (commitStore != null)
          inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
            commitStore,
          ),
        if (foodEstimateRepository != null)
          foodEstimateRepositoryProvider.overrideWithValue(
            foodEstimateRepository,
          ),
        if (plannedEntryRepository != null)
          plannedEntryRepositoryProvider.overrideWithValue(
            plannedEntryRepository,
          ),
        if (now != null) clockProvider.overrideWithValue(() => now),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          if (inventoryController != null) {
            ref.watch(inventoryItemsControllerProvider);
          }
          return MaterialApp.router(
            routerConfig: router,
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(
    router
        .push<Object?>(AppRoutes.homeProductSearchHub)
        .then((result) => onPagePopped?.call(result)),
  );
  await tester.pumpAndSettle();
  await _pumpKeyboardDelay(tester);
}

/// Taps the arrow of the plan button, picks April [days] of 2026 in its sheet
/// and plans them.
Future<void> _planOnDays(WidgetTester tester, List<int> days) async {
  expect(find.byKey(EatPagePlanButton.planDaysKey), findsOneWidget);
  await tester.tap(find.byKey(EatPagePlanButton.planDaysKey));
  await tester.pumpAndSettle();
  for (final day in days) {
    final cell = find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 4, day)));
    await tester.ensureVisible(cell);
    await tester.tap(cell);
    await tester.pump();
  }
  await tester.tap(find.byKey(EatPlanDaysSheet.confirmKey));
  await tester.pumpAndSettle();
}

Future<void> _pumpKeyboardDelay(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

Future<void> _searchFor(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(_searchFieldKey), query);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

bool _searchFieldHasFocus(WidgetTester tester) {
  final field = tester.widget<EditableText>(
    find.descendant(
      of: find.byKey(_searchFieldKey),
      matching: find.byType(EditableText),
    ),
  );
  return field.focusNode.hasFocus;
}

const _mealFoodArgs = ProductSearchHubRouteArgs(
  mode: ProductSearchHubMode.mealFood,
  initialIntent: ProductSearchHubInitialIntent.search,
);

ProductSearchHubRouteArgs _diaryArgs({
  ProductSearchHubInitialIntent initialIntent =
      ProductSearchHubInitialIntent.search,
}) {
  return ProductSearchHubRouteArgs.diary(
    initialIntent: initialIntent,
    preselectedMealType: MealType.lunch,
    preselectedLoggedAt: DateTime(2026, 4, 13, 12),
  );
}

_MockFirebaseAuth _signedInAuth() {
  final firebaseAuth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => firebaseAuth.currentUser).thenReturn(user);
  return firebaseAuth;
}

void main() {
  testWidgets('an empty start shows the quiet line without a heading', (
    tester,
  ) async {
    await _pumpHarness(tester);

    expect(find.text('Fill up your stock'), findsOneWidget);
    expect(find.byKey(_searchFieldKey), findsOneWidget);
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
    expect(find.text('Recent'), findsNothing);
    expect(
      find.byKey(const Key('product_search_hub_recently_selected_empty_state')),
      findsOneWidget,
    );
  });

  testWidgets('the diary field asks what was eaten', (tester) async {
    await _pumpHarness(tester, args: const ProductSearchHubRouteArgs.diary());

    expect(find.text('Search foods'), findsOneWidget);
  });

  testWidgets('the field of a receipt line asks what it is', (tester) async {
    await _pumpHarness(
      tester,
      args: ProductSearchHubRouteArgs.selection(
        item: _item(id: 'item-1', name: 'Milk', ocrName: 'MILK 1L'),
      ),
    );

    expect(find.text('What is MILK 1L?'), findsOneWidget);
  });

  testWidgets('the field of "Produkt wechseln" asks which product it is', (
    tester,
  ) async {
    await _pumpHarness(
      tester,
      args: ProductSearchHubRouteArgs.selection(
        item: _item(id: 'item-1', name: 'Milk', ocrName: 'MILK 1L'),
        replacesProduct: true,
      ),
    );

    expect(find.text('Replace with what?'), findsOneWidget);
    expect(find.text('What is MILK 1L?'), findsNothing);
  });

  testWidgets('renders recently selected products', (tester) async {
    await _pumpHarness(
      tester,
      recentItems: [
        _item(
          id: 'recent-yogurt',
          name: 'Greek yogurt',
          brand: 'Dairy Co',
          weight: '500 g',
        ),
      ],
    );

    expect(
      find.byKey(const Key('search_row_recent_recent-yogurt')),
      findsOneWidget,
    );
    // K50: the package size stands behind the name, "Greek yogurt · 500 g".
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! Text) return false;
        final plain = (widget.data ?? widget.textSpan?.toPlainText() ?? '')
            .replaceAll(RegExp('[\u00A0\u202F]'), ' ');
        return plain.startsWith('Greek yogurt') && plain.endsWith(' · 500 g');
      }),
      findsOneWidget,
    );
  });

  testWidgets('search intent leaves the keyboard closed', (tester) async {
    await _pumpHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
      ),
    );

    expect(_searchFieldHasFocus(tester), isFalse);
  });

  testWidgets('search intent focuses the search field when the route asks for '
      'it', (tester) async {
    await _pumpHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
        autofocusSearchField: true,
      ),
    );

    expect(_searchFieldHasFocus(tester), isTrue);
  });

  testWidgets('launcher intent leaves the keyboard closed', (tester) async {
    await _pumpHarness(tester);

    expect(_searchFieldHasFocus(tester), isFalse);
  });

  testWidgets('back with nothing selected returns to the caller', (
    tester,
  ) async {
    await _pumpRouteHarness(tester, args: _diaryArgs());

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(find.byType(ProductSearchHubPage), findsNothing);
  });

  testWidgets('diary search result opens eat sheet without editor', (
    tester,
  ) async {
    final inventoryController = _RecordingInventoryItemsController();
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      searchResults: [_searchProduct()],
      inventoryController: inventoryController,
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();

    expect(childArgs, isNull);
    expect(inventoryController.addedItems, isEmpty);
    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);
    expect(find.byKey(productSearchHubEatPageEditKey), findsOneWidget);
    // Eating needs no package, so only the nutrition counts as missing.
    expect(find.text('Missing: 3 nutrition values – add'), findsOneWidget);
  });

  testWidgets('diary eat page edits the food and comes back', (tester) async {
    ManualProductSearchRouteArgs? childArgs;
    final edited = InventoryReceiptManualProductResult(
      item: _item(id: 'edited-milk', name: 'Oat milk', weight: '1 l'),
      action: InventoryReceiptManualProductAction.eatNow,
      requiresGlobalPersistence: false,
    );

    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      searchResults: [_searchProduct()],
      childRouteResults: [edited],
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(productSearchHubEatPageEditKey));
    await tester.tap(find.byKey(productSearchHubEatPageEditKey));
    await tester.pumpAndSettle();

    expect(childArgs?.flow, ManualProductSearchChildFlow.editor);
    // "Bearbeiten" edits the picked food: "Fertig" or "Änderungen speichern".
    expect(childArgs?.isEdit, isTrue);

    await tester.tap(find.byKey(const Key('return_child_result')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);
    expect(find.text('Oat milk'), findsWidgets);
  });

  testWidgets('diary created product log-only save closes the page', (
    tester,
  ) async {
    final inventoryController = _SuccessfulInventoryItemsController();

    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      childRouteResults: [_diaryEatResult()],
      inventoryController: inventoryController,
      firebaseAuth: _signedInAuth(),
      commitStore: const _SuccessfulInventoryCalorieEntryCommitStore(),
    );

    await tester.tap(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('return_child_result')));
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(inventoryController.addedItems, hasLength(1));
  });

  testWidgets('back on the eat page reopens the editor of a created product', (
    tester,
  ) async {
    final childArgs = <ManualProductSearchRouteArgs>[];

    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      childRouteResults: [_diarySheetResult(id: 'created-item', name: 'Skyr')],
      inventoryController: _SuccessfulInventoryItemsController(),
      firebaseAuth: _signedInAuth(),
      commitStore: const _SuccessfulInventoryCalorieEntryCommitStore(),
      onChildRouteArgs: childArgs.add,
    );

    await tester.tap(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('return_child_result')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('product search child route'), findsOneWidget);
    expect(childArgs.last.flow, ManualProductSearchChildFlow.editor);
    // The product is not created yet, so the editor still creates it.
    expect(childArgs.last.isEdit, isFalse);
    expect(childArgs.last.item.id, 'created-item');
    expect(childArgs.last.item.name, 'Skyr');
  });

  for (final (mode, args) in [
    ('diary', _diaryArgs()),
    ('meal food', _mealFoodArgs),
  ]) {
    testWidgets('$mode: back on the eat page keeps an edit of a created '
        'product', (tester) async {
      final childArgs = <ManualProductSearchRouteArgs>[];

      await _pumpRouteHarness(
        tester,
        args: args,
        childRouteResults: [
          _diarySheetResult(id: 'created-item', name: 'Skyr'),
          _diarySheetResult(id: 'created-item', name: 'Skyr natur'),
        ],
        inventoryController: _SuccessfulInventoryItemsController(),
        firebaseAuth: _signedInAuth(),
        commitStore: const _SuccessfulInventoryCalorieEntryCommitStore(),
        onChildRouteArgs: childArgs.add,
      );

      await tester.tap(
        find.byKey(const Key('product_search_hub_search_create_own_action')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return_child_result')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(productSearchHubEatPageEditKey));
      await tester.tap(find.byKey(productSearchHubEatPageEditKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return_child_result')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('product search child route'), findsOneWidget);
      expect(childArgs.last.item.name, 'Skyr natur');
    });
  }

  testWidgets('a diary food logs once and closes back to the diary', (
    tester,
  ) async {
    final inventoryController = _SuccessfulInventoryItemsController();

    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      searchResults: [_searchProduct()],
      inventoryController: inventoryController,
      firebaseAuth: _signedInAuth(),
      commitStore: const _SuccessfulInventoryCalorieEntryCommitStore(),
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();

    // One food per pick (#519): the eat page has no "+ Mehr".
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_add_more_button')),
      findsNothing,
    );
    final confirm = find.byKey(
      const Key('inventory_item_amount_dialog_confirm_button'),
    );
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('selection mode returns the edited product to the caller', (
    tester,
  ) async {
    Object? poppedResult;
    final editedResult = _diarySheetResult(id: 'picked-item', name: 'Milk');

    await _pumpRouteHarness(
      tester,
      args: ProductSearchHubRouteArgs.selection(
        item: _item(id: 'receipt-item', name: 'Milk'),
      ),
      searchResults: [_searchProduct()],
      childRouteResults: [editedResult],
      onPagePopped: (result) => poppedResult = result,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('return_child_result')));
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(poppedResult, same(editedResult));
  });

  testWidgets('inventory search result opens the Vorrat page first', (
    tester,
  ) async {
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
      ),
      searchResults: [_searchProduct()],
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryStockAddPage), findsOneWidget);
    expect(find.text('product search child route'), findsNothing);
    // Without offersEatInstead, as for a cooking ingredient, it only stores.
    expect(find.byKey(EatPageScaffold.diaryButtonKey), findsNothing);

    await tester.ensureVisible(find.byKey(InventoryStockAddPage.increaseKey));
    await tester.tap(find.byKey(InventoryStockAddPage.increaseKey));
    await tester.pump();
    expect(find.text('Add to stock (2 packages)'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('eat_item_action_edit')));
    await tester.tap(find.byKey(const Key('eat_item_action_edit')));
    await tester.pumpAndSettle();

    expect(find.text('product search child route'), findsOneWidget);
    expect(childArgs?.flow, ManualProductSearchChildFlow.editor);
    expect(childArgs?.isEdit, isTrue);
  });

  testWidgets('a stored product closes the hub back to the Vorrat', (
    tester,
  ) async {
    final controller = _RecordingInventoryItemsController();
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
        offersEatInstead: true,
      ),
      searchResults: [_searchProduct()],
      inventoryController: controller,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(InventoryStockAddPage.confirmKey));
    await tester.tap(find.byKey(InventoryStockAddPage.confirmKey));
    await tester.pumpAndSettle();

    // One confirmation per food (#532): no selection waits for more.
    expect(controller.addedItems, hasLength(1));
    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('the Vorrat page eats the product instead from its diary icon', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
        offersEatInstead: true,
      ),
      searchResults: [_searchProduct()],
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    expect(find.byKey(EatPageScaffold.planButtonKey), findsOneWidget);

    await tester.tap(find.byKey(EatPageScaffold.diaryButtonKey));
    await tester.pumpAndSettle();

    // The eat page opens; it offers no way back into the Vorrat.
    expect(find.byType(InventoryStockAddPage), findsNothing);
    expect(find.byType(InventoryItemEatSheetBody), findsOneWidget);
    expect(find.byKey(EatPageScaffold.storeButtonKey), findsNothing);
    // It ends like one eaten food, so it adds no more.
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_add_more_button')),
      findsNothing,
    );
  });

  testWidgets('the Vorrat page stores the packages and plans them from its '
      'plan icon', (tester) async {
    final controller = _RecordingInventoryItemsController();
    final plans = FakePlannedEntryRepository();
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
        offersEatInstead: true,
      ),
      searchResults: [_searchProduct()],
      inventoryController: controller,
      firebaseAuth: _signedInAuth(),
      plannedEntryRepository: plans,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(InventoryStockAddPage.increaseKey));
    await tester.tap(find.byKey(InventoryStockAddPage.increaseKey));
    await tester.pump();
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // The eat page plans the food, also for today.
    expect(find.byType(InventoryItemEatSheetBody), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(
          const Key('inventory_item_amount_dialog_confirm_button'),
        ),
        matching: find.text('Plan'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
    );
    await tester.pumpAndSettle();

    // Both picked packages go into the Vorrat (#946), and the plan eats from
    // them on its day. The eat page starts on one package, not on both.
    final stored = controller.addedItems.single;
    expect(stored.quantity, 2);
    expect(stored.currentAmount, 200);
    expect(plans.plans.single.sourceInventoryItemId, stored.id);
    expect(plans.plans.single.sourceInventoryAmountToRestore, 100);
    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('a day before today on the plan eat page eats from the stored '
      'packages', (tester) async {
    final controller = _RecordingInventoryItemsController();
    final commits = _RecordingInventoryCalorieEntryCommitStore();
    final plans = FakePlannedEntryRepository();
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
        offersEatInstead: true,
      ),
      searchResults: [_searchProduct()],
      inventoryController: controller,
      firebaseAuth: _signedInAuth(),
      commitStore: commits,
      plannedEntryRepository: plans,
      now: DateTime(2026, 9, 26, 12),
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('25').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
    );
    await tester.pumpAndSettle();

    final stored = controller.addedItems.single;
    expect(plans.plans, isEmpty);
    expect(commits.entries.single.loggedAt.day, 25);
    expect(commits.itemIds.single, stored.id);
  });

  testWidgets('the Vorrat page names a missing package size and opens the '
      'editor from it', (tester) async {
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
      ),
      searchResults: [_searchProduct(packageWeight: null)],
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();

    expect(
      find.text('Missing: Package size, 3 nutrition values – add'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(EatMissingValuesHint.buttonKey));
    await tester.pumpAndSettle();

    expect(find.text('product search child route'), findsOneWidget);
    expect(childArgs?.flow, ManualProductSearchChildFlow.editor);
    expect(childArgs?.isEdit, isTrue);
  });

  testWidgets('meal food search result opens the eat page, not the editor', (
    tester,
  ) async {
    Object? poppedResult;
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: _mealFoodArgs,
      searchResults: [_searchProduct()],
      onChildRouteArgs: (args) => childArgs = args,
      onPagePopped: (result) => poppedResult = result,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();

    expect(childArgs, isNull);
    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);
    expect(find.byKey(productSearchHubEatPageEditKey), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('eat_page_amount_field')),
      '150',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(poppedResult, isA<InventoryMealFoodPick>());
    final pick = poppedResult! as InventoryMealFoodPick;
    expect(pick.result.item.name, 'Search Milk');
    expect(pick.request.inventoryAmount, 150);
  });

  testWidgets('a recent item picked for a meal gets a new id', (tester) async {
    Object? poppedResult;
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs(
        mode: ProductSearchHubMode.mealFood,
      ),
      recentItems: [
        _itemWithNutrition(
          id: 'stock-quark',
          name: 'Quark',
        ).copyWith(origin: InventoryItemOrigin.manualAdd),
      ],
      onPagePopped: (result) => poppedResult = result,
    );

    await tester.tap(find.byKey(const Key('search_row_recent_stock-quark')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
    );
    await tester.pumpAndSettle();

    final pick = poppedResult! as InventoryMealFoodPick;
    expect(pick.result.item.name, 'Quark');
    expect(pick.result.item.id, isNot('stock-quark'));
  });

  group('meal food without a recipe ingredient', () {
    // A pack of six counts in pieces, as "6 Stück" sets it.
    InventoryItem eggs({double? pieceWeight}) => InventoryItem.create(
      id: 'stock-eggs',
      name: 'Eggs',
      entryDate: DateTime.utc(2026),
      storeName: 'Store',
      quantity: 1,
      weight: '6 Stück',
      initialAmount: 6000,
      currentAmount: 6000,
      amountScale: inventoryPieceAmountScale,
      origin: InventoryItemOrigin.manualAdd,
      amountUnit: InventoryAmountUnit.piece,
      servingQuantity: pieceWeight,
      servingQuantityUnit: pieceWeight == null ? null : 'g',
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 140,
        per100Carbs: 1,
        per100Protein: 12,
        per100Fat: 10,
      ),
    );

    Future<Object?> pickEggs(
      WidgetTester tester, {
      required ProductSearchHubRouteArgs args,
      InventoryItem? item,
    }) async {
      Object? poppedResult;
      await _pumpRouteHarness(
        tester,
        args: args,
        recentItems: [item ?? eggs()],
        onPagePopped: (result) => poppedResult = result,
      );
      await tester.tap(find.byKey(const Key('search_row_recent_stock-eggs')));
      // The count wheel of the page never settles.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return () => poppedResult;
    }

    String pieceWeightText(WidgetTester tester) => tester
        .widget<TextField>(find.byKey(const Key('eat_page_amount_field')))
        .controller!
        .text;

    testWidgets('a meal food without an ingredient has no prefill and asks '
        'what is eaten', (tester) async {
      await pickEggs(
        tester,
        args: const ProductSearchHubRouteArgs(
          mode: ProductSearchHubMode.mealFood,
          pieceWeight: 60,
        ),
      );

      expect(find.text('How much of it do you have at home?'), findsNothing);
      expect(pieceWeightText(tester), isNot('60'));
    });
  });

  testWidgets('meal food eat page edits the food and comes back', (
    tester,
  ) async {
    ManualProductSearchRouteArgs? childArgs;
    final edited = InventoryReceiptManualProductResult(
      item: _item(id: 'edited-milk', name: 'Oat milk', weight: '1 l'),
      action: InventoryReceiptManualProductAction.addToInventory,
      requiresGlobalPersistence: false,
    );

    await _pumpRouteHarness(
      tester,
      args: _mealFoodArgs,
      searchResults: [_searchProduct()],
      childRouteResults: [edited],
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(productSearchHubEatPageEditKey));
    await tester.tap(find.byKey(productSearchHubEatPageEditKey));
    await tester.pumpAndSettle();

    expect(childArgs?.flow, ManualProductSearchChildFlow.editor);
    // "Bearbeiten" edits the picked food: "Fertig" or "Änderungen speichern".
    expect(childArgs?.isEdit, isTrue);

    await tester.tap(find.byKey(const Key('return_child_result')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);
    expect(find.text('Oat milk'), findsWidgets);
  });

  testWidgets('AI initial intent shows the AI page without the search', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.ai,
      ),
    );

    expect(find.byType(ManualProductAiSearchPage), findsOneWidget);
    expect(find.byKey(_searchFieldKey), findsNothing);
    expect(find.text('product search child route'), findsNothing);
  });

  testWidgets('the food from the AI intent goes back to the caller', (
    tester,
  ) async {
    Object? poppedResult;
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs(
        mode: ProductSearchHubMode.selection,
        initialIntent: ProductSearchHubInitialIntent.ai,
      ),
      foodEstimateRepository: _FakeFoodEstimateRepository(),
      onPagePopped: (result) => poppedResult = result,
    );

    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Apfel',
    );
    await tester.pump();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to stock'));
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(poppedResult, isA<InventoryReceiptManualProductResult>());
    expect(
      (poppedResult! as InventoryReceiptManualProductResult).item.name,
      'Apfel',
    );
  });

  testWidgets('"Add to stock" on the AI page stores without a second page', (
    tester,
  ) async {
    final controller = _RecordingInventoryItemsController();
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.ai,
        offersEatInstead: true,
      ),
      inventoryController: controller,
      foodEstimateRepository: _FakeFoodEstimateRepository(),
    );

    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Apfel',
    );
    await tester.pump();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to stock'));
    await tester.pumpAndSettle();

    // The AI page was the confirmation; the Vorrat page does not follow.
    expect(find.byType(InventoryStockAddPage), findsNothing);
    expect(controller.addedItems.map((item) => item.name), ['Apfel']);
  });

  testWidgets('the AI page in the Vorrat eats the food from its diary icon', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.ai,
        offersEatInstead: true,
      ),
      inventoryController: _SuccessfulInventoryItemsController(),
      firebaseAuth: _signedInAuth(),
      commitStore: const _SuccessfulInventoryCalorieEntryCommitStore(),
      foodEstimateRepository: _FakeFoodEstimateRepository(),
    );

    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Apfel',
    );
    await tester.pump();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatPageScaffold.diaryButtonKey));
    await tester.pumpAndSettle();

    // The food is eaten like one from the diary; no Vorrat page follows.
    expect(find.byType(InventoryStockAddPage), findsNothing);
    expect(find.text('caller'), findsOneWidget);
    expect(find.textContaining('is in stock'), findsNothing);
  });

  testWidgets('the AI page in the Vorrat stores the food and plans it from '
      'there with its plan icon', (tester) async {
    final controller = _RecordingInventoryItemsController();
    final plans = FakePlannedEntryRepository();
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.ai,
        offersEatInstead: true,
      ),
      inventoryController: controller,
      firebaseAuth: _signedInAuth(),
      plannedEntryRepository: plans,
      foodEstimateRepository: _FakeFoodEstimateRepository(),
    );

    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Apfel',
    );
    await tester.pump();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await tester.pumpAndSettle();
    // "Planen" plans at once for the day at the top, with no day picker.
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);

    // Like the Vorrat page (#946): the food goes into the Vorrat, and the
    // plan eats from it on its day.
    final stored = controller.addedItems.single;
    expect(plans.plans.single.sourceInventoryItemId, stored.id);
    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('the AI page in the Vorrat plans several days from its arrow', (
    tester,
  ) async {
    final controller = _RecordingInventoryItemsController();
    final plans = FakePlannedEntryRepository();
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.ai,
        offersEatInstead: true,
      ),
      inventoryController: controller,
      firebaseAuth: _signedInAuth(),
      plannedEntryRepository: plans,
      foodEstimateRepository: _FakeFoodEstimateRepository(),
      now: DateTime(2026, 4, 13, 12),
    );

    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Apfel',
    );
    await tester.pump();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await tester.pumpAndSettle();
    await _planOnDays(tester, [14, 16]);

    final stored = controller.addedItems.single;
    expect([for (final plan in plans.plans) plan.loggedAt.day], [14, 16]);
    expect(
      plans.plans.map((plan) => plan.sourceInventoryItemId),
      everyElement(stored.id),
    );
    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('the diary eat page of a searched food plans several days from '
      'its arrow', (tester) async {
    final plans = FakePlannedEntryRepository();
    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      searchResults: [_searchProduct()],
      inventoryController: _RecordingInventoryItemsController(),
      firebaseAuth: _signedInAuth(),
      plannedEntryRepository: plans,
      now: DateTime(2026, 4, 13, 12),
    );

    await _searchFor(tester, 'Milk');
    await tester.tap(find.byKey(const Key('search_row_hit_4006381333931')));
    await tester.pumpAndSettle();
    await _planOnDays(tester, [14, 15]);

    expect([for (final plan in plans.plans) plan.loggedAt.day], [14, 15]);
    expect(
      plans.plans.map((plan) => plan.mealType),
      everyElement(MealType.lunch),
    );
    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('cancelled AI initial intent returns to the caller', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.ai,
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('barcode initial intent opens barcode scanner sheet', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.barcode,
      ),
    );

    expect(find.text('Scan barcode'), findsOneWidget);
  });

  testWidgets('cancelled barcode initial intent returns to the caller', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.barcode,
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
  });

  testWidgets('diary recent product opens recent item flow', (tester) async {
    ManualProductSearchRouteArgs? childArgs;
    final inventoryController = _SuccessfulInventoryItemsController();

    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      recentItems: [
        _item(id: 'recent-yogurt', name: 'Greek yogurt', weight: '500 g'),
      ],
      inventoryController: inventoryController,
      onChildRouteArgs: (args) => childArgs = args,
    );

    await tester.tap(find.byKey(const Key('search_row_recent_recent-yogurt')));
    await tester.pumpAndSettle();

    // Without nutrition the recent item opens its editor, not a copy.
    expect(childArgs?.initialRecentItem?.id, 'recent-yogurt');
    expect(childArgs?.initialInfoMessage, isNull);
    expect(inventoryController.addedItems, isEmpty);
  });

  testWidgets('create action opens an empty editor form', (tester) async {
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
      ),
      searchResults: [_searchProduct()],
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Custom Skyr');
    await tester.tap(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
    );
    await tester.pumpAndSettle();

    expect(childArgs?.flow, ManualProductSearchChildFlow.editor);
    expect(childArgs?.item.name, isEmpty);
    expect(childArgs?.item.barcode, isEmpty);
    expect(childArgs?.selectedProduct, isNull);
  });

  testWidgets('create action under empty results opens an empty editor form', (
    tester,
  ) async {
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
      ),
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, 'Custom Skyr');
    await tester.tap(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
    );
    await tester.pumpAndSettle();

    expect(childArgs?.flow, ManualProductSearchChildFlow.editor);
    expect(childArgs?.item.name, isEmpty);
  });

  testWidgets('create action keeps a searched barcode', (tester) async {
    ManualProductSearchRouteArgs? childArgs;

    await _pumpRouteHarness(
      tester,
      args: const ProductSearchHubRouteArgs.inventory(
        initialIntent: ProductSearchHubInitialIntent.search,
      ),
      onChildRouteArgs: (args) => childArgs = args,
    );

    await _searchFor(tester, '4006381333931');
    await tester.tap(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
    );
    await tester.pumpAndSettle();

    expect(childArgs?.item.name, isEmpty);
    expect(childArgs?.item.barcode, '4006381333931');
  });

  testWidgets('search results and recent products have no copy button', (
    tester,
  ) async {
    await _pumpRouteHarness(
      tester,
      args: _diaryArgs(),
      recentItems: [_item(id: 'recent-yogurt', name: 'Greek yogurt')],
      searchResults: [_searchProduct()],
    );

    expect(
      find.byKey(const Key('search_row_recent_recent-yogurt')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.content_copy_rounded), findsNothing);

    await _searchFor(tester, 'Milk');

    expect(
      find.byKey(const Key('search_row_hit_4006381333931')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.content_copy_rounded), findsNothing);
  });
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

class _RecordingInventoryItemsController extends InventoryItemsController {
  final addedItems = <InventoryItem>[];

  @override
  Future<List<InventoryItem>> build() async {
    super.build();
    return const <InventoryItem>[];
  }

  @override
  Future<bool> addItem(InventoryItem item) async {
    addedItems.add(item);
    // Like the real controller, the list shows the item that was added.
    final list = ref.read(inventoryItemsProvider);
    ref.read(inventoryItemsProvider.notifier).publish([...?list.value, item]);
    return true;
  }
}

class _SuccessfulInventoryItemsController
    extends _RecordingInventoryItemsController;

class _SuccessfulInventoryCalorieEntryCommitStore
    implements InventoryCalorieEntryCommitStore {
  const new();

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    return [
      InventoryCalorieEntryCommitResult(
        itemId: pendingConsumptions.single.itemId,
        quantity: 1,
        currentAmount: 400,
      ),
    ];
  }

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> saveEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async => null;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> deleteEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) => throw UnimplementedError();
}

class _RecordingInventoryCalorieEntryCommitStore
    extends _SuccessfulInventoryCalorieEntryCommitStore {
  final entries = <CalorieEntry>[];
  final itemIds = <String>[];

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) {
    entries.add(entry);
    itemIds.addAll(pendingConsumptions.map((pending) => pending.itemId));
    return super.commitEntryAndInventoryItems(
      entry: entry,
      pendingConsumptions: pendingConsumptions,
    );
  }
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

InventoryItem _item({
  required String id,
  required String name,
  String? brand,
  String? weight,
  String? ocrName,
}) {
  return InventoryItem.create(
    id: id,
    name: name,
    ocrName: ocrName,
    brand: brand,
    weight: weight,
    entryDate: DateTime.utc(2026),
    storeName: 'Store',
    quantity: 1,
    origin: InventoryItemOrigin.manualAdd,
  );
}

OffProductSearchResult _searchProduct({
  String code = '4006381333931',
  String name = 'Search Milk',
  String? packageWeight = '100 g',
}) {
  return OffProductSearchResult(
    code: code,
    name: name,
    brand: 'Dairy Co',
    score: 1,
    packageWeight: packageWeight,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 64,
      per100Carbs: 4.8,
      per100Protein: 3.4,
      per100Fat: 3.5,
    ),
  );
}

InventoryReceiptManualProductResult _diaryEatResult() {
  return InventoryReceiptManualProductResult(
    item: _itemWithNutrition(id: 'manual-item', name: 'Search Milk'),
    action: InventoryReceiptManualProductAction.eatNow,
    requiresGlobalPersistence: false,
    skipMissingBarcodePrompt: true,
    eatSelection: EatSelection(
      inventoryAmount: 500,
      loggedAt: DateTime(2026, 4, 13, 12),
      mealType: MealType.lunch,
    ),
  );
}

InventoryReceiptManualProductResult _diarySheetResult({
  required String id,
  required String name,
}) {
  return InventoryReceiptManualProductResult(
    item: _itemWithNutrition(id: id, name: name),
    action: InventoryReceiptManualProductAction.eatNow,
    requiresGlobalPersistence: false,
    skipMissingBarcodePrompt: true,
  );
}

InventoryItem _itemWithNutrition({required String id, required String name}) {
  return InventoryItem.create(
    id: id,
    name: name,
    brand: 'Dairy Co',
    entryDate: DateTime.utc(2026),
    storeName: 'Store',
    quantity: 1,
    weight: '500 g',
    initialAmount: 500,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 64,
      per100Carbs: 4.8,
      per100Protein: 3.4,
      per100Fat: 3.5,
    ),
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
