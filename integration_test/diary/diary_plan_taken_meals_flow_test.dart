import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_provider.dart';
import 'package:yamt/features/calories/data/burn_week_run_state_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/planned_recipe_cooking.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_eat_actions.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_taken_meals_sheet.dart';
import 'package:yamt/features/health/data/health_connection_service_provider.dart';
import 'package:yamt/features/health/data/health_weight_service_provider.dart';
import 'package:yamt/features/health/data/'
    'manual_health_weight_repository_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/inventory/data/inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/helpers/auth_user_data_key_session.dart';
import '../../test/helpers/diary_food_list_preferences.dart';
import '../../test/helpers/inventory_item_whole_list_writes.dart';
import '../../test/helpers/sheet_launcher.dart';

final _selectedDay = DateTime(2026, 5, 13);
const _userId = 'user-1';
const _householdId = 'household-1';
const _locale = Locale('de');

class _DiaryInventoryQuickEatHarness {
  const new({
    required this.app,
    required this.profileController,
    required this.logRepository,
    required this.inventoryItemsByOwnerId,
    required this.preparedMealsByOwnerId,
    required this.planRepository,
  });

  final Widget app;
  final StreamController<UserProfile?> profileController;
  final FakeCalorieLogRepository logRepository;
  final Map<String, List<InventoryItem>> inventoryItemsByOwnerId;
  final Map<String, List<PreparedMeal>> preparedMealsByOwnerId;
  final FakePlannedEntryRepository planRepository;

  List<InventoryItem> get householdInventoryItems {
    return inventoryItemsByOwnerId[_householdId] ?? const <InventoryItem>[];
  }

  List<PreparedMeal> get householdPreparedMeals {
    return preparedMealsByOwnerId[_householdId] ?? const <PreparedMeal>[];
  }

