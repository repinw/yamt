import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/calorie_entry_editor_page.dart';
import 'package:yamt/features/calories/presentation/widgets/calories_page_keys.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_item_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_add_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_low_stock_dialog.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

/// The commit store of the app, as a fake. It takes the stock of each
/// reservation out of [vorrat] when [takesStock] is set, and then fails when
/// the Vorrat holds less than the reservation, like the real one.
class _RecordingCommitStore implements InventoryCalorieEntryCommitStore {
  new({
    this.fails = false,
    this.throws = false,
    this.takesStock = false,
    this.gate,
  });

  final bool fails;
  final bool throws;
  final bool takesStock;

  /// Holds the write open until it completes.
  final Future<void>? gate;

  /// The Vorrat of the page, set when the page opens.
  FakeInventoryItemRepository? vorrat;
  PendingInventoryConsumption? pendingConsumption;
  CalorieEntry? entry;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    this.entry = entry;
    pendingConsumption = pendingConsumptions.single;
    await gate;
    if (throws) {
      throw StateError('write failed');
    }
    if (fails) {
      return null;
    }
    final pending = pendingConsumptions.single;
    final store = vorrat;
    if (takesStock && store != null) {
      final reduced = store.items
          .firstWhere((item) => item.id == pending.itemId)
          .reducedBy(pending.amount);
      if (reduced == null) {
        return null;
      }
      await store.replaceItems([
        for (final item in store.items)
          if (item.id == reduced.id) reduced else item,
      ]);
      return [
        InventoryCalorieEntryCommitResult(
          itemId: reduced.id,
          quantity: reduced.quantity,
          currentAmount: reduced.currentAmount,
        ),
      ];
    }
    return [
      InventoryCalorieEntryCommitResult(
        itemId: pending.itemId,
        quantity: 1,
        currentAmount: 500,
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

/// Which entry of the flow the button calls.
enum _Start { logRequest, startEat, manualAdd }

class _EatButton extends ConsumerWidget {
  const new({
    required this.item,
    required this.request,
    required this.start,
    required this.onResult,
  });

  final InventoryItem item;
  final InventoryItemEatRequest request;
  final _Start start;

  /// Gets the saved entry or null from `logRequest`, or whether the eat
  /// started or completed from the other entries.
  final ValueChanged<Object?> onResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        final container = ProviderScope.containerOf(context, listen: false);
        final result = switch (start) {
          _Start.logRequest => await InventoryItemEatFlow.logRequest(
            context: context,
            item: item,
            request: request,
          ),
          _Start.startEat => await InventoryItemEatFlow.startEat(
            context: context,
            container: container,
            item: item,
            request: request,
          ),
          _Start.manualAdd => await completeInventoryManualAddEatFlow(
            context: context,
            item: item,
            request: request,
          ),
        };
        onResult(result);
      },
      child: const Text('eat'),
    );
  }
}

InventoryItem _amountItemWithNutrition() {
  return InventoryItem.create(
    id: 'item-1',
    globalFoodItemId: 'off-4061458029995',
    name: 'Waffelhörnchen Haselnuss-Vanille',
    brand: 'Mucci',
    barcode: '4061458029995',
    imageUrl: 'https://example.com/waffel.png',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 215,
      per100Protein: 4.2,
      per100Carbs: 24.8,
      per100Fat: 9.6,
    ),
    entryDate: DateTime.parse('2026-03-01T12:00:00Z'),
    storeName: 'Aldi',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: 750,
    amountUnit: InventoryAmountUnit.gram,
  );
}

InventoryItem _portionItemWithNutrition() {
  return InventoryItem.create(
    id: 'item-portion',
    name: 'Milk',
    brand: 'Brand',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 42,
      per100Protein: 3.4,
      per100Carbs: 4.9,
      per100Fat: 1.5,
    ),
    entryDate: DateTime.parse('2026-03-01T12:00:00Z'),
    storeName: 'Store',
    quantity: 1,
  );
}

