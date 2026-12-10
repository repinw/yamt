import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/calorie_entry_editor_page.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_item_matcher.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_discard_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_discard_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_combine_pick_page.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/inventory/presentation/models/food_pick_route_args.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_meal_food_pick.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_item_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_detail_sections.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_portions_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_home_shell_top_chrome.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_entry_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_selection_catalog_sliver.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_sort_sheet.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_vorrat_lists.dart';
import '../../../helpers/inventory_item_whole_list_writes.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

class _FakeInventoryDiscardEventRepository
    implements InventoryDiscardEventRepository {
  final List<InventoryDiscardEvent> savedEvents = <InventoryDiscardEvent>[];

  @override
  Future<List<InventoryDiscardEvent>> readAll() async {
    return List<InventoryDiscardEvent>.from(savedEvents);
  }

  @override
  Future<bool> saveEvent(InventoryDiscardEvent event) async {
    savedEvents.add(event);
    return true;
  }

  @override
  Future<bool> deleteEvent(String eventId) async {
    savedEvents.removeWhere((event) => event.id == eventId);
    return true;
  }
}

class _FakeFridgeItemRepository with InventoryItemWholeListWrites {
  new({required this.onReadAll});

  final Future<List<InventoryItem>> Function() onReadAll;
  final StreamController<List<InventoryItem>> _watchController =
      StreamController<List<InventoryItem>>.broadcast();
  List<InventoryItem> _items = const <InventoryItem>[];
  bool _isInitialized = false;

  @override
  Stream<List<InventoryItem>> watchAll() {
    return Stream<List<InventoryItem>>.multi((controller) async {
      final watchSubscription = _watchController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      await _loadItems().then(controller.add, onError: controller.addError);
      controller.onCancel = () {
        unawaited(watchSubscription.cancel());
      };
    });
  }

  @override
  Future<List<InventoryItem>> readAll() {
    return _loadItems();
  }

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    _items = List<InventoryItem>.from(items);
    _isInitialized = true;
    _watchController.add(_items);
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) async {
    _items = [...await _loadItems(), ...items];
    _watchController.add(_items);
    return true;
  }

  Future<void> dispose() {
    return _watchController.close();
  }

  Future<List<InventoryItem>> _loadItems() async {
    if (!_isInitialized) {
      _items = List<InventoryItem>.from(await onReadAll());
      _isInitialized = true;
    }
    return List<InventoryItem>.from(_items);
  }
}

class _RecordingGlobalFoodItemRepository implements GlobalFoodItemRepository {
  final List<GlobalFoodItem> appendedItems = <GlobalFoodItem>[];

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    appendedItems.addAll(items);
    return true;
  }

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    return const <GlobalFoodItem>[];
  }
}

class _RecordingOffProductSearchRepository
    implements OffProductSearchRepository {
  new(this.results);

  final List<OffProductSearchResult> results;
  String? lastQuery;

  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async {
    lastQuery = query;
    return results.take(limit).toList(growable: false);
  }

  @override
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  }) async {
    return results;
  }
}

class _RecordingCommitStore implements InventoryCalorieEntryCommitStore {
  new({this.calorieLog});

  /// Where committed entries land, so a later delete finds them.
  final FakeCalorieLogRepository? calorieLog;
  PendingInventoryConsumption? pendingConsumption;
  List<PendingInventoryConsumption>? pendingConsumptions;
  CalorieEntry? entry;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    this.entry = entry;
    this.pendingConsumptions = pendingConsumptions;
    pendingConsumption = pendingConsumptions.length == 1
        ? pendingConsumptions.single
        : null;
    await calorieLog?.saveEntry(entry);
    return [
      for (final pending in pendingConsumptions)
        InventoryCalorieEntryCommitResult(
          itemId: pending.itemId,
          quantity: 1,
          currentAmount: 1000 - pending.amount,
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
  }) async {
    await calorieLog?.deleteEntry(entry.id);
    return [
      for (final itemId in amountsByItemId.keys)
        InventoryCalorieEntryCommitResult(
          itemId: itemId,
          quantity: 1,
          currentAmount: 1000,
        ),
    ];
  }
}

class _RecordingPreparedMealRepository implements PreparedMealRepository {
  List<PreparedMeal> saved = const <PreparedMeal>[];

  /// Decides the outcome of the next saves; null saves at once.
  Future<bool> Function()? onSave;

  @override
  Stream<List<PreparedMeal>> watchAll() async* {
    yield saved;
  }

  @override
  Future<List<PreparedMeal>> readAll() async => saved;

  @override
  Future<bool> save(PreparedMeal meal) => _saveAll([
    for (final stored in saved)
      if (stored.id != meal.id) stored,
    meal,
  ]);

  @override
  Future<bool> delete(String mealId) => _saveAll([
    for (final stored in saved)
      if (stored.id != mealId) stored,
  ]);

  Future<bool> _saveAll(List<PreparedMeal> meals) async {
    final outcome = onSave;
    if (outcome != null) return await outcome();
    saved = meals;
    return true;
  }

  @override
  Future<List<PreparedMeal>> readAllForChange() => readAll();
}

/// Fakes the repositories the eat service writes to, signed in.
List<Override> _eatServiceOverrides() {
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final calorieLog = FakeCalorieLogRepository();
  addTearDown(calorieLog.dispose);
  return [
    firebaseAuthProvider.overrideWithValue(auth),
    calorieLogRepositoryProvider.overrideWithValue(calorieLog),
    inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
      _RecordingCommitStore(),
    ),
  ];
}

/// The real store a fake controller staged into, and what it reserved.
class _StageRecord {
  InventoryPendingConsumptionStore? store;
  PendingInventoryConsumption? pending;

  /// Whether the reservation is gone from the store again.
  bool get isReleased => store!.pendingConsumptionById(pending!.id) == null;
}

class _DelayedStageInventoryItemsController extends InventoryItemsController {
  new({
    required this._initialItems,
    required this._waitForStage,
    this.onStageStarted,
  });

  final List<InventoryItem> _initialItems;
  final Future<void> Function() _waitForStage;
  final VoidCallback? onStageStarted;

  /// The real store and what this controller reserved in it.
  final record = _StageRecord();

  @override
  Future<PendingInventoryConsumption?> stagePendingConsumption(
    String itemId,
    int amount,
  ) async {
    final store = ref.read(inventoryPendingConsumptionStoreProvider);
    record.store = store;
    onStageStarted?.call();
    await _waitForStage();
    final item = _initialItems.firstWhere((item) => item.id == itemId);
    return record.pending = store.stage(item, amount);
  }
}

class _RecordingInventoryItemsController extends InventoryItemsController {
  new({required this._initialItems});

  final List<InventoryItem> _initialItems;

  /// The real store and what this controller reserved in it.
  final record = _StageRecord();

  @override
  Future<PendingInventoryConsumption?> stagePendingConsumption(
    String itemId,
    int amount,
  ) async {
    final store = ref.read(inventoryPendingConsumptionStoreProvider);
    record.store = store;
    final item = _initialItems.firstWhere((item) => item.id == itemId);
    return record.pending = store.stage(item, amount);
  }
}