  void publishHouseholdProfile() {
    profileController.add(
      const UserProfile(uid: _userId, householdId: _householdId),
    );
  }
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

_DiaryInventoryQuickEatHarness _buildHarness({
  List<InventoryItem>? inventoryItems,
  List<PreparedMeal> preparedMeals = const <PreparedMeal>[],
  bool preparedMealSaveShouldFail = false,
  DateTime? today,
  DateTime? goalStart,
  List<CalorieEntry> calorieEntries = const <CalorieEntry>[],
  List<CalorieEntry> plans = const <CalorieEntry>[],
  WeekBalanceMode weekBalanceMode = WeekBalanceMode.show,
  // Without the household, the Vorrat stays loading, and a provider that
  // waits for it when the test ends fails its teardown.
  bool householdKnown = true,
}) {
  final profileController = StreamController<UserProfile?>();
  if (householdKnown) {
    profileController.add(
      const UserProfile(uid: _userId, householdId: _householdId),
    );
  }
  final planRepository = FakePlannedEntryRepository(plans: List.of(plans));
  final user = _MockUser();
  when(() => user.uid).thenReturn(_userId);
  final auth = _MockFirebaseAuth();
  when(() => auth.currentUser).thenReturn(user);
  final logRepository = FakeCalorieLogRepository(
    initialEntries: List<CalorieEntry>.of(calorieEntries),
  );
  final settingsRepository = FakeCalorieSettingsRepository(
    initialSettings: CalorieGoalSettings.single(
      dailyKcalGoal: 2200,
      calculatorProfile: null,
      effectiveDate:
          goalStart ?? _selectedDay.subtract(const Duration(days: 14)),
    ).copyWith(weekBalanceMode: weekBalanceMode),
  );
  final router = GoRouter(
    initialLocation: AppRoutes.homeCalories,
    routes: [
      GoRoute(
        path: AppRoutes.homeCalories,
        builder: (context, state) {
          // The quick-eat sheet opens from the home bar's action button.
          return const Scaffold(
            body: DiaryPage(),
            bottomNavigationBar: SafeArea(
              child: SheetLauncher(actions: diaryQuickEatActions),
            ),
          );
        },
      ),
      // Stands in for the "Gekocht" page that an open meal leads to.
      GoRoute(
        path: AppRoutes.homeCookedMeal,
        builder: (context, state) =>
            Scaffold(body: Text('cooked:${state.pathParameters['mealId']}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  addTearDown(logRepository.dispose);
  addTearDown(settingsRepository.dispose);
  // close() completes only after the stream had a listener, and only the
  // Vorrat picker listens. Scenarios that never open it would hang here.
  addTearDown(() => unawaited(profileController.close()));

  final inventoryItemsByOwnerId = {
    _householdId:
        inventoryItems ?? [_inventoryItem(id: 'broetchen', name: 'Brötchen')],
  };
  final preparedMealsByOwnerId = {
    _householdId: List<PreparedMeal>.from(preparedMeals),
  };

  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(preferencesWithFoodListView()),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(user)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
      firebaseAuthProvider.overrideWithValue(auth),
      userProfileProvider.overrideWith((ref) => profileController.stream),
      calorieLogRepositoryProvider.overrideWithValue(logRepository),
      plannedEntryRepositoryProvider.overrideWithValue(planRepository),
      calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
      calorieWeeklyCheckInDataProvider.overrideWith(
        (ref) => _emptyWeeklyCheckInData(),
      ),
      burnWeekLiveSyncTickerPeriodProvider.overrideWithValue(null),
      burnWeekRunStateRepositoryProvider.overrideWithValue(
        const _StaticBurnWeekRunStateRepository(),
      ),
      clockProvider.overrideWithValue(
        () => (today ?? _selectedDay).add(const Duration(hours: 12)),
      ),
      diaryCalendarControllerProvider.overrideWith(
        () => _StaticDiaryCalendarController(_selectedDay, today: today),
      ),
      healthConnectionServiceProvider.overrideWithValue(
        FakeHealthConnectionService(const HealthConnectionStatus.unsupported()),
      ),
      healthWeightServiceProvider.overrideWithValue(
        FakeHealthWeightService(const <HealthWeightSample>[]),
      ),
      manualHealthWeightRepositoryProvider.overrideWithValue(
        FakeManualHealthWeightRepository(<ManualHealthWeightEntry>[]),
      ),
      inventoryItemRepositoryProvider.overrideWith(
        (ref) => _OwnerScopedInventoryItemRepository(
          ownerId: ref.watch(activeHouseholdIdProvider),
          itemsByOwnerId: inventoryItemsByOwnerId,
        ),
      ),
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
        _MemoryCommitStore(inventoryItemsByOwnerId, logRepository),
      ),
      preparedMealCalorieEntryCommitStoreProvider.overrideWithValue(
        _MemoryMealCommitStore(
          preparedMealsByOwnerId,
          logRepository,
          saveShouldFail: preparedMealSaveShouldFail,
        ),
      ),
      preparedMealRepositoryProvider.overrideWith(
        (ref) => _OwnerScopedPreparedMealRepository(
          ownerId: ref.watch(activeHouseholdIdProvider),
          mealsByOwnerId: preparedMealsByOwnerId,
          saveShouldFail: preparedMealSaveShouldFail,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  return _DiaryInventoryQuickEatHarness(
    profileController: profileController,
    logRepository: logRepository,
    inventoryItemsByOwnerId: inventoryItemsByOwnerId,
    preparedMealsByOwnerId: preparedMealsByOwnerId,
    planRepository: planRepository,
    app: UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: _locale,
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

CalorieWeeklyCheckInData _emptyWeeklyCheckInData() {
  return const CalorieWeeklyCheckInData(
    pendingWeeklyCheckIn: null,
    shouldAutoOpen: false,
    days: <CalorieWeeklyCheckInWindowDay>[],
    calculation: null,
    blockedReason: null,
    missingIntakeDays: <DateTime>[],
    missingWeightDays: <DateTime>[],
    freshness: CalorieLearnedTdeeFreshness.none,
    latestLearnedTdeeAt: null,
    lowConfidence: false,
    goalBeforeKcal: null,
  );
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String description,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final end = tester.binding.clock.fromNowBy(timeout);
  while (!condition()) {
    if (tester.binding.clock.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $description.');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  required String description,
  Duration timeout = const Duration(seconds: 8),
}) {
  return _pumpUntil(
    tester,
    () => finder.evaluate().isNotEmpty,
    description: description,
    timeout: timeout,
  );
}

Future<void> _pumpUntilOnScreen(
  WidgetTester tester,
  Finder finder, {
  required String description,
  Duration timeout = const Duration(seconds: 8),
}) {
  return _pumpUntil(
    tester,
    () => _isFinderCenterOnScreen(tester, finder),
    description: description,
    timeout: timeout,
  );
}

bool _isFinderCenterOnScreen(WidgetTester tester, Finder finder) {
  if (finder.evaluate().isEmpty) {
    return false;
  }
  final center = tester.getCenter(finder);
  final view = tester.view;
  final logicalSize = Size(
    view.physicalSize.width / view.devicePixelRatio,
    view.physicalSize.height / view.devicePixelRatio,
  );
  return (Offset.zero & logicalSize).contains(center);
}

/// The diary with its tile dashboard is taller than the default test
/// screen, and the meals below it build lazily; a tall view keeps them
/// built.
void _useTallView(WidgetTester tester) {
  final view = tester.view;
  view.physicalSize = Size(
    view.physicalSize.width,
    3000 * view.devicePixelRatio,
  );
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('a plan of a cooking with two meals: the row says it is cooked, '
      'the check button asks how much was taken, one entry takes from both '
      'meals, and the undo gives it all back', (tester) async {
    final harness = _buildHarness(
      preparedMeals: [
        _cookedMeal('nudeln', 'Nudeln', kcal: 1800),
        _cookedMeal('sosse', 'Soße', kcal: 1000),
      ],
      plans: [_linkedPlan()],
    );
    _useTallView(tester);
    await tester.pumpWidget(harness.app);
    final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan-1'));
    await _pumpUntilFound(tester, row, description: 'the planned row');
    expect(
      find.descendant(of: row, matching: find.text('Gekocht, im Vorrat')),
      findsOneWidget,
      reason: 'the row says the plan is cooked',
    );

    final accept = find.byKey(DiaryMealsSectionKeys.planAcceptButton('plan-1'));
    await _pumpUntilFound(tester, accept, description: 'the check button');
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -200),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await _pumpUntilOnScreen(tester, accept, description: 'visible check');
    await tester.tap(accept);
    final sheet = find.byKey(DiaryTakenMealsSheet.sheetKey);
    await _pumpUntilFound(tester, sheet, description: 'the question sheet');
    expect(find.text('Wie viel hast du genommen?'), findsOneWidget);
    await _pumpUntilOnScreen(tester, sheet, description: 'visible sheet');

    for (final id in ['nudeln', 'sosse']) {
      await tester.enterText(
        find.byKey(ValueKey<String>('plan-take-amount-$id')),
        '1',
      );
    }
    await tester.pump();
    final submit = find.descendant(
      of: sheet,
      matching: find.byType(FilledButton),
    );
    await _pumpUntilOnScreen(tester, submit, description: 'the Eintragen');
    await tester.tap(submit);
    await _pumpUntil(
      tester,
      () => harness.logRepository.entries.length == 1,
      description: 'the entry',
    );

    expect(harness.logRepository.entries.single.totalKcal, 700);
    expect(harness.planRepository.plans, isEmpty);
    expect(
      [
        for (final meal in harness.householdPreparedMeals)
          meal.remainingPortions,
      ],
      [3, 3],
      reason: 'one portion of each meal is taken',
    );

    final undo = find.descendant(
      of: find.byType(AppSnackBarView),
      matching: find.byKey(AppSnackBarCard.actionKey),
    );
    await _pumpUntilOnScreen(tester, undo, description: 'undo button');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(undo);
    await _pumpUntil(
      tester,
      () => harness.planRepository.plans.length == 1,
      description: 'the plan back after undo',
    );
    expect(harness.logRepository.entries, isEmpty);
    expect(
      [
        for (final meal in harness.householdPreparedMeals)
          meal.remainingPortions,
      ],
      [4, 4],
      reason: 'the undo gives both meals back',
    );
    expect(harness.planRepository.plans.single.recipeCooking, isNotNull);
  });
}

class _MockUser extends Mock implements User;

class _StaticBurnWeekRunStateRepository implements BurnWeekRunStateRepository {
  const new();

  @override
  Future<BurnWeekRunState> readState() async {
    return const BurnWeekRunState.initial();
  }

  @override
  Future<bool> saveState(BurnWeekRunState state) async {
    return true;
  }
}

class _StaticDiaryCalendarController extends DiaryCalendarController {
  new(this.day, {this.today});

  final DateTime day;

  /// Today when it differs from the selected [day].
  final DateTime? today;

  @override
  DiaryCalendarState build() {
    final normalizedDay = normalizeLocalDay(day);
    return DiaryCalendarState(
      today: normalizeLocalDay(today ?? day),
      selectedDay: normalizedDay,
    );
  }
}

/// Takes the stock of an eat from the household's items and saves the
/// entry, like the one Firestore batch does.
class _MemoryCommitStore implements InventoryCalorieEntryCommitStore {
  const new(this.itemsByOwnerId, this.diary);

  final Map<String, List<InventoryItem>> itemsByOwnerId;
  final FakeCalorieLogRepository diary;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    final items = itemsByOwnerId[_householdId]!;
    final results = <InventoryCalorieEntryCommitResult>[];
    for (final pending in pendingConsumptions) {
      final index = items.indexWhere((item) => item.id == pending.itemId);
      final reduced = items[index].reducedBy(pending.amount)!;
      items[index] = reduced;
      results.add(
        InventoryCalorieEntryCommitResult(
          itemId: reduced.id,
          quantity: reduced.quantity,
          currentAmount: reduced.currentAmount,
        ),
      );
    }
    await diary.saveEntry(entry);
    return results;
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
    final items = itemsByOwnerId[_householdId]!;
    final results = <InventoryCalorieEntryCommitResult>[];
    for (final MapEntry(key: itemId, value: amount)
        in amountsByItemId.entries) {
      final index = items.indexWhere((item) => item.id == itemId);
      final restored = items[index].restoredBy(amount)!;
      items[index] = restored;
      results.add(
        InventoryCalorieEntryCommitResult(
          itemId: restored.id,
          quantity: restored.quantity,
          currentAmount: restored.currentAmount,
        ),
      );
    }
    await diary.deleteEntry(entry.id);
    return results;
  }
}

/// Writes an eaten meal entry and takes its portions from the meals it names,
/// one or several, as the Firestore batch does; the delete gives them back.
class _MemoryMealCommitStore implements PreparedMealCalorieEntryCommitStore {
  const new(this.mealsByOwnerId, this.diary, {required this.saveShouldFail});

  final Map<String, List<PreparedMeal>> mealsByOwnerId;
  final FakeCalorieLogRepository diary;
  final bool saveShouldFail;

  @override
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry}) =>
      commitEntryAndPreparedMeal(entry: entry);

  @override
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry}) async {
    final meals = mealsByOwnerId[_householdId]!;
    final taken = _takenPortions(entry);
    final indexes = {
      for (final id in taken.keys)
        id: meals.indexWhere((meal) => meal.id == id),
    };
    if (saveShouldFail ||
        taken.isEmpty ||
        indexes.values.any((index) => index < 0) ||
        taken.entries.any(
          (one) => !meals[indexes[one.key]!].allowsPortions(
            PreparedMealAction.eat,
            one.value,
          ),
        )) {
      return false;
    }
    for (final MapEntry(key: id, value: portions) in taken.entries) {
      final index = indexes[id]!;
      meals[index] = meals[index].withPortionsTaken(portions, entry.updatedAt);
    }
    await diary.saveEntry(entry);
    return true;
  }

  @override
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  }) async {
    final meals = mealsByOwnerId[_householdId]!;
    for (final MapEntry(key: id, value: portions) in _takenPortions(
      entry,
    ).entries) {
      final index = meals.indexWhere((meal) => meal.id == id);
      if (index < 0) {
        return const CalorieEntryDeleteResult.failure(
          CalorieEntryDeleteFailureReason.sourceMissing,
        );
      }
      meals[index] = meals[index].withPortionsReturned(
        portions,
        entry.updatedAt,
      );
    }
    await diary.deleteEntry(entry.id);
    return const CalorieEntryDeleteResult.success(restoredToInventory: true);
  }
}

/// A stream that hands [value] to its listener inside `listen`. Riverpod
/// pauses the stream of a provider that only covered routes watch; a
/// `Stream.value` then never arrives, and the provider, disposed while
/// loading, fails everyone who awaits it.
Stream<T> _deliveredOnListen<T>(T value) {
  late final StreamController<T> controller;
  controller = StreamController<T>(
    sync: true,
    onListen: () => controller.add(value),
  );
  return controller.stream;
}

class _OwnerScopedInventoryItemRepository with InventoryItemWholeListWrites {
  const new({required this.ownerId, required this.itemsByOwnerId});

  final String? ownerId;
  final Map<String, List<InventoryItem>> itemsByOwnerId;

  @override
  Future<List<InventoryItem>> readAll() async {
    return _itemsForOwner() ?? const <InventoryItem>[];
  }

  @override
  Stream<List<InventoryItem>> watchAll() {
    final items = _itemsForOwner();
    if (items == null) {
      // Stays loading until the household is known. An empty stream would
      // end without a value, and Riverpod throws for that on dispose.
      return StreamController<List<InventoryItem>>().stream;
    }
    return _deliveredOnListen(items);
  }

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    final resolvedOwnerId = ownerId;
    if (resolvedOwnerId == null) {
      return false;
    }
    itemsByOwnerId[resolvedOwnerId] = List<InventoryItem>.from(items);
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) async {
    final resolvedOwnerId = ownerId;
    if (resolvedOwnerId == null) {
      return false;
    }
    itemsByOwnerId[resolvedOwnerId] = [
      ...(itemsByOwnerId[resolvedOwnerId] ?? const <InventoryItem>[]),
      ...items,
    ];
    return true;
  }

  List<InventoryItem>? _itemsForOwner() {
    final resolvedOwnerId = ownerId;
    if (resolvedOwnerId == null) {
      return null;
    }
    return List<InventoryItem>.from(
      itemsByOwnerId[resolvedOwnerId] ?? const <InventoryItem>[],
    );
  }
}

class _OwnerScopedPreparedMealRepository implements PreparedMealRepository {
  const new({
    required this.ownerId,
    required this.mealsByOwnerId,
    required this.saveShouldFail,
  });