InventoryItem _itemWithoutNutrition() {
  return InventoryItem.create(
    id: 'item-1',
    name: 'Milk',
    brand: 'Brand',
    entryDate: DateTime.parse('2026-03-01T12:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: 750,
    amountUnit: InventoryAmountUnit.gram,
  );
}

/// The Vorrat whose read of the newest stock waits for [readGate], when set.
class _GatedVorrat extends FakeInventoryItemRepository {
  new(super.items);

  Completer<void>? readGate;

  /// Whether the live list of the Vorrat page ever gets its first items.
  /// When not, it stays loading and the eat reads the Vorrat itself.
  bool listLoads = true;

  /// Holds the first items of the live list back until it completes.
  Future<void>? listGate;

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    if (!listLoads) {
      await Completer<void>().future;
    }
    await listGate;
    yield* super.watchAll();
  }

  @override
  Future<List<InventoryItem>> readAllForChange() async {
    await readGate?.future;
    return await super.readAllForChange();
  }
}

/// An eat on a page, and what the test looks at afterwards.
class _EatPage {
  new _({
    required this.container,
    required this.router,
    required this.vorrat,
    required this.commitStore,
    required this.results,
  });

  final ProviderContainer container;
  final GoRouter router;
  final _GatedVorrat vorrat;
  final _RecordingCommitStore commitStore;

  /// What the button got from the flow, one per tap.
  final List<Object?> results;

  /// Opens a page with an eat button for [item].
  ///
  /// The Vorrat list shows [shown], by default [item] itself. Only the data
  /// layer is faked, the Vorrat list is the real provider on top of it; the
  /// store of reservations is the real one.
  static Future<_EatPage> pump(
    WidgetTester tester, {
    required InventoryItem item,
    required InventoryItemEatRequest request,
    List<InventoryItem>? shown,
    _Start start = _Start.logRequest,
    _RecordingCommitStore? commitStore,
    bool listLoaded = false,
    Future<void>? listGate,
  }) async {
    final vorrat = _GatedVorrat(shown ?? [item])
      ..listLoads = listLoaded
      ..listGate = listGate;
    final commits = (commitStore ?? _RecordingCommitStore())..vorrat = vorrat;
    final shopping = FakeShoppingListRepository();
    final calorieLog = FakeCalorieLogRepository();
    addTearDown(shopping.dispose);
    addTearDown(calorieLog.dispose);
    final user = _MockUser();
    when(() => user.uid).thenReturn('user-1');
    final auth = _MockFirebaseAuth();
    when(() => auth.currentUser).thenReturn(user);
    final container = ProviderContainer(
      overrides: [
        ...householdMembersOverrides(memberCount: 1),
        firebaseAuthProvider.overrideWithValue(auth),
        calorieLogRepositoryProvider.overrideWithValue(calorieLog),
        inventoryItemRepositoryProvider.overrideWithValue(vorrat),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(commits),
        shoppingListRepositoryProvider.overrideWithValue(shopping),
        clockProvider.overrideWithValue(() => _clockNow),
      ],
    );
    addTearDown(container.dispose);
    // The app keeps the Vorrat list warm.
    final list = container.listen(inventoryItemsProvider, (_, _) {});
    addTearDown(list.close);
    final results = <Object?>[];
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.root,
          builder: (context, state) => Scaffold(
            body: _EatButton(
              item: item,
              request: request,
              start: start,
              onResult: results.add,
            ),
          ),
        ),
        GoRoute(
          path: '/elsewhere',
          builder: (context, state) => const Scaffold(body: SizedBox()),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return _EatPage._(
      container: container,
      router: router,
      vorrat: vorrat,
      commitStore: commits,
      results: results,
    );
  }

  /// Taps the eat button and lets the flow finish.
  Future<void> eat(WidgetTester tester) async {
    await tester.tap(find.text('eat'));
    await tester.pumpAndSettle();
  }

  /// Taps the eat button, lets the flow reach its write, which waits for
  /// the test's gate, and leaves the page of the button.
  Future<void> eatAndLeave(WidgetTester tester) async {
    await tester.tap(find.text('eat'));
    await tester.pump();
    router.go('/elsewhere');
    await tester.pumpAndSettle();
  }

  /// The real store of reservations.
  InventoryPendingConsumptionStore get store =>
      container.read(inventoryPendingConsumptionStoreProvider);

  /// Whether the write got a reservation that is released now.
  bool get committedStockReleased {
    final pending = commitStore.pendingConsumption;
    return pending != null && store.pendingConsumptionById(pending.id) == null;
  }

  /// Whether the eat controller still lives, which it does while an eat
  /// waits for the calorie editor.
  bool get controllerAlive =>
      container.read(inventoryItemEatControllerProvider.exists);
}