InventoryItem _item(
  String id, {
  String? brand,
  String? name,
  String? ocrName,
  String? receiptId,
  DateTime? receiptDate,
  int quantity = 2,
  int initialQuantity = 2,
  String? weight,
  int initialAmount = 0,
  int currentAmount = 0,
  InventoryAmountUnit? amountUnit,
}) {
  return InventoryItem.create(
    id: id,
    name: name ?? 'Milk',
    entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
    storeName: 'Store',
    quantity: quantity,
    initialQuantity: initialQuantity,
    unitPrice: 1,
    weight: weight,
    initialAmount: initialAmount,
    currentAmount: currentAmount,
    amountUnit: amountUnit,
    brand: brand,
    ocrName: ocrName,
    receiptId: receiptId,
    receiptDate: receiptDate,
  );
}

InventoryItem _itemWithNutrition(
  String id, {
  int initialAmount = 1000,
  int currentAmount = 1000,
  String name = 'Milk',
}) {
  return InventoryItem.create(
    id: id,
    globalFoodItemId: 'off-4061458029995',
    name: name,
    brand: 'Acme',
    barcode: '4061458029995',
    imageUrl: 'https://example.com/milk.png',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 64,
      per100Protein: 3.3,
      per100Carbs: 4.8,
      per100Fat: 3.5,
    ),
    entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    unitPrice: 1,
    weight: '1000g',
    initialAmount: initialAmount,
    currentAmount: currentAmount,
    amountUnit: InventoryAmountUnit.gram,
  );
}

InventoryItem _amountItemWithoutNutrition(String id) {
  return InventoryItem.create(
    id: id,
    name: 'Milk',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    unitPrice: 1,
    weight: '1000g',
    initialAmount: 1000,
    currentAmount: 1000,
    amountUnit: InventoryAmountUnit.gram,
  );
}

ShoppingListItem _shoppingItem(
  String id, {
  required String name,
  String? brand,
  int quantity = 1,
}) {
  final normalizedName = name.trim().toLowerCase();
  final normalizedBrand = (brand ?? '').trim().toLowerCase();
  return ShoppingListItem(
    id: id,
    name: name,
    brand: brand,
    normalizedName: normalizedName,
    normalizedBrand: normalizedBrand,
    quantity: quantity,
    estimatedUnitPrice: 1,
  );
}