  final String? ownerId;
  final Map<String, List<PreparedMeal>> mealsByOwnerId;
  final bool saveShouldFail;

  @override
  Future<List<PreparedMeal>> readAll() async {
    return _mealsForOwner() ?? const <PreparedMeal>[];
  }

  @override
  Stream<List<PreparedMeal>> watchAll() {
    final meals = _mealsForOwner();
    if (meals == null) {
      // Stays loading until the household is known. An empty stream would
      // end without a value, and Riverpod throws for that on dispose.
      return StreamController<List<PreparedMeal>>().stream;
    }
    return _deliveredOnListen(meals);
  }

  @override
  Future<bool> save(PreparedMeal meal) => _saveAll([
    for (final stored in _mealsForOwner() ?? const <PreparedMeal>[])
      if (stored.id != meal.id) stored,
    meal,
  ]);

  @override
  Future<bool> delete(String mealId) => _saveAll([
    for (final stored in _mealsForOwner() ?? const <PreparedMeal>[])
      if (stored.id != mealId) stored,
  ]);

  Future<bool> _saveAll(List<PreparedMeal> meals) async {
    if (saveShouldFail) {
      return false;
    }
    final resolvedOwnerId = ownerId;
    if (resolvedOwnerId == null) {
      return false;
    }
    mealsByOwnerId[resolvedOwnerId] = List<PreparedMeal>.from(meals);
    return true;
  }