class _MockUser extends Mock implements User;

final DateTime _clockNow = DateTime.parse('2026-04-06T12:00:00Z');
final DateTime _editorLoggedAt = DateTime.parse('2026-04-06T12:30:00Z');

const _failedMessage = 'Aktion fehlgeschlagen. Bitte erneut versuchen.';
const _notSavedMessage = 'Eintrag konnte nicht gespeichert werden.';

/// The message SB4 names for a saved entry called [name].
Finder _eatenMessage(String name) => find.text('$name eingetragen');

/// Any message that something was logged.
final Finder _anyEaten = find.textContaining(' eingetragen');

InventoryItemEatRequest _gramRequest(int amount) => InventoryItemEatRequest(
  inventoryAmount: amount,
  loggedAt: DateTime.parse('2026-04-06T12:30:00Z'),
  mealType: MealType.lunch,
);

/// 120 ml of a food stocked in grams, which only the calorie editor logs.
InventoryItemEatRequest _editorRequest() => InventoryItemEatRequest(
  inventoryAmount: 1,
  loggedAt: _editorLoggedAt,
  mealType: MealType.lunch,
  calorieAmount: 120,
  calorieUnit: ConsumedUnit.milliliters,
);

/// A piece item eaten without a calorie portion: the eat throws.
InventoryItemEatRequest _throwingRequest() => InventoryItemEatRequest(
  inventoryAmount: 1,
  loggedAt: _editorLoggedAt,
  mealType: MealType.lunch,
);

/// A pack of Skyr of 500 g with [grams] left.
InventoryItem _pack(int grams) => InventoryItem.create(
  id: 'skyr',
  name: 'Skyr',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 60,
    per100Protein: 11,
    per100Carbs: 4,
    per100Fat: 0.2,
  ),
  entryDate: DateTime.parse('2026-04-01T12:00:00Z'),
  storeName: 'Aldi',
  quantity: 1,
  initialAmount: 500,
  currentAmount: grams,
  amountUnit: InventoryAmountUnit.gram,
);

