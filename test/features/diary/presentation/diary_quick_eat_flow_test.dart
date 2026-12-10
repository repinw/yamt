import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/'
    'diary_quick_eat_inventory_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_inventory_food_picker.dart';
import 'package:yamt/features/diary/presentation/diary_quick_eat_flow.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_quick_entry_label.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_application.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/diary_dashboard_test_support.dart';
import '../support/diary_quick_entry_test_support.dart';

void main() {
  testWidgets('manual quick-eat sources push hub with diary route args', (
    tester,
  ) async {
    final cases = <DiaryQuickEatSource, ProductSearchHubInitialIntent>{
      DiaryQuickEatSource.barcode: ProductSearchHubInitialIntent.barcode,
      DiaryQuickEatSource.manualSearch: ProductSearchHubInitialIntent.search,
      DiaryQuickEatSource.ai: ProductSearchHubInitialIntent.ai,
    };

    for (final entry in cases.entries) {
      await tester.pumpWidget(
        _RouteHarness(source: entry.key, selectedDay: DateTime(2026, 4, 27)),
      );

      await tester.tap(find.byKey(_openFlowButtonKey));
      await tester.pumpAndSettle();

      expect(find.text('intent:${entry.value.name}'), findsOneWidget);
      expect(find.text('mode:diary'), findsOneWidget);
      expect(
        find.text(
          'mealType:${MealType.defaultForDateTime(DateTime.now()).jsonValue}',
        ),
        findsOneWidget,
      );
      expect(find.text('loggedDay:2026-04-27'), findsOneWidget);
    }
  });

  testWidgets('manual quick-eat route keeps future selected day', (
    tester,
  ) async {
    final futureDay = addLocalDays(DateTime.now(), 1);
    final expectedDay =
        '${futureDay.year.toString().padLeft(4, '0')}-'
        '${futureDay.month.toString().padLeft(2, '0')}-'
        '${futureDay.day.toString().padLeft(2, '0')}';

    await tester.pumpWidget(
      _RouteHarness(
        source: DiaryQuickEatSource.manualSearch,
        selectedDay: futureDay,
      ),
    );

    await tester.tap(find.byKey(_openFlowButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('loggedDay:$expectedDay'), findsOneWidget);
  });

  testWidgets('quick entry opens the AI estimate for its day and meal', (
    tester,
  ) async {
    final calorieLog = FakeCalorieLogRepository();
    addTearDown(calorieLog.dispose);
    await tester.pumpWidget(
      _RouteHarness(
        source: DiaryQuickEatSource.quickEntry,
        selectedDay: DateTime(2026, 9, 26),
        overrides: quickEntryOverrides(calorieLog),
      ),
    );

    await tester.tap(find.byKey(_openFlowButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<Object>, 'Snack'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryQuickEntryPage.aiButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(DiaryQuickEntryPage), findsNothing);
    expect(find.text('intent:ai'), findsOneWidget);
    expect(find.text('mode:diary'), findsOneWidget);
    expect(find.text('mealType:${MealType.snack.jsonValue}'), findsOneWidget);
    expect(find.text('loggedDay:2026-09-26'), findsOneWidget);
  });

  testWidgets('a logged quick entry can be undone from the diary', (
    tester,
  ) async {
    final calorieLog = FakeCalorieLogRepository();
    addTearDown(calorieLog.dispose);
    await tester.pumpWidget(
      _RouteHarness(
        source: DiaryQuickEatSource.quickEntry,
        selectedDay: DateTime(2026, 9, 26),
        overrides: quickEntryOverrides(calorieLog),
      ),
    );

    await tester.tap(find.byKey(_openFlowButtonKey));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
      '300',
    );
    await tester.pump();
    await tester.tap(find.byKey(DiaryQuickEntryPage.confirmKey));
    await tester.pumpAndSettle();

    expect(find.byType(DiaryQuickEntryPage), findsNothing);
    expect(calorieLog.entries.single.isQuickEntry, isTrue);
    expect(find.text('Added to diary'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(calorieLog.entries, isEmpty);
  });

  group('a quick entry planned on days from the sheet', () {
    Future<FakePlannedEntryRepository> planDays(
      WidgetTester tester,
      List<int> days,
    ) async {
      final calorieLog = FakeCalorieLogRepository();
      addTearDown(calorieLog.dispose);
      final plans = FakePlannedEntryRepository();
      await tester.pumpWidget(
        _RouteHarness(
          source: DiaryQuickEatSource.quickEntry,
          selectedDay: DateTime(2026, 9, 28),
          overrides: quickEntryOverrides(calorieLog, plans: plans),
        ),
      );
      await tester.tap(find.byKey(_openFlowButtonKey));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
        '300',
      );
      await tester.pump();
      await tester.tap(find.byKey(EatPagePlanButton.planDaysKey));
      await tester.pumpAndSettle();
      for (final day in days) {
        final cell = find.byKey(
          EatPlanDaysSheet.dayKey(DateTime(2026, 9, day)),
        );
        await tester.ensureVisible(cell);
        await tester.tap(cell);
        await tester.pump();
      }
      await tester.tap(find.byKey(EatPlanDaysSheet.confirmKey));
      await tester.pumpAndSettle();
      return plans;
    }

    testWidgets('one day shows the message of a single plan', (tester) async {
      final plans = await planDays(tester, [29]);

      expect(plans.plans, hasLength(1));
      expect(find.text('Planned for the day'), findsOneWidget);
      expect(find.text('Planned for 1 day'), findsNothing);
    });

    testWidgets('two days show "Planned for 2 days" and one undo', (
      tester,
    ) async {
      final plans = await planDays(tester, [29, 30]);

      expect(plans.plans, hasLength(2));
      expect(find.text('Planned for 2 days'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(plans.plans, isEmpty);
    });
  });

  testWidgets(
    'inventory picker shows empty state without shrink-wrapping list',
    (tester) async {
      await _pumpPickerHarness(
        tester,
        items: const <InventoryItem>[],
        meals: const <PreparedMeal>[],
      );

      await tester.tap(find.byKey(_openPickerButtonKey));
      await tester.pumpAndSettle();

      expect(find.text('No available food in inventory.'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    },
  );

  testWidgets('inventory picker renders foods lazily and returns selection', (
    tester,
  ) async {
    final item = _inventoryItem(id: 'item-1', name: 'Greek Yogurt');
    final meal = _preparedMeal(
      id: 'meal-1',
      name: 'Pasta Bowl',
      remainingPortions: 0.5,
    );

    await _pumpPickerHarness(
      tester,
      items: [item],
      meals: [meal],
      locale: const Locale('de'),
    );

    await tester.tap(find.byKey(_openPickerButtonKey));
    await tester.pumpAndSettle();

    final listView = tester.widget<ListView>(find.byType(ListView));
    expect(listView.shrinkWrap, isFalse);
    expect(find.text('Greek Yogurt'), findsOneWidget);
    expect(find.text('Pasta Bowl'), findsOneWidget);
    expect(find.text('0,5/2 Portionen'), findsOneWidget);

    await tester.tap(find.text('Greek Yogurt'));
    await tester.pumpAndSettle();

    expect(find.text('selected:item:item-1'), findsOneWidget);

    await tester.tap(find.byKey(_openPickerButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta Bowl'));
    await tester.pumpAndSettle();

    expect(find.text('selected:meal:meal-1'), findsOneWidget);
  });

  test('inventory availability rejects depleted items', () {
    expect(
      canDiaryQuickEatInventoryItem(
        _inventoryItem(id: 'available', name: 'Available'),
      ),
      isTrue,
    );
    expect(
      canDiaryQuickEatInventoryItem(
        _inventoryItem(id: 'depleted', name: 'Depleted', quantity: 0),
      ),
      isFalse,
    );
    expect(
      canDiaryQuickEatInventoryItem(
        _inventoryItem(
          id: 'empty-progress',
          name: 'Empty progress',
          initialAmount: 500,
          amountUnit: InventoryAmountUnit.gram,
        ),
      ),
      isFalse,
    );
    expect(
      canDiaryQuickEatInventoryItem(
        _inventoryItem(
          id: 'missing-progress-unit',
          name: 'Missing progress unit',
          initialAmount: 500,
          currentAmount: 250,
        ),
      ),
      isTrue,
    );
  });

  testWidgets('inventory quick eat hides depleted provider items', (
    tester,
  ) async {
    await _pumpInventoryFlowHarness(
      tester,
      inventoryItems: [
        _inventoryItem(id: 'available', name: 'Available food'),
        _inventoryItem(id: 'depleted', name: 'Depleted food', quantity: 0),
        _inventoryItem(
          id: 'empty-progress',
          name: 'Empty progress food',
          initialAmount: 500,
          amountUnit: InventoryAmountUnit.gram,
        ),
      ],
      preparedMeals: const <PreparedMeal>[],
    );

    await tester.tap(find.byKey(_openInventoryFlowButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Available food'), findsOneWidget);
    expect(find.text('Depleted food'), findsNothing);
    expect(find.text('Empty progress food'), findsNothing);
  });

  testWidgets('inventory quick eat waits for provider load before picker', (
    tester,
  ) async {
    final inventoryGate = Completer<void>();
    final mealsGate = Completer<void>();
    await _pumpDelayedInventoryFlowHarness(
      tester,
      inventoryItems: [_inventoryItem(id: 'item-1', name: 'Loaded food')],
      preparedMeals: const <PreparedMeal>[],
      inventoryGate: inventoryGate,
      mealsGate: mealsGate,
    );

    await tester.tap(find.byKey(_openInventoryFlowButtonKey));
    await tester.pump();

    expect(find.text('No available food in inventory.'), findsNothing);
    expect(find.text('Loaded food'), findsNothing);

    inventoryGate.complete();
    mealsGate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Loaded food'), findsOneWidget);
    expect(find.text('No available food in inventory.'), findsNothing);
  });

  testWidgets(
    'inventory quick eat of a food without nutrition shows action failed',
    (tester) async {
      await _pumpInventoryFlowHarness(
        tester,
        inventoryItems: [
          _inventoryItem(
            id: 'item-1',
            name: 'No Nutrition Food',
            initialAmount: 100,
            currentAmount: 100,
            amountUnit: InventoryAmountUnit.gram,
            nutrition: null,
          ),
        ],
        preparedMeals: const <PreparedMeal>[],
      );

      await tester.tap(find.byKey(_openInventoryFlowButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No Nutrition Food'));
      await tester.pumpAndSettle();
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
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.textContaining('Action failed'), findsOneWidget);
    },
  );

  testWidgets('prepared meal consume failure shows prepared meal snackbar', (
    tester,
  ) async {
    await _pumpInventoryFlowHarness(
      tester,
      inventoryItems: const <InventoryItem>[],
      preparedMeals: [_preparedMeal(id: 'meal-1', name: 'Failure Meal')],
      failPreparedMealConsume: true,
    );

    await tester.tap(find.byKey(_openInventoryFlowButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Failure Meal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prepared_meal_eat_confirm_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Prepared meal action failed'), findsOneWidget);
  });

  testWidgets('prepared meal consume success refreshes diary dashboard', (
    tester,
  ) async {
    var dashboardRetryCount = 0;
    await _pumpInventoryFlowHarness(
      tester,
      inventoryItems: const <InventoryItem>[],
      preparedMeals: [_preparedMeal(id: 'meal-1', name: 'Refresh Meal')],
      onDashboardRetry: (_) {
        dashboardRetryCount += 1;
        return null;
      },
    );

    await tester.tap(find.byKey(_openInventoryFlowButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refresh Meal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prepared_meal_eat_confirm_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(dashboardRetryCount, greaterThanOrEqualTo(1));
    expect(find.text('Added to diary'), findsOneWidget);
  });
}

const _openFlowButtonKey = Key('open_quick_eat_flow');
const _openPickerButtonKey = Key('open_inventory_picker');
const _openInventoryFlowButtonKey = Key('open_inventory_quick_eat_flow');
final _inventoryFlowDay = DateTime(2026, 4, 27);

class _RouteHarness extends StatelessWidget {
  const new({required this.source, required this.selectedDay, this.overrides});

  final DiaryQuickEatSource source;
  final DateTime selectedDay;

  /// Provider overrides in place of the loaded dashboard.
  final List<Override>? overrides;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: AppRoutes.root,
      routes: [
        GoRoute(
          path: AppRoutes.root,
          builder: (context, state) =>
              _QuickEatRouteLauncher(source: source, selectedDay: selectedDay),
        ),
        GoRoute(
          path: AppRoutes.homeProductSearchHub,
          builder: (context, state) {
            final args = state.extra! as ProductSearchHubRouteArgs;
            final loggedAt = args.preselectedLoggedAt!;
            final dayText =
                '${loggedAt.year.toString().padLeft(4, '0')}-'
                '${loggedAt.month.toString().padLeft(2, '0')}-'
                '${loggedAt.day.toString().padLeft(2, '0')}';

            return Scaffold(
              body: Column(
                children: [
                  Text('intent:${args.initialIntent.name}'),
                  Text('mode:${args.mode.name}'),
                  Text('mealType:${args.preselectedMealType!.jsonValue}'),
                  Text('loggedDay:$dayText'),
                ],
              ),
            );
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: overrides ?? [_dashboardOverrideFor(selectedDay)],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}

class _QuickEatRouteLauncher extends ConsumerWidget {
  const new({required this.source, required this.selectedDay});

  final DiaryQuickEatSource source;
  final DateTime selectedDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: TextButton(
        key: _openFlowButtonKey,
        onPressed: () {
          unawaited(
            DiaryQuickEatFlow.openSource(
              context: context,
              ref: ref,
              source: source,
              selectedDay: selectedDay,
            ),
          );
        },
        child: const Text('Open'),
      ),
    );
  }
}

Future<void> _pumpPickerHarness(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required List<PreparedMeal> meals,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _PickerHarness(items: items, meals: meals),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

FakeCalorieLogRepository _inventoryFlowCalorieLog() {
  final calorieLog = FakeCalorieLogRepository();
  addTearDown(calorieLog.dispose);
  return calorieLog;
}

Future<void> _pumpInventoryFlowHarness(
  WidgetTester tester, {
  required List<InventoryItem> inventoryItems,
  required List<PreparedMeal> preparedMeals,
  bool failPreparedMealConsume = false,
  DiaryDayDashboardState? Function(int retryCount)? onDashboardRetry,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        _dashboardOverrideFor(_inventoryFlowDay, onRetry: onDashboardRetry),
        diaryQuickEatInventoryProvider.overrideWith(
          (ref) => _diaryQuickEatInventoryData(inventoryItems, preparedMeals),
        ),
        inventoryQuickEatApplicationProvider.overrideWithValue(
          _TestDiaryQuickEatInventoryActions(
            failConsume: failPreparedMealConsume,
          ),
        ),
        // The real eat service runs; only its repositories are fakes.
        ...quickEntryOverrides(_inventoryFlowCalorieLog()),
        firebaseFirestoreProvider.overrideWith((ref) => null),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _InventoryFlowHarness(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpDelayedInventoryFlowHarness(
  WidgetTester tester, {
  required List<InventoryItem> inventoryItems,
  required List<PreparedMeal> preparedMeals,
  required Completer<void> inventoryGate,
  required Completer<void> mealsGate,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        _dashboardOverrideFor(_inventoryFlowDay),
        diaryQuickEatInventoryProvider.overrideWith((ref) async {
          await inventoryGate.future;
          await mealsGate.future;
          return _diaryQuickEatInventoryData(inventoryItems, preparedMeals);
        }),
        inventoryQuickEatApplicationProvider.overrideWithValue(
          const _TestDiaryQuickEatInventoryActions(),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _InventoryFlowHarness(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

DiaryQuickEatInventoryData _diaryQuickEatInventoryData(
  List<InventoryItem> inventoryItems,
  List<PreparedMeal> preparedMeals,
) {
  return DiaryQuickEatInventoryData(
    items: inventoryItems
        .where(canDiaryQuickEatInventoryItem)
        .toList(growable: false),
    meals: preparedMeals
        .where((meal) => !meal.isDepleted)
        .toList(growable: false),
    openMeals: const <PreparedMeal>[],
  );
}

class _InventoryFlowHarness extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: TextButton(
        key: _openInventoryFlowButtonKey,
        onPressed: () {
          unawaited(
            DiaryQuickEatFlow.openSource(
              context: context,
              ref: ref,
              source: DiaryQuickEatSource.inventory,
              selectedDay: _inventoryFlowDay,
            ),
          );
        },
        child: const Text('Open inventory'),
      ),
    );
  }
}

Override _dashboardOverrideFor(
  DateTime day, {
  DiaryDayDashboardState? Function(int retryCount)? onRetry,
}) {
  final normalizedDay = normalizeLocalDay(day);
  return diaryDayDashboardControllerProvider(normalizedDay).overrideWith(
    () => FakeDiaryDayDashboardController(
      diaryDashboardLoadedStateForTest(selectedDay: normalizedDay),
      onRetry: onRetry,
    ),
  );
}

class _TestDiaryQuickEatInventoryActions
    implements InventoryQuickEatApplication {
  const new({this.failConsume = false});

  final bool failConsume;

  @override
  Future<PreparedMealEatResult?> consumePreparedMeal({
    required PreparedMeal meal,
    required num consumedPortions,
    required MealType mealType,
    required DateTime loggedDay,
    bool asPlan = false,
    int? potNetWeight,
  }) async {
    if (failConsume) {
      return null;
    }
    final entry = buildConsumedPreparedMealCalorieEntry(
      meal: meal,
      consumedPortions: consumedPortions,
      mealType: mealType,
      now: () => loggedDay,
      nextEntryId: () => 'entry-${meal.id}',
    );
    return entry == null ? null : (entry: entry, isPlan: false);
  }

  @override
  Future<List<CalorieEntry>?> planPreparedMealOnDays({
    required PreparedMeal meal,
    required num consumedPortions,
    required MealType mealType,
    required List<DateTime> days,
    int? potNetWeight,
  }) => throw UnimplementedError('Not used by these tests.');
}

class _PickerHarness extends StatefulWidget {
  const new({required this.items, required this.meals});

  final List<InventoryItem> items;
  final List<PreparedMeal> meals;

  @override
  State<_PickerHarness> createState() => _PickerHarnessState();
}

class _PickerHarnessState extends State<_PickerHarness> {
  String _selectedText = 'selected:none';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text(_selectedText),
          TextButton(
            key: _openPickerButtonKey,
            onPressed: () {
              unawaited(_openPicker());
            },
            child: const Text('Open picker'),
          ),
        ],
      ),
    );
  }

  Future<void> _openPicker() async {
    final selection = await showModalBottomSheet<DiaryInventoryFoodSelection>(
      context: context,
      builder: (context) =>
          DiaryInventoryFoodPicker(items: widget.items, meals: widget.meals),
    );
    if (!mounted || selection == null) {
      return;
    }

    setState(() {
      _selectedText = switch (selection) {
        DiaryInventoryItemFoodSelection(:final item) =>
          'selected:item:${item.id}',
        DiaryPreparedMealFoodSelection(:final meal) =>
          'selected:meal:${meal.id}',
        DiaryOpenPreparedMealSelection(:final meal) =>
          'selected:open:${meal.id}',
      };
    });
  }
}

InventoryItem _inventoryItem({
  required String id,
  required String name,
  int quantity = 1,
  int initialAmount = 0,
  int currentAmount = 0,
  InventoryAmountUnit? amountUnit,
  GlobalFoodNutrition? nutrition = const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 100,
  ),
}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime(2026, 4, 27),
    storeName: 'Test Store',
    quantity: quantity,
    initialAmount: initialAmount,
    currentAmount: currentAmount,
    amountUnit: amountUnit,
    brand: 'Test Brand',
    imageUrl: 'https://example.com/$id.jpg',
    weight: '100g',
    nutrition: nutrition,
  );
}

PreparedMeal _preparedMeal({
  required String id,
  required String name,
  num remainingPortions = 1,
}) {
  return PreparedMeal(
    id: id,
    name: name,
    totalPortions: 2,
    remainingPortions: remainingPortions,
    totalKcal: 500,
    totalProtein: 20,
    totalCarbs: 60,
    totalFat: 10,
    createdAt: DateTime(2026, 4, 27),
    updatedAt: DateTime(2026, 4, 27),
    components: const [],
    imageUrl: 'https://example.com/$id.jpg',
  );
}