  List<PreparedMeal>? _mealsForOwner() {
    final resolvedOwnerId = ownerId;
    if (resolvedOwnerId == null) {
      return null;
    }
    return List<PreparedMeal>.from(
      mealsByOwnerId[resolvedOwnerId] ?? const <PreparedMeal>[],
    );
  }

  @override
  Future<List<PreparedMeal>> readAllForChange() => readAll();
}

InventoryItem _inventoryItem({
  required String id,
  required String name,
  int quantity = 1,
  int initialAmount = 100,
  int currentAmount = 100,
  GlobalFoodNutrition? nutrition = const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 260,
    per100Protein: 8,
    per100Carbs: 52,
    per100Fat: 2,
  ),
}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime(2026, 5, 13),
    storeName: 'Bäckerei',
    quantity: quantity,
    initialAmount: initialAmount,
    currentAmount: currentAmount,
    amountUnit: InventoryAmountUnit.gram,
    weight: '100g',
    nutrition: nutrition,
  );
}

/// A meal of the cooking: [kcal] over 4 portions, all of them left.
PreparedMeal _cookedMeal(String id, String name, {required double kcal}) =>
    PreparedMeal(
      id: id,
      name: name,
      totalPortions: 4,
      remainingPortions: 4,
      totalKcal: kcal,
      totalProtein: kcal / 20,
      totalCarbs: kcal / 8,
      totalFat: kcal / 25,
      createdAt: _selectedDay,
      updatedAt: _selectedDay,
      components: const <PreparedMealComponent>[],
    );