void main() {
  test('shouldAwaitCompletion mirrors direct-save policy', () {
    final loggedAt = DateTime.parse('2026-04-06T12:30:00Z');

    expect(
      InventoryItemEatFlow.shouldAwaitCompletion(
        _amountItemWithNutrition(),
        InventoryItemEatRequest(
          inventoryAmount: 250,
          loggedAt: loggedAt,
          mealType: MealType.lunch,
        ),
      ),
      isTrue,
    );
    expect(
      InventoryItemEatFlow.shouldAwaitCompletion(
        _portionItemWithNutrition(),
        InventoryItemEatRequest(
          inventoryAmount: 1,
          loggedAt: loggedAt,
          mealType: MealType.lunch,
        ),
      ),
      isFalse,
    );
  });

  group('logRequest', () {
    testWidgets('direct-saves piece portions without opening calorie editor', (
      tester,
    ) async {
      final loggedAt = DateTime.parse('2026-04-06T18:45:00Z');
      final page = await _EatPage.pump(
        tester,
        item: _portionItemWithNutrition(),
        request: InventoryItemEatRequest(
          inventoryAmount: 1,
          loggedAt: loggedAt,
          mealType: MealType.dinner,
          calorieAmount: 2.5,
          calorieUnit: ConsumedUnit.grams,
          portionBaseAmount: 2.5,
          portionBaseUnit: ConsumedUnit.grams,
          portionCount: 1,
        ),
      );

      await page.eat(tester);

      expect(find.byType(CalorieEntryEditorPage), findsNothing);
      expect(page.commitStore.pendingConsumption?.amount, 1);
      expect(page.commitStore.entry?.mealType, MealType.dinner);
      expect(page.commitStore.entry?.loggedAt, loggedAt);
      expect(page.commitStore.entry?.consumedAmount, 2.5);
      expect(page.commitStore.entry?.consumedUnit, ConsumedUnit.grams);
      expect(page.committedStockReleased, isTrue);
    });

    testWidgets('shows feedback and saves nothing without nutrition', (
      tester,
    ) async {
      final page = await _EatPage.pump(
        tester,
        item: _itemWithoutNutrition(),
        request: _gramRequest(250),
      );

      await page.eat(tester);

      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.commitStore.entry, isNull);
      expect(page.results, [null]);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('releases the stock and shows the save error when the direct '
        'save fails', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        commitStore: _RecordingCommitStore(fails: true),
      );

      await page.eat(tester);

      expect(page.commitStore.pendingConsumption?.amount, 250);
      expect(page.committedStockReleased, isTrue);
      expect(find.text(_notSavedMessage), findsOneWidget);
      expect(page.results, [null]);
    });

    testWidgets('releases the stock and shows one failure when the save '
        'throws', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        commitStore: _RecordingCommitStore(throws: true),
      );

      await page.eat(tester);

      expect(page.committedStockReleased, isTrue);
      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.results, [null]);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('direct-saves successfully without navigating to the '
        'editor', (tester) async {
      final item = _amountItemWithNutrition();
      final page = await _EatPage.pump(
        tester,
        item: item,
        request: _gramRequest(250),
      );
      final finalized = <InventoryPendingConsumptionFinalized>[];
      page.store.finalizations.listen(finalized.add);

      await page.eat(tester);

      expect(find.byType(CalorieEntryEditorPage), findsNothing);
      expect(page.commitStore.pendingConsumption?.amount, 250);
      expect(page.commitStore.entry?.mealType, MealType.lunch);
      expect(page.commitStore.entry?.consumedAmount, 250);
      expect(page.commitStore.entry?.name, item.name);
      expect(page.committedStockReleased, isTrue);
      expect(finalized.single.itemId, item.id);
      expect(finalized.single.currentAmount, 500);
      expect(_eatenMessage('Waffelhörnchen Haselnuss-Vanille'), findsOneWidget);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('an item with no stock shows exactly one failure and saves '
        'nothing', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition().copyWith(currentAmount: 0),
        request: _gramRequest(250),
      );

      await page.eat(tester);

      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.commitStore.entry, isNull);
      expect(page.results, [null]);
    });

    testWidgets('an eat that throws shows exactly one failure', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _portionItemWithNutrition(),
        request: _throwingRequest(),
      );

      await page.eat(tester);

      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
      expect(page.results, [null]);
    });

    testWidgets('caps at the item the caller passes, not at the Vorrat list '
        '(as before the refactor)', (tester) async {
      // The caller holds 325 g, the list shows 100 g: the reservation of
      // 200 g is too much for the commit, which fails like the real one.
      final page = await _EatPage.pump(
        tester,
        item: _pack(325),
        shown: [_pack(100)],
        request: _gramRequest(200),
        commitStore: _RecordingCommitStore(takesStock: true),
      );

      await page.eat(tester);

      expect(page.commitStore.pendingConsumption?.amount, 200);
      expect(page.committedStockReleased, isTrue);
      expect(find.text(_notSavedMessage), findsOneWidget);
      expect(page.results, [null]);
    });

    testWidgets('a page that is gone while the write is open still saves the '
        'eat and keeps nothing reserved', (tester) async {
      final gate = Completer<void>();
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        commitStore: _RecordingCommitStore(gate: gate.future),
      );

      await page.eatAndLeave(tester);
      gate.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(page.commitStore.entry?.consumedAmount, 250);
      expect(page.committedStockReleased, isTrue);
      expect(_anyEaten, findsNothing);
      expect((page.results.single as CalorieEntry?)?.consumedAmount, 250);
    });
  });

  group('the calorie editor', () {
    testWidgets('returns the entry and the flow saves it with its stock', (
      tester,
    ) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _editorRequest(),
      );

      await page.eat(tester);

      final editor = tester.widget<CalorieEntryEditorPage>(
        find.byType(CalorieEntryEditorPage),
      );
      expect(editor.preselectedMealType, MealType.lunch);
      expect(editor.preselectedLoggedAt, _editorLoggedAt);
      expect(editor.prefilledAmount, 120);
      expect(editor.prefilledUnit, ConsumedUnit.milliliters);
      // Nothing is written while the editor is open.
      expect(page.commitStore.entry, isNull);

      await tester.tap(find.byKey(CalorieEntryEditorKeys.saveButton));
      await tester.pumpAndSettle();

      final commits = page.commitStore;
      final staged = commits.pendingConsumption!;
      expect(commits.entry?.name, 'Waffelhörnchen Haselnuss-Vanille');
      expect(commits.entry?.consumedAmount, 120);
      expect(commits.entry?.sourceInventoryItemId, staged.itemId);
      expect(commits.entry?.sourceInventoryAmountToRestore, staged.amount);
      expect(page.committedStockReleased, isTrue);
      expect(_eatenMessage('Waffelhörnchen Haselnuss-Vanille'), findsOneWidget);
      expect(find.text('Rückgängig'), findsOneWidget);
    });

    testWidgets('leaving it cancels the eat and saves nothing', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _editorRequest(),
      );
      await page.eat(tester);
      expect(page.controllerAlive, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(page.commitStore.entry, isNull);
      expect(_anyEaten, findsNothing);
      expect(page.results, [null]);
      // The controller lives until `cancel` ran.
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('keeps the eat controller alive until it saved', (
      tester,
    ) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _editorRequest(),
      );
      await page.eat(tester);
      // Nothing listens to the controller while the editor is open.
      expect(page.controllerAlive, isTrue);

      await tester.tap(find.byKey(CalorieEntryEditorKeys.saveButton));
      await tester.pumpAndSettle();

      expect(page.commitStore.entry, isNotNull);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('a save that fails shows the save error and releases the '
        'stock', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _editorRequest(),
        commitStore: _RecordingCommitStore(fails: true),
      );
      await page.eat(tester);

      await tester.tap(find.byKey(CalorieEntryEditorKeys.saveButton));
      await tester.pumpAndSettle();

      expect(find.text(_notSavedMessage), findsOneWidget);
      expect(_anyEaten, findsNothing);
      expect(page.committedStockReleased, isTrue);
      expect(page.controllerAlive, isFalse);
      expect(page.results, [null]);
    });

    testWidgets('a save that throws shows one failure, releases the stock and '
        'lets go of the controller', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _editorRequest(),
        commitStore: _RecordingCommitStore(throws: true),
      );
      await page.eat(tester);

      await tester.tap(find.byKey(CalorieEntryEditorKeys.saveButton));
      await tester.pumpAndSettle();

      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.committedStockReleased, isTrue);
      expect(page.controllerAlive, isFalse);
      expect(page.results, [null]);
    });
  });

  group('startEat', () {
    testWidgets('returns false when the list lacks the item, and shows '
        'nothing itself', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.startEat,
        shown: const [],
        listLoaded: true,
      );

      await page.eat(tester);

      expect(page.results, [false]);
      expect(find.text(_failedMessage), findsNothing);
      expect(find.text(_notSavedMessage), findsNothing);
      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('returns false when the list shows no stock of the item', (
      tester,
    ) async {
      final item = _amountItemWithNutrition();
      final page = await _EatPage.pump(
        tester,
        item: item,
        request: _gramRequest(250),
        start: _Start.startEat,
        shown: [item.copyWith(currentAmount: 0)],
        listLoaded: true,
      );

      await page.eat(tester);

      expect(page.results, [false]);
      expect(find.text(_failedMessage), findsNothing);
      expect(page.commitStore.entry, isNull);
    });

    testWidgets('reads the stock from the Vorrat while the list has not '
        'loaded', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _pack(325),
        shown: [_pack(100)],
        request: _gramRequest(200),
        start: _Start.startEat,
        commitStore: _RecordingCommitStore(takesStock: true),
      );

      await page.eat(tester);

      expect(page.results, [true]);
      expect(page.commitStore.pendingConsumption?.amount, 100);
    });

    testWidgets('returns false and eats nothing when the page is gone during '
        'the stock read', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.startEat,
      );
      page.vorrat.readGate = Completer<void>();

      await page.eatAndLeave(tester);
      page.vorrat.readGate!.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(page.results, [false]);
      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('returns false and eats nothing when the read of the Vorrat '
        'throws', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.startEat,
      );
      page.vorrat.readGate = Completer<void>();

      await tester.tap(find.text('eat'));
      await tester.pump();
      page.vorrat.readGate!.completeError(StateError('read failed'));
      await tester.pumpAndSettle();

      expect(page.results, [false]);
      expect(page.commitStore.entry, isNull);
    });

    testWidgets('returns true and shows one failure when the eat throws', (
      tester,
    ) async {
      final page = await _EatPage.pump(
        tester,
        item: _portionItemWithNutrition(),
        request: _throwingRequest(),
        start: _Start.startEat,
      );

      await page.eat(tester);

      expect(page.results, [true]);
      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('waits for a direct save and returns true', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.startEat,
      );

      await page.eat(tester);

      expect(page.results, [true]);
      expect(page.commitStore.entry?.consumedAmount, 250);
      expect(_eatenMessage('Waffelhörnchen Haselnuss-Vanille'), findsOneWidget);
      expect(page.committedStockReleased, isTrue);
    });

    testWidgets('returns true while the calorie editor runs alone', (
      tester,
    ) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _editorRequest(),
        start: _Start.startEat,
      );

      await page.eat(tester);

      expect(page.results, [true]);
      expect(find.byType(CalorieEntryEditorPage), findsOneWidget);
      expect(page.controllerAlive, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('caps the eat at the item the list shows', (tester) async {
      // The caller holds 325 g, the list shows 100 g.
      final page = await _EatPage.pump(
        tester,
        item: _pack(325),
        shown: [_pack(100)],
        request: _gramRequest(200),
        start: _Start.startEat,
        commitStore: _RecordingCommitStore(takesStock: true),
        listLoaded: true,
      );

      await page.eat(tester);

      expect(page.results, [true]);
      expect(page.commitStore.pendingConsumption?.amount, 100);
      expect(page.commitStore.entry?.sourceInventoryAmountToRestore, 100);
      expect(_eatenMessage('Skyr'), findsOneWidget);
    });

    testWidgets('a page that is gone while the write is open still saves '
        'the eat and keeps nothing reserved', (tester) async {
      final gate = Completer<void>();
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.startEat,
        commitStore: _RecordingCommitStore(gate: gate.future),
      );

      await page.eatAndLeave(tester);
      gate.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(page.results, [true]);
      expect(page.commitStore.entry?.consumedAmount, 250);
      expect(page.committedStockReleased, isTrue);
    });
  });

  group('the manual-add eat', () {
    testWidgets('shows one failure and returns false when the list lacks the '
        'item', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.manualAdd,
        listLoaded: true,
        shown: const [],
      );

      await page.eat(tester);

      expect(page.results, [false]);
      expect(find.text(_failedMessage), findsOneWidget);
      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
    });

    testWidgets('eats at most what the list shows', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _pack(325),
        shown: [_pack(100)],
        request: _gramRequest(200),
        start: _Start.manualAdd,
        listLoaded: true,
        commitStore: _RecordingCommitStore(takesStock: true),
      );

      await page.eat(tester);

      expect(page.results, [true]);
      expect(page.commitStore.pendingConsumption?.amount, 100);
      expect(_eatenMessage('Skyr'), findsOneWidget);
    });

    testWidgets('a page that is gone while the list loads eats nothing and '
        'returns false', (tester) async {
      final gate = Completer<void>();
      final page = await _EatPage.pump(
        tester,
        item: _amountItemWithNutrition(),
        request: _gramRequest(250),
        start: _Start.manualAdd,
        listLoaded: true,
        listGate: gate.future,
      );

      await page.eatAndLeave(tester);
      gate.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(page.results, [false]);
      expect(page.commitStore.entry, isNull);
      expect(page.controllerAlive, isFalse);
    });
  });

  group('the low-stock question', () {
    testWidgets('comes when the eat takes the food down to a quarter of a '
        'pack', (tester) async {
      final page = await _EatPage.pump(
        tester,
        item: _pack(325),
        request: _gramRequest(200),
        start: _Start.startEat,
        commitStore: _RecordingCommitStore(takesStock: true),
      );

      await page.eat(tester);

      expect(page.commitStore.pendingConsumption?.amount, 200);
      expect(find.byKey(inventoryLowStockAddKey), findsOneWidget);
    });

    testWidgets('gets the amount the stock gave, not the amount asked for', (
      tester,
    ) async {
      // The list shows 100 g, the caller holds 325 g and asks for 200 g.
      final page = await _EatPage.pump(
        tester,
        item: _pack(325),
        shown: [_pack(100)],
        request: _gramRequest(200),
        start: _Start.startEat,
        commitStore: _RecordingCommitStore(takesStock: true),
      );

      await page.eat(tester);

      expect(page.commitStore.pendingConsumption?.amount, 100);
      // The pack was low before the eat, so the eat is no news.
      expect(find.byKey(inventoryLowStockAddKey), findsNothing);
    });
  });
}