Future<void> _pumpTestApp(
  WidgetTester tester,
  InventoryItemRepository repository, {
  List<Override> overrides = const <Override>[],
  GoRoute? calorieEntryRoute,
  List<GoRoute> extraRoutes = const <GoRoute>[],
  InventoryDiscardEventRepository? discardEventRepository,
  bool includeHomeShellChrome = false,
  Widget Function(Widget child)? shellBuilder,
  ValueListenable<String?>? openMealId,
  Widget? header,
}) async {
  final routes = <RouteBase>[
    GoRoute(
      path: AppRoutes.root,
      builder: (context, state) {
        final page = openMealId == null
            ? InventoryPage(
                includeHomeShellChrome: includeHomeShellChrome,
                header: header,
              )
            : ValueListenableBuilder<String?>(
                valueListenable: openMealId,
                builder: (context, id, _) => InventoryPage(
                  includeHomeShellChrome: includeHomeShellChrome,
                  openMealId: id,
                  header: header,
                ),
              );
        if (shellBuilder == null) {
          return Scaffold(body: page);
        }
        return shellBuilder(page);
      },
    ),
  ];
  if (calorieEntryRoute != null) {
    routes.add(calorieEntryRoute);
  }
  routes.addAll(extraRoutes);
  final router = GoRouter(routes: routes);
  final container = ProviderContainer(
    overrides: <Override>[
      inventoryItemRepositoryProvider.overrideWithValue(repository),
      inventoryDiscardEventRepositoryProvider.overrideWithValue(
        discardEventRepository ?? _FakeInventoryDiscardEventRepository(),
      ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  // The app keeps the writers warm, so their undo state outlives a tap.
  container
    ..listen(inventoryItemsControllerProvider, (_, _) {})
    ..listen(preparedMealsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

Finder _stockLabel(String text) => find.text(text, findRichText: true);

Future<void> _scrollUntilVisible(WidgetTester tester, Finder finder) async {
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _scrollUntilVisible(tester, finder);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _tapInventoryRowAction(WidgetTester tester, String action) async {
  final key = switch (action) {
    'Edit' => 'eat_item_action_edit',
    'Swap candidate' => 'eat_item_action_replace',
    'Shopping list' => 'eat_item_action_shopping_list',
    _ => throw ArgumentError.value(action),
  };
  await _tapVisible(tester, find.byKey(Key(key)));
}

/// Taps the hub's trash button, which removes the item ("Aussortieren").
Future<void> _tapRemoveButton(WidgetTester tester) async {
  await _tapVisible(tester, find.byKey(EatPageScaffold.deleteButtonKey));
}

Future<void> _openItemHub(WidgetTester tester) async {
  await _tapVisible(tester, find.byType(InventoryEntryRow).first);
}

const _usedUpShoppingListButton = Key(
  'inventory_item_hub_shopping_list_button',
);

Future<void> _openInventoryFilters(WidgetTester tester) async {
  await _tapVisible(
    tester,
    find.byKey(const Key('inventory_list_sort_button')),
  );
}

Future<void> _closeInventorySortSheet(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(InventorySortSheet))).pop();
  await tester.pumpAndSettle();
}

Future<void> _groupInventoryByReceipt(WidgetTester tester) async {
  await _openInventoryFilters(tester);
  await _tapVisible(tester, find.byKey(InventorySortSheet.groupByReceiptKey));
  await _closeInventorySortSheet(tester);
}

Future<void> _toggleFullyConsumedFilter(WidgetTester tester) async {
  await _openInventoryFilters(tester);
  await _tapVisible(tester, find.byKey(InventorySortSheet.hideConsumedKey));
  await _closeInventorySortSheet(tester);
}

Future<void> _tapAmountDialogConfirm(WidgetTester tester) async {
  // Remove dialogs open over the hub, whose log button shares the key.
  final confirmButton = find
      .byKey(const Key('inventory_item_amount_dialog_confirm_button'))
      .last;
  await tester.ensureVisible(confirmButton);
  await tester.tap(confirmButton);
  await tester.pumpAndSettle();
}

PreparedMeal _bowl({num remainingPortions = 1}) {
  final milk = _itemWithNutrition('a');
  return PreparedMeal(
    id: 'bowl',
    name: 'Milk bowl',
    totalPortions: 1,
    remainingPortions: remainingPortions,
    totalKcal: 128,
    totalProtein: 6.6,
    totalCarbs: 9.6,
    totalFat: 7,
    createdAt: DateTime(2026, 9),
    updatedAt: DateTime(2026, 9),
    components: <PreparedMealComponent>[
      PreparedMealComponent(
        inventoryItemId: 'a',
        name: 'Milk',
        brand: 'Acme',
        imageUrl: null,
        usedAmount: 200,
        usedUnit: InventoryAmountUnit.gram,
        totalKcal: 128,
        totalProtein: 6.6,
        totalCarbs: 9.6,
        totalFat: 7,
        sourceItemSnapshot: milk,
      ),
    ],
  );
}

Future<_RecordingPreparedMealRepository> _openMealEditor(
  WidgetTester tester,
  PreparedMeal meal,
) async {
  final repository = _FakeFridgeItemRepository(
    onReadAll: () async => <InventoryItem>[
      _itemWithNutrition('a', currentAmount: 800),
      _itemWithNutrition('b', name: 'Oats'),
    ],
  );
  addTearDown(repository.dispose);
  final mealRepository = _RecordingPreparedMealRepository()..saved = [meal];
  await _pumpTestApp(
    tester,
    repository,
    overrides: <Override>[
      preparedMealRepositoryProvider.overrideWithValue(mealRepository),
    ],
  );
  await tester.pumpAndSettle();
  await _tapVisible(tester, find.text('Milk bowl'));
  await _tapVisible(tester, find.byKey(const Key('eat_meal_action_edit')));
  return mealRepository;
}

void main() {
  group('InventoryPage openMealId', () {
    const detailKey = Key('eat_meal_action_edit');

    Future<void> pump(
      WidgetTester tester,
      ValueNotifier<String?> openMealId,
      List<PreparedMeal> meals,
    ) async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
      );
      addTearDown(repository.dispose);
      final mealRepository = _RecordingPreparedMealRepository()..saved = meals;
      await _pumpTestApp(
        tester,
        repository,
        openMealId: openMealId,
        overrides: <Override>[
          preparedMealRepositoryProvider.overrideWithValue(mealRepository),
        ],
      );
      await tester.pumpAndSettle();
    }

    Future<void> closeDetail(WidgetTester tester) async {
      Navigator.of(tester.element(find.byKey(detailKey))).pop();
      await tester.pumpAndSettle();
    }

    testWidgets('opens the page of the meal once, not again on a rebuild', (
      tester,
    ) async {
      final id = ValueNotifier<String?>('bowl');
      addTearDown(id.dispose);
      await pump(tester, id, [_bowl()]);

      expect(find.byKey(detailKey), findsOneWidget);

      await closeDetail(tester);
      expect(find.byKey(detailKey), findsNothing);

      // A rebuild of the page with the same id does not open it again.
      id.value = 'bowl';
      await tester.pumpAndSettle();
      tester.element(find.byType(InventoryPage)).markNeedsBuild();
      await tester.pumpAndSettle();
      expect(find.byKey(detailKey), findsNothing);
    });

    testWidgets('opens nothing for an unknown meal id', (tester) async {
      final id = ValueNotifier<String?>('gone');
      addTearDown(id.dispose);
      await pump(tester, id, [_bowl()]);

      expect(find.byKey(detailKey), findsNothing);
      expect(find.text('Milk bowl'), findsOneWidget);
    });

    testWidgets('opens nothing without an id, and a new id opens its meal', (
      tester,
    ) async {
      final id = ValueNotifier<String?>(null);
      addTearDown(id.dispose);
      await pump(tester, id, [_bowl()]);
      expect(find.byKey(detailKey), findsNothing);

      id.value = 'bowl';
      await tester.pumpAndSettle();

      expect(find.byKey(detailKey), findsOneWidget);
    });
  });

  testWidgets('shows empty state when repository has no items', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => const <InventoryItem>[],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No items in your fridge yet. Scan a receipt or add foods manually.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the header sits on the stock list, not on the history', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      header: const Text('header notice'),
    );
    await tester.pumpAndSettle();

    expect(find.text('header notice'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();

    expect(find.text('header notice'), findsNothing);
  });

  testWidgets('without a header the stock list shows no notice', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();

    expect(find.text('header notice'), findsNothing);
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('top bar history action opens the inventory timeline', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => const <InventoryItem>[],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.history_rounded), findsOneWidget);
    expect(find.text('Stock'), findsNothing);

    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();

    expect(find.text('No inventory history yet'), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2_rounded), findsOneWidget);
  });

  testWidgets('empty state card stays above fab overlay chrome', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => const <InventoryItem>[],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      shellBuilder: (child) {
        return Scaffold(
          body: child,
          floatingActionButton: const SizedBox.square(
            key: Key('test_inventory_fab'),
            dimension: 64,
          ),
          bottomNavigationBar: const SizedBox(height: 96),
        );
      },
    );
    await tester.pumpAndSettle();

    final emptyStateText = find.text(
      'No items in your fridge yet. Scan a receipt or add foods manually.',
    );
    final emptyStateCard = find.ancestor(
      of: emptyStateText,
      matching: find.byType(DecoratedBox),
    );
    final fab = find.byKey(const Key('test_inventory_fab'));

    expect(emptyStateCard, findsWidgets);
    expect(
      tester.getRect(emptyStateCard.first).bottom,
      lessThan(tester.getRect(fab).top),
    );
  });

  testWidgets('remove sheets open over the item hub', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', quantity: 3)],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapRemoveButton(tester);
    expect(find.text('Remove item'), findsOneWidget);

    await _tapVisible(tester, find.text('Thrown away'));
    expect(find.text('Why are you throwing this away?'), findsOneWidget);
    expect(find.byType(EatItemActionsCard), findsOneWidget);
  });

  testWidgets('item hub removes its item from a trash button, not from the '
      'item card', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', quantity: 3)],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();
    await _openItemHub(tester);

    final trash = find.byKey(EatPageScaffold.deleteButtonKey);
    expect(trash, findsOneWidget);
    expect(tester.widget<IconButton>(trash).tooltip, 'Remove');
    expect(
      tester.getSemantics(trash),
      isSemantics(tooltip: 'Remove', isButton: true),
    );
    // The card keeps its other lines but no longer lists "Aussortieren".
    expect(find.byKey(const Key('eat_item_action_remove')), findsNothing);
    expect(find.byKey(const Key('eat_item_action_edit')), findsOneWidget);
    expect(find.byKey(const Key('eat_item_action_replace')), findsOneWidget);
    expect(
      find.byKey(const Key('eat_item_action_shopping_list')),
      findsOneWidget,
    );

    await _tapRemoveButton(tester);
    expect(find.text('Remove item'), findsOneWidget);
    expect(find.text('Thrown away'), findsOneWidget);
  });

  testWidgets('a used-up item hub deletes its item from the trash button', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', quantity: 0, initialQuantity: 1),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);
    await _openItemHub(tester);

    expect(find.byKey(_usedUpShoppingListButton), findsOneWidget);
    expect(find.byKey(const Key('eat_item_action_remove')), findsNothing);
    await _tapRemoveButton(tester);
    // Nothing is left to throw away or eat, so only deleting remains.
    expect(find.text('Thrown away'), findsNothing);
    await _tapVisible(tester, find.text('Delete completely'));

    expect(find.byKey(_usedUpShoppingListButton), findsNothing);
    expect(find.text('Item deleted.'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
  });

  testWidgets('renders list items when repository returns data', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', brand: 'Acme')],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Milk'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Milk'));

    expect(find.text('Milk'), findsOneWidget);
    expect(find.textContaining('Acme'), findsOneWidget);
  });

  testWidgets('groups items under one receipt and expands on tap', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', receiptId: 'abc123999'),
        _item('b', name: 'Bread', receiptId: 'abc123999'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _groupInventoryByReceipt(tester);

    expect(find.text('Receipt #abc123'), findsOneWidget);

    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('all items mode shows consolidated rows', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', receiptId: 'abc123999'),
        _item('b', name: 'Bread', receiptId: 'abc123999'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Receipt #abc123'), findsNothing);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('consumption filters hide and show rows in all-items mode', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Apple', quantity: 0),
        _item('b', name: 'Banana'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _scrollUntilVisible(tester, find.text('Banana'));

    expect(find.text('Apple'), findsNothing);
    expect(find.text('Banana'), findsOneWidget);

    await _toggleFullyConsumedFilter(tester);
    await _scrollUntilVisible(tester, find.text('Banana'));

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Banana'), findsOneWidget);

    await _toggleFullyConsumedFilter(tester);
    await _scrollUntilVisible(tester, find.text('Banana'));

    expect(find.text('Apple'), findsNothing);
    expect(find.text('Banana'), findsOneWidget);
  });

  testWidgets('shows amount-based stock label when amount data exists', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item(
          'a',
          quantity: 1,
          weight: '500g',
          initialAmount: 1000,
          currentAmount: 500,
          amountUnit: InventoryAmountUnit.gram,
        ),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _scrollUntilVisible(tester, _stockLabel('500 g'));

    expect(_stockLabel('500 g'), findsOneWidget);
  });

  testWidgets('swap candidate opens picker and persists the selected item', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', ocrName: 'MILCH 3,5%'),
      ],
    );
    final globalRepository = _RecordingGlobalFoodItemRepository();
    final offRepository = _RecordingOffProductSearchRepository(
      <OffProductSearchResult>[
        const OffProductSearchResult(
          code: '4061458029995',
          name: 'Oat Drink',
          brand: 'Oatly',
          packageWeight: '1000 ml',
          score: 34,
        ),
      ],
    );
    final matcher = GlobalFoodItemMatcher(
      offProductSearchRepository: offRepository,
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        globalFoodItemRepositoryProvider.overrideWithValue(globalRepository),
        globalFoodItemMatcherProvider.overrideWithValue(matcher),
      ],
    );
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Milk'));

    await _tapInventoryRowAction(tester, 'Swap candidate');

    expect(find.text('Select product'), findsOneWidget);
    expect(find.text('Oat Drink'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Oat Drink').last);
    await tester.pumpAndSettle();

    final savedItems = await repository.readAll();
    expect(savedItems.single.name, 'Oat Drink');
    expect(savedItems.single.brand, 'Oatly');
    expect(savedItems.single.globalFoodItemId, 'off-4061458029995');
    expect(savedItems.single.weight, '1000 ml');
    expect(savedItems.single.initialAmount, 2000);
    expect(savedItems.single.currentAmount, 2000);
    expect(globalRepository.appendedItems, hasLength(1));
    expect(offRepository.lastQuery, 'MILCH 3,5%');
  });

  testWidgets(
    'swap candidate shows feedback when the item is no longer complete',
    (tester) async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => <InventoryItem>[
          _item('a', name: 'Milk', quantity: 1),
        ],
      );
      addTearDown(repository.dispose);

      await _pumpTestApp(tester, repository);
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.text('Milk'));
      await _tapInventoryRowAction(tester, 'Swap candidate');

      expect(
        find.text(
          'You can swap the candidate only while the item is still fully '
          'available.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('edit action opens the product editor and saves its result', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', name: 'Milk')],
    );
    addTearDown(repository.dispose);
    const saveKey = Key('fake_item_editor_save');

    await _pumpTestApp(
      tester,
      repository,
      extraRoutes: [
        // Stands in for the product editor that the app router builds.
        GoRoute(
          path: AppRoutes.homeInventoryItemEdit,
          builder: (context, state) => Scaffold(
            body: TextButton(
              key: saveKey,
              onPressed: () => context.pop(
                InventoryReceiptManualProductResult(
                  item: _item(
                    state.pathParameters['itemId']!,
                    name: 'Oat milk',
                  ),
                  action: InventoryReceiptManualProductAction.addToInventory,
                ),
              ),
              child: const Text('save'),
            ),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);

    await _tapVisible(tester, find.text('Milk'));
    await tester.pumpAndSettle();
    await _tapInventoryRowAction(tester, 'Edit');
    expect(find.byKey(saveKey), findsOneWidget);

    await tester.tap(find.byKey(saveKey));
    await tester.pumpAndSettle();

    expect(find.text('Oat milk'), findsWidgets);
  });

  testWidgets('remove action can delete item and restore it via undo', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk'),
        _item('b', name: 'Bread'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);

    await _tapVisible(tester, find.text('Milk'));
    await _tapRemoveButton(tester);
    await _tapVisible(tester, find.text('Delete completely'));

    expect(find.text('Item deleted.'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Bread'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Item deleted.'), findsNothing);
    expect(find.text('Undo'), findsNothing);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('delete-from-remove snackbar dismisses itself after timeout', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', name: 'Milk')],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapRemoveButton(tester);
    await _tapVisible(tester, find.text('Delete completely'));

    expect(find.text('Item deleted.'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(find.text('Item deleted.'), findsNothing);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('eat action direct-saves local nutrition', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    final calorieLogRepository = FakeCalorieLogRepository();
    final commitStore = _RecordingCommitStore();
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    final expectedMealType = MealType.defaultForDateTime(DateTime.now());
    addTearDown(repository.dispose);
    addTearDown(calorieLogRepository.dispose);

    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        calorieLogRepositoryProvider.overrideWithValue(calorieLogRepository),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
        firebaseAuthProvider.overrideWithValue(auth),
      ],
    );
    await tester.pumpAndSettle();

    await _scrollUntilVisible(tester, _stockLabel('1000 g'));

    expect(_stockLabel('1000 g'), findsOneWidget);

    await _openItemHub(tester);

    expect(find.text('Nutrition'), findsOneWidget);
    expect(find.text('Milk'), findsWidgets);
    expect(find.textContaining(RegExp('^All ')), findsOneWidget);

    final amountField = find.byKey(const Key('eat_page_amount_field'));
    expect(amountField, findsOneWidget);
    await tester.enterText(amountField, '120');

    await _tapAmountDialogConfirm(tester);

    expect(find.byType(CalorieEntryEditorPage), findsNothing);
    expect(commitStore.pendingConsumption?.amount, 120);
    expect(commitStore.entry?.consumedAmount, 120);
    expect(commitStore.entry?.mealType, expectedMealType);
  });

  testWidgets('item hub adds picked stock items with a default amount', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
        _itemWithNutrition('c', name: 'Rice'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    // The hub closes, and the Vorrat selects its item.
    expect(find.text('1 selected'), findsOneWidget);
    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(tester, find.text('Rice'));
    expect(find.text('3 selected'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    expect(find.byKey(const Key('eat_page_amount_field')), findsNothing);
    expect(find.text('Milk + Oats + Rice'), findsOneWidget);
    expect(find.text('100 g'), findsNWidgets(2));
    expect(find.byKey(EatMealTable.tableKey), findsOneWidget);

    await _tapVisible(tester, find.text('Rice'));
    await tester.drag(find.byKey(EatRuler.sliderKey), const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(find.text('100 g'), findsOneWidget);
  });

  testWidgets('item hub starts a meal from its item card', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Milk'));

    // The page has no combine link of its own; the item card offers it.
    expect(find.byKey(EatCombineSection.addKey), findsNothing);
    expect(find.byKey(EatItemActionsCard.combineKey), findsOneWidget);

    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    expect(find.text('1 selected'), findsOneWidget);
    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    // The meal shows its rows on the page, with its own link for more.
    expect(find.text('Milk + Oats'), findsOneWidget);
    expect(find.byKey(EatCombineSection.removeHubItemKey), findsOneWidget);
    expect(find.byKey(EatCombineSection.addKey), findsOneWidget);
    expect(find.byKey(EatItemActionsCard.combineKey), findsNothing);
    expect(find.byKey(EatItemActionsCard.inedibleKey), findsNothing);

    // Without other foods the item card offers it again.
    await _tapVisible(
      tester,
      find.descendant(
        of: find.byKey(const ValueKey<String>('b')),
        matching: find.byTooltip('Remove from the list'),
      ),
    );
    expect(find.byKey(EatCombineSection.addKey), findsNothing);
    expect(find.byKey(EatItemActionsCard.combineKey), findsOneWidget);
    expect(find.byKey(EatItemActionsCard.inedibleKey), findsOneWidget);
  });

  testWidgets('closing the meal hub keeps the selection (#728)', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );
    expect(find.text('Milk + Oats'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Milk + Oats'), findsNothing);
    expect(find.text('2 selected'), findsOneWidget);
  });

  testWidgets('item hub without nutrition offers no meal', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_amountItemWithoutNutrition('a')],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Milk'));

    expect(find.byKey(EatItemActionsCard.combineKey), findsNothing);
    expect(find.byKey(EatCombineSection.addKey), findsNothing);
    expect(find.byKey(const Key('eat_item_action_edit')), findsOneWidget);
  });

  testWidgets('item hub logs a searched food together as a new stock item', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    final calorieLogRepository = FakeCalorieLogRepository();
    final commitStore = _RecordingCommitStore(calorieLog: calorieLogRepository);
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    addTearDown(repository.dispose);
    addTearDown(calorieLogRepository.dispose);
    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);
    final bread = _itemWithNutrition('draft-bread', name: 'Bread');

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      calorieEntryRoute: GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(
              _mealFoodPick(
                InventoryReceiptManualProductResult(
                  item: bread,
                  action: InventoryReceiptManualProductAction.eatNow,
                  requiresGlobalPersistence: false,
                  skipMissingBarcodePrompt: true,
                ),
              ),
            ),
            child: const Text('pick bread'),
          ),
        ),
      ),
      overrides: <Override>[
        calorieLogRepositoryProvider.overrideWithValue(calorieLogRepository),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
        firebaseAuthProvider.overrideWithValue(auth),
      ],
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(
      tester,
      find.byKey(InventorySelectionCatalogSliver.searchKey),
    );
    await _tapVisible(tester, find.text('pick bread'));
    expect(
      find.byKey(InventorySelectionCatalogSliver.foodKey(0)),
      findsOneWidget,
    );
    expect(find.text('2 selected'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    expect(find.text('Milk + Bread'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const Key('inventory_item_amount_dialog_add_more_button')),
    );

    expect(find.text('Meal logged.'), findsOneWidget);
    expect(commitStore.entry?.name, 'Milk + Bread');
    final breadPending = commitStore.pendingConsumptions!.last;
    expect(breadPending.itemId, isNot('draft-bread'));
    expect(breadPending.amount, 100);
    expect(
      commitStore.entry?.bundleComponents.last.sourceInventoryItemId,
      breadPending.itemId,
    );
    final stock = await repository.readAll();
    expect(stock.map((item) => item.name), contains('Bread'));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    final stockAfterUndo = await repository.readAll();
    expect(stockAfterUndo.map((item) => item.name), isNot(contains('Bread')));
  });

  testWidgets('cancelling the barcode prompt drops the meal quietly', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    final calorieLogRepository = FakeCalorieLogRepository();
    final commitStore = _RecordingCommitStore(calorieLog: calorieLogRepository);
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    addTearDown(repository.dispose);
    addTearDown(calorieLogRepository.dispose);
    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);
    final bread = InventoryItem.create(
      id: 'draft-bread',
      name: 'Bread',
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 250,
        per100Protein: 8,
        per100Carbs: 48,
        per100Fat: 2,
      ),
      entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
      storeName: 'Store',
      quantity: 1,
      weight: '500g',
      initialAmount: 500,
      currentAmount: 500,
      amountUnit: InventoryAmountUnit.gram,
    );

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      calorieEntryRoute: GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(
              _mealFoodPick(
                InventoryReceiptManualProductResult(
                  item: bread,
                  action: InventoryReceiptManualProductAction.eatNow,
                  requiresGlobalPersistence: false,
                ),
              ),
            ),
            child: const Text('pick bread'),
          ),
        ),
      ),
      overrides: <Override>[
        calorieLogRepositoryProvider.overrideWithValue(calorieLogRepository),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
        firebaseAuthProvider.overrideWithValue(auth),
      ],
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(
      tester,
      find.byKey(InventorySelectionCatalogSliver.searchKey),
    );
    await _tapVisible(tester, find.text('pick bread'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );
    await _tapVisible(
      tester,
      find.byKey(const Key('inventory_item_amount_dialog_add_more_button')),
    );

    await _tapVisible(
      tester,
      find.byKey(
        const Key('inventory_manual_add_missing_barcode_cancel_button'),
      ),
    );

    expect(commitStore.entry, isNull);
    expect(find.text('Could not log the meal.'), findsNothing);
    final stock = await repository.readAll();
    expect(stock.map((item) => item.name), isNot(contains('Bread')));
  });

  testWidgets('a found food without nutrition cannot join the meal', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    addTearDown(repository.dispose);
    final salt = _amountItemWithoutNutrition('draft-salt');

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      calorieEntryRoute: GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(
              _mealFoodPick(
                InventoryReceiptManualProductResult(
                  item: salt,
                  action: InventoryReceiptManualProductAction.eatNow,
                  requiresGlobalPersistence: false,
                  skipMissingBarcodePrompt: true,
                ),
              ),
            ),
            child: const Text('pick salt'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(
      tester,
      find.byKey(InventorySelectionCatalogSliver.searchKey),
    );
    await _tapVisible(tester, find.text('pick salt'));

    expect(
      find.text('This food has no nutrition values to add up.'),
      findsOneWidget,
    );
    expect(find.text('1 selected'), findsOneWidget);
    expect(
      find.byKey(InventorySelectionCatalogSliver.foodKey(0)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('item hub keeps combined foods open for their Gekocht step', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
      ],
    );
    final mealRepository = _RecordingPreparedMealRepository();
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    addTearDown(repository.dispose);
    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      overrides: <Override>[
        preparedMealRepositoryProvider.overrideWithValue(mealRepository),
        firebaseAuthProvider.overrideWithValue(auth),
      ],
      extraRoutes: [
        // Stands in for the "Gekocht" page that the combined meal opens.
        GoRoute(
          path: AppRoutes.homeCookedMeal,
          builder: (context, state) =>
              Text('cooked:${state.pathParameters['mealId']}'),
        ),
      ],
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );
    expect(find.text('total 1,100\u00A0g'), findsOneWidget);
    // Portions are set in the Gekocht step.
    expect(find.byKey(EatMealPortionsRow.increaseKey), findsNothing);
    expect(find.byKey(const Key('eat_item_action_edit')), findsNothing);

    await _tapAmountDialogConfirm(tester);

    final meal = mealRepository.saved.single;
    expect(meal.name, 'Milk + Oats');
    expect(meal.totalPortions, 1);
    expect(meal.isInPot, isTrue);
    expect(find.text('cooked:${meal.id}'), findsOneWidget);
  });

  testWidgets('item hub lets its own item leave the meal', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );
    expect(find.text('Milk + Oats'), findsOneWidget);

    await _tapVisible(tester, find.byKey(EatCombineSection.removeHubItemKey));

    expect(find.text('Milk + Oats'), findsNothing);
    expect(find.text('total 100\u00A0g'), findsOneWidget);
    expect(find.byKey(EatCombineSection.removeHubItemKey), findsNothing);

    // The selection starts without the hub's item; it can join again.
    await _tapVisible(tester, find.byKey(EatCombineSection.addKey));
    expect(find.text('1 selected'), findsOneWidget);
    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );
    expect(find.text('Milk + Oats'), findsOneWidget);

    // Without other foods the hub's item is back.
    await _tapVisible(
      tester,
      find.descendant(
        of: find.byKey(const ValueKey<String>('b')),
        matching: find.byTooltip('Remove from the list'),
      ),
    );
    expect(find.byType(EatMealTable), findsNothing);
    expect(find.text('Milk'), findsWidgets);
  });

  testWidgets('item hub logs a second stock item together as one entry', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
      ],
    );
    final calorieLogRepository = FakeCalorieLogRepository();
    final commitStore = _RecordingCommitStore();
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    addTearDown(repository.dispose);
    addTearDown(calorieLogRepository.dispose);
    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      overrides: <Override>[
        calorieLogRepositoryProvider.overrideWithValue(calorieLogRepository),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
        firebaseAuthProvider.overrideWithValue(auth),
      ],
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    expect(find.text('1 selected'), findsOneWidget);
    await _tapVisible(tester, find.text('Oats'));
    expect(find.text('2 selected'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    expect(find.text('Milk + Oats'), findsOneWidget);
    expect(find.text('total 1,100\u00A0g'), findsOneWidget);
    expect(find.text('Keep in stock'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const Key('inventory_item_amount_dialog_add_more_button')),
    );

    expect(find.text('Meal logged.'), findsOneWidget);
    expect(commitStore.entry?.name, 'Milk + Oats');
    expect(commitStore.entry?.isCombined, isTrue);
    expect(commitStore.pendingConsumptions?.map((p) => (p.itemId, p.amount)), [
      ('a', 1000),
      ('b', 100),
    ]);
  });

  testWidgets('the selection from a hub keeps its item as the main food and '
      'searches the catalog for the typed text', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _itemWithNutrition('b', name: 'Oats'),
      ],
    );
    addTearDown(repository.dispose);
    final bread = _itemWithNutrition('draft-bread', name: 'Bread');

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      calorieEntryRoute: GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(
              _mealFoodPick(
                InventoryReceiptManualProductResult(
                  item: bread,
                  action: InventoryReceiptManualProductAction.eatNow,
                  requiresGlobalPersistence: false,
                  skipMissingBarcodePrompt: true,
                ),
              ),
            ),
            child: Text(
              'pick '
              '${(state.extra! as FoodPickRouteArgs).query}',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    // Milk comes first in the list, but Oats started the meal.
    await _tapVisible(tester, find.text('Milk'));
    await tester.enterText(
      find.byKey(const Key('inventory_list_search_field')),
      'bre',
    );
    await tester.pumpAndSettle();
    expect(find.text('Search \u201cbre\u201d in the catalog'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(InventorySelectionCatalogSliver.searchKey),
    );
    await _tapVisible(tester, find.text('pick bre'));
    expect(find.text('3 selected'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    expect(find.text('Oats + Milk + Bread'), findsOneWidget);

    // The text typed for the catalog ends with the selection.
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_cancel_button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('bre'), findsNothing);
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('a selected food without nutrition stays out of the meal', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _itemWithNutrition('a'),
        _amountItemWithoutNutrition('s').copyWith(name: 'Salt'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository, includeHomeShellChrome: true);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapVisible(tester, find.byKey(EatItemActionsCard.combineKey));
    await _tapVisible(tester, find.text('Salt'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    expect(
      find.text('This food has no nutrition values to add up.'),
      findsOneWidget,
    );
    expect(find.byKey(EatItemActionsCard.combineKey), findsOneWidget);
    expect(find.byType(EatMealTable), findsNothing);
  });

  testWidgets('only catalog foods left say a stock food is missing (#728)', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      calorieEntryRoute: GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(
              _mealFoodPick(
                InventoryReceiptManualProductResult(
                  item: _itemWithNutrition('draft-bread', name: 'Bread'),
                  action: InventoryReceiptManualProductAction.eatNow,
                  requiresGlobalPersistence: false,
                  skipMissingBarcodePrompt: true,
                ),
              ),
            ),
            child: const Text('pick bread'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Milk'));
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byKey(InventorySelectionCatalogSliver.searchKey),
    );
    await _tapVisible(tester, find.text('pick bread'));
    expect(find.text('Pick a food from the inventory'), findsNothing);

    await _tapVisible(tester, find.text('Milk'));

    expect(find.text('Pick a food from the inventory'), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);
  });

  testWidgets('a selection without a food to combine keeps its catalog foods', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _amountItemWithoutNutrition('s').copyWith(name: 'Salt'),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      includeHomeShellChrome: true,
      calorieEntryRoute: GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(
              _mealFoodPick(
                InventoryReceiptManualProductResult(
                  item: _itemWithNutrition('draft-bread', name: 'Bread'),
                  action: InventoryReceiptManualProductAction.eatNow,
                  requiresGlobalPersistence: false,
                  skipMissingBarcodePrompt: true,
                ),
              ),
            ),
            child: const Text('pick bread'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Salt'));
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byKey(InventorySelectionCatalogSliver.searchKey),
    );
    await _tapVisible(tester, find.text('pick bread'));
    await _tapVisible(
      tester,
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
    );

    expect(
      find.text('This food has no nutrition values to add up.'),
      findsOneWidget,
    );
    expect(find.text('2 selected'), findsOneWidget);
    expect(
      find.byKey(InventorySelectionCatalogSliver.foodKey(0)),
      findsOneWidget,
    );
  });

  testWidgets('eat action quick select all direct-saves remaining amount', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_itemWithNutrition('a')],
    );
    final calorieLogRepository = FakeCalorieLogRepository();
    final commitStore = _RecordingCommitStore();
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    addTearDown(repository.dispose);
    addTearDown(calorieLogRepository.dispose);

    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        calorieLogRepositoryProvider.overrideWithValue(calorieLogRepository),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commitStore),
        firebaseAuthProvider.overrideWithValue(auth),
      ],
    );
    await tester.pumpAndSettle();

    await _scrollUntilVisible(tester, _stockLabel('1000 g'));
    await _openItemHub(tester);
    await _tapVisible(tester, find.textContaining(RegExp('^All ')));

    await _tapAmountDialogConfirm(tester);

    expect(find.byType(CalorieEntryEditorPage), findsNothing);
    expect(commitStore.pendingConsumption?.amount, 1000);
    expect(commitStore.entry?.consumedAmount, 1000);
  });

  testWidgets(
    'eat action with missing local nutrition discards pending consumption '
    'and shows feedback',
    (tester) async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => const <InventoryItem>[],
      );
      final items = <InventoryItem>[_amountItemWithoutNutrition('a')];
      final controller = _RecordingInventoryItemsController(
        initialItems: items,
      );
      addTearDown(repository.dispose);

      await _pumpTestApp(
        tester,
        repository,
        overrides: <Override>[
          ..._eatServiceOverrides(),
          inventoryItemsProvider.overrideWith(
            () => FakeInventoryItems.value(items),
          ),
          inventoryItemsControllerProvider.overrideWith(() => controller),
        ],
      );
      await tester.pumpAndSettle();

      await _openItemHub(tester);

      final amountField = find.byKey(const Key('eat_page_amount_field'));
      expect(amountField, findsOneWidget);
      await tester.enterText(amountField, '100');

      await _tapAmountDialogConfirm(tester);

      expect(controller.record.isReleased, isTrue);
      expect(find.text('Action failed. Please try again.'), findsOneWidget);
    },
  );

  testWidgets('unmount during staged eat discards pending consumption', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => const <InventoryItem>[],
    );
    final stageCompleter = Completer<void>();
    final stageStartedCompleter = Completer<void>();
    final items = <InventoryItem>[_item('a', quantity: 3, initialQuantity: 3)];
    final controller = _DelayedStageInventoryItemsController(
      initialItems: items,
      waitForStage: () => stageCompleter.future,
      onStageStarted: () {
        if (!stageStartedCompleter.isCompleted) {
          stageStartedCompleter.complete();
        }
      },
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems.value(items),
        ),
        inventoryItemsControllerProvider.overrideWith(() => controller),
      ],
    );
    await tester.pumpAndSettle();

    await _openItemHub(tester);
    // One piece of 100 g: the count wheel starts at one.
    await tester.enterText(
      find.byKey(const Key('eat_page_amount_field')),
      '100',
    );
    await tester.pump();
    final confirmButton = find.byKey(
      const Key('inventory_item_amount_dialog_confirm_button'),
    );
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
    await tester.pump();
    expect(stageStartedCompleter.isCompleted, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    stageCompleter.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(controller.record.isReleased, isTrue);
  });

  testWidgets('item hub puts an available item on the shopping list', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', brand: 'Acme', quantity: 1),
      ],
    );
    final shoppingRepository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    addTearDown(shoppingRepository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        shoppingListRepositoryProvider.overrideWithValue(shoppingRepository),
      ],
    );
    await tester.pumpAndSettle();

    await _openItemHub(tester);
    await _tapInventoryRowAction(tester, 'Shopping list');

    expect(find.text('Item added to shopping list.'), findsOneWidget);
    expect(shoppingRepository.savedItems, hasLength(1));
  });

  testWidgets('fully consumed item hub adds the item to the shopping list '
      'and shows success feedback', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item(
          'a',
          name: 'Milk',
          brand: 'Acme',
          quantity: 0,
          initialQuantity: 1,
        ),
      ],
    );
    final shoppingRepository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    addTearDown(shoppingRepository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        shoppingListRepositoryProvider.overrideWithValue(shoppingRepository),
      ],
    );
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);

    await _openItemHub(tester);
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
      findsNothing,
    );

    await _tapVisible(tester, find.byKey(_usedUpShoppingListButton));

    expect(find.text('Item added to shopping list.'), findsOneWidget);
    expect(shoppingRepository.savedItems, hasLength(1));
    final addedItem = shoppingRepository.savedItems.single;
    expect(addedItem.name, 'Milk');
    expect(addedItem.brand, 'Acme');
    expect(addedItem.quantity, 1);
  });

  testWidgets('shopping list action falls back to quantity one when '
      'initial quantity is zero', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', quantity: 0, initialQuantity: 0),
      ],
    );
    final shoppingRepository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    addTearDown(shoppingRepository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        shoppingListRepositoryProvider.overrideWithValue(shoppingRepository),
      ],
    );
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);

    await _openItemHub(tester);
    await _tapVisible(tester, find.byKey(_usedUpShoppingListButton));

    expect(shoppingRepository.savedItems, hasLength(1));
    expect(shoppingRepository.savedItems.single.quantity, 1);
  });

  testWidgets(
    'shopping list action shows add-failed feedback on save failure',
    (tester) async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => <InventoryItem>[
          _item('a', name: 'Milk', quantity: 0, initialQuantity: 1),
        ],
      );
      final shoppingRepository = FakeShoppingListRepository()
        ..saveAllShouldFail = true;
      addTearDown(repository.dispose);
      addTearDown(shoppingRepository.dispose);

      await _pumpTestApp(
        tester,
        repository,
        overrides: <Override>[
          shoppingListRepositoryProvider.overrideWithValue(shoppingRepository),
        ],
      );
      await tester.pumpAndSettle();
      await _toggleFullyConsumedFilter(tester);

      await _openItemHub(tester);
      await _tapVisible(tester, find.byKey(_usedUpShoppingListButton));

      expect(find.text('Action failed. Please try again.'), findsOneWidget);
    },
  );

  testWidgets('shopping list button is disabled when item is already listed', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item(
          'a',
          name: 'Milk',
          brand: 'Acme',
          quantity: 0,
          initialQuantity: 1,
        ),
      ],
    );
    final shoppingRepository = FakeShoppingListRepository(
      initialItems: <ShoppingListItem>[
        _shoppingItem('s1', name: 'Milk', brand: 'Acme', quantity: 2),
      ],
    );
    addTearDown(repository.dispose);
    addTearDown(shoppingRepository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        shoppingListRepositoryProvider.overrideWithValue(shoppingRepository),
      ],
    );
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);

    await _openItemHub(tester);
    final buyAgainButton = find.byKey(_usedUpShoppingListButton);
    expect(tester.widget<FilledButton>(buyAgainButton).onPressed, isNull);
    expect(find.text('On the shopping list'), findsOneWidget);
    expect(shoppingRepository.savedItems, isEmpty);
  });

  testWidgets('shopping list action stays safe when row unmounts mid-action', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', name: 'Milk', quantity: 0, initialQuantity: 1),
      ],
    );
    final shoppingRepository = FakeShoppingListRepository()
      ..saveDelay = const Duration(milliseconds: 80);
    addTearDown(repository.dispose);
    addTearDown(shoppingRepository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      overrides: <Override>[
        shoppingListRepositoryProvider.overrideWithValue(shoppingRepository),
      ],
    );
    await tester.pumpAndSettle();
    await _toggleFullyConsumedFilter(tester);

    await _openItemHub(tester);
    await tester.tap(find.byKey(_usedUpShoppingListButton));
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 120));

    expect(tester.takeException(), isNull);
  });

  testWidgets('eat action validates amount above available stock', (
    tester,
  ) async {
    // Pieces count on a wheel that ends at the stock, so the amount is
    // typed in grams here.
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item(
          'a',
          quantity: 1,
          initialQuantity: 1,
          initialAmount: 300,
          currentAmount: 300,
          amountUnit: InventoryAmountUnit.gram,
        ),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _openItemHub(tester);

    final amountField = find.byKey(const Key('eat_page_amount_field'));
    expect(amountField, findsOneWidget);
    await tester.enterText(amountField, '999');
    await tester.pump();

    await _tapAmountDialogConfirm(tester);

    expect(find.text('Please enter valid numbers.'), findsOneWidget);
    expect(amountField, findsOneWidget);

    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_cancel_button')),
    );
    await tester.pumpAndSettle();

    expect(_stockLabel('300 g'), findsOneWidget);
  });

  testWidgets('remove flow can mark item as thrown away and update stock', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', quantity: 3, initialQuantity: 3),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));

    await _tapRemoveButton(tester);
    await _tapVisible(tester, find.text('Thrown away'));
    await _tapVisible(tester, find.text('Expired'));

    final amountField = find.byKey(
      const Key('inventory_item_amount_dialog_field'),
    );
    expect(amountField, findsOneWidget);
    await tester.enterText(amountField, '1');

    await _tapAmountDialogConfirm(tester);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('inventory_item_amount_dialog_field')),
      findsNothing,
    );
    expect(find.text('Undo'), findsOneWidget);
    expect(_stockLabel('2 pc'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(_stockLabel('3 pc'), findsOneWidget);
  });

  testWidgets('throw-away undo also removes the discard event', (tester) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', quantity: 3, initialQuantity: 3),
      ],
    );
    final discardEventRepository = _FakeInventoryDiscardEventRepository();
    addTearDown(repository.dispose);

    await _pumpTestApp(
      tester,
      repository,
      discardEventRepository: discardEventRepository,
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapRemoveButton(tester);
    await _tapVisible(tester, find.text('Thrown away'));
    await _tapVisible(tester, find.text('Expired'));

    await tester.enterText(
      find.byKey(const Key('inventory_item_amount_dialog_field')),
      '1',
    );
    await _tapAmountDialogConfirm(tester);
    await tester.pumpAndSettle();

    expect(discardEventRepository.savedEvents, hasLength(1));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(discardEventRepository.savedEvents, isEmpty);
    expect(_stockLabel('3 pc'), findsOneWidget);
  });

  testWidgets('throw-away amount dialog can fill all remaining stock', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', quantity: 3, initialQuantity: 3),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapRemoveButton(tester);
    await _tapVisible(tester, find.text('Thrown away'));
    await _tapVisible(tester, find.text('Expired'));

    final amountField = find.byKey(
      const Key('inventory_item_amount_dialog_field'),
    );
    expect(amountField, findsOneWidget);

    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_fill_button')),
    );
    await tester.pump();

    final field = tester.widget<TextFormField>(amountField);
    expect(field.controller?.text, '3');

    await _tapAmountDialogConfirm(tester);
    await tester.pumpAndSettle();

    expect(find.text('Undo'), findsOneWidget);
    expect((await repository.readAll()).single.quantity, 0);
  });

  testWidgets('consume-elsewhere amount dialog can fill all remaining stock', (
    tester,
  ) async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a', quantity: 3, initialQuantity: 3),
      ],
    );
    addTearDown(repository.dispose);

    await _pumpTestApp(tester, repository);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Milk'));
    await _tapRemoveButton(tester);
    await _tapVisible(tester, find.text('Consumed elsewhere'));

    final amountField = find.byKey(
      const Key('inventory_item_amount_dialog_field'),
    );
    expect(amountField, findsOneWidget);

    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_fill_button')),
    );
    await tester.pump();

    final field = tester.widget<TextFormField>(amountField);
    expect(field.controller?.text, '3');

    await _tapAmountDialogConfirm(tester);
    await tester.pumpAndSettle();

    expect(find.text('Undo'), findsOneWidget);
    expect((await repository.readAll()).single.quantity, 0);
  });

  testWidgets(
    'remove undo restores only the amount actually removed after remote sync',
    (tester) async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => <InventoryItem>[
          _item('a', quantity: 3, initialQuantity: 3),
        ],
      );
      addTearDown(repository.dispose);

      await _pumpTestApp(tester, repository);
      await tester.pumpAndSettle();
      await _toggleFullyConsumedFilter(tester);

      await _tapVisible(tester, find.text('Milk'));
      await _tapRemoveButton(tester);
      await _tapVisible(tester, find.text('Consumed elsewhere'));

      await repository.replaceItems(<InventoryItem>[
        _item('a', quantity: 1, initialQuantity: 3),
      ]);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('inventory_item_amount_dialog_field')),
        '3',
      );
      await _tapAmountDialogConfirm(tester);
      await tester.pumpAndSettle();

      expect(_stockLabel('0 pc'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(_stockLabel('1 pc'), findsOneWidget);
    },
  );
  testWidgets('meal editor adds a stock food and saves the portions', (
    tester,
  ) async {
    final mealRepository = await _openMealEditor(tester, _bowl());

    expect(find.byKey(PreparedMealEditPage.saveKey), findsOneWidget);
    await _tapVisible(tester, find.byKey(PreparedMealEditPage.addKey));
    await _tapVisible(tester, find.text('Oats'));
    await _tapVisible(tester, find.byKey(InventoryCombinePickPage.confirmKey));
    await _tapVisible(tester, find.byKey(EatMealPortionsRow.increaseKey));
    await _tapVisible(tester, find.byKey(PreparedMealEditPage.saveKey));

    final meal = mealRepository.saved.single;
    expect(meal.totalPortions, 2);
    expect(meal.components.map((c) => (c.inventoryItemId, c.usedAmount)), [
      ('a', 200),
      ('b', 100),
    ]);
  });

  testWidgets('meal editor save shows its message on the meal page', (
    tester,
  ) async {
    await _openMealEditor(tester, _bowl());

    await _tapVisible(tester, find.byKey(PreparedMealEditPage.saveKey));

    expect(find.byKey(const Key('eat_meal_action_edit')), findsOneWidget);
    expect(find.text('Prepared meal updated.'), findsOneWidget);
  });

  testWidgets('failed meal edit shows its error after the meal page closed', (
    tester,
  ) async {
    final mealRepository = await _openMealEditor(tester, _bowl());
    final save = Completer<bool>();
    mealRepository.onSave = () => save.future;

    await _tapVisible(tester, find.byKey(EatMealPortionsRow.increaseKey));
    await _tapVisible(tester, find.byKey(PreparedMealEditPage.saveKey));
    Navigator.of(tester.element(find.byType(EatMealDetailSections))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(EatMealDetailSections), findsNothing);

    save.complete(false);
    await tester.pumpAndSettle();

    expect(
      find.text('Prepared meal action failed. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('meal editor keeps eaten meals to name and picture', (
    tester,
  ) async {
    await _openMealEditor(tester, _bowl(remainingPortions: 0.5));

    expect(
      find.byKey(const Key('prepared_meal_edit_locked_hint')),
      findsOneWidget,
    );
    expect(find.byKey(PreparedMealEditPage.addKey), findsNothing);
    expect(find.byKey(EatMealPortionsRow.increaseKey), findsNothing);
    expect(find.byTooltip('Remove from the list'), findsNothing);
  });
}

/// A food found by search for a meal, with 100 g entered on its eat page.
InventoryMealFoodPick _mealFoodPick(
  InventoryReceiptManualProductResult result,
) {
  return (
    result: result,
    request: InventoryItemEatRequest(
      inventoryAmount: 100,
      loggedAt: DateTime.parse('2026-02-19T10:00:00Z'),
      mealType: MealType.lunch,
    ),
  );
}