/// The plan of one portion of "Nudeln mit Soße", linked to the cooking whose
/// two meals are in the Vorrat.
CalorieEntry _linkedPlan() =>
    CalorieEntry.bundle(
      id: 'plan-1',
      userId: _userId,
      name: 'Nudeln mit Soße',
      mealType: MealType.dinner,
      totalKcal: 700,
      totalProtein: 35,
      totalCarbs: 87.5,
      totalFat: 28,
      bundleSourcePreparedMealId: 'x',
      bundleConsumedPortions: 1,
      bundleTotalPortions: 4,
      bundleComponents: const [],
      loggedAt: _selectedDay.add(const Duration(hours: 19)),
      createdAt: _selectedDay,
      updatedAt: _selectedDay,
    ).copyWith(
      bundleSourcePreparedMealId: null,
      bundleSourceTemplateId: 'nudeln-mit-sosse',
      recipeCooking: const PlannedRecipeCooking(
        cookingId: 'c1',
        mealIds: ['nudeln', 'sosse'],
        portions: 4,
        totalKcal: 2800,
      ),
    );

/// The portions the entry took from each meal, by meal id: from its foods.
Map<String, num> _takenPortions(CalorieEntry entry) => {
  for (final component in entry.bundleComponents)
    if (component.sourcePreparedMealId case final mealId?
        when (component.sourcePortions ?? 0) > 0)
      mealId: component.sourcePortions!,
};
