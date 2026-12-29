import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/data/burn_week_run_state_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_page.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_steps_card/diary_steps_card.dart';
import 'package:yamt/features/health/application/health_steps_controller.dart';
import 'package:yamt/features/health/data/health_connection_service_provider.dart';
import 'package:yamt/features/health/data/health_steps_service_provider.dart';
import 'package:yamt/features/health/data/health_weight_service_provider.dart';
import 'package:yamt/features/health/data/manual_health_weight_repository_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/home/home_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/helpers/auth_user_data_key_session.dart';
import '../../test/helpers/diary_food_list_preferences.dart';
import '../../test/helpers/fake_health_steps_service.dart';
import '../../test/helpers/kcal_bar_handles.dart';
import '../../test/helpers/memory_app_preferences.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

// A Saturday; the goal started two days before, so no weekly check-in is
// due yet.
final _now = DateTime(2026, 10, 31, 12, 30);
final _today = DateTime(2026, 10, 31);

const _layoutKey = 'diary_dashboard_layout_v1:user-1';

GoRoute _placeholder(String path) {
  return GoRoute(
    path: path,
    builder: (context, state) => const Scaffold(body: SizedBox.expand()),
  );
}

/// The home shell on the diary tab, with the diary's data in fakes.
(Widget, ProviderContainer) _buildApp(
  AppPreferences preferences,
  FakeCalorieSettingsRepository settings,
  FakeCalorieLogRepository log,
) {
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final auth = _MockFirebaseAuth();
  when(() => auth.currentUser).thenReturn(user);
  final router = GoRouter(
    initialLocation: AppRoutes.homeDiary,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomePage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [_placeholder(AppRoutes.homeInventory)]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeDiary,
                builder: (context, state) =>
                    const DiaryPage(includeHomeShellChrome: true),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [_placeholder(AppRoutes.homeInventoryTemplates)],
          ),
          StatefulShellBranch(routes: [_placeholder(AppRoutes.homeProgress)]),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(preferences),
      clockProvider.overrideWithValue(() => _now),
      authStateChangesProvider.overrideWithValue(AsyncData<User?>(user)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
      firebaseAuthProvider.overrideWithValue(auth),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      calorieLogRepositoryProvider.overrideWithValue(log),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      burnWeekLiveSyncTickerPeriodProvider.overrideWithValue(null),
      burnWeekRunStateRepositoryProvider.overrideWithValue(
        FakeBurnWeekRunStateRepository(),
      ),
      healthConnectionServiceProvider.overrideWithValue(
        FakeHealthConnectionService(
          const HealthConnectionStatus(
            platform: HealthPlatform.android,
            healthConnectAvailability: HealthConnectAvailability.available,
            permissionState: HealthPermissionState.granted,
            historyAccess: HealthHistoryAccess.granted,
          ),
        ),
      ),
      healthStepsServiceProvider.overrideWithValue(FakeHealthStepsService()),
      healthWeightServiceProvider.overrideWithValue(
        FakeHealthWeightService(const []),
      ),
      manualHealthWeightRepositoryProvider.overrideWithValue(
        FakeManualHealthWeightRepository([]),
      ),
    ],
  );
  addTearDown(container.dispose);

  return (
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
    container,
  );
}

/// Nuts of 100 g with macros, so that two of them merge into one row.
CalorieEntry _nuts(String id) => CalorieEntry.create(
  id: id,
  userId: 'user-1',
  name: 'Nüsse',
  mealType: MealType.snack,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 600,
  per100Protein: 20,
  per100Carbs: 10,
  per100Fat: 50,
  loggedAt: _today.add(const Duration(hours: 10)),
  createdAt: _today,
  updatedAt: _today,
);

Future<ProviderContainer> _pumpDiary(
  WidgetTester tester,
  AppPreferences preferences, {
  List<CalorieEntry> entries = const [],
}) async {
  // A compact phone, where four columns are narrowest.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final settings = FakeCalorieSettingsRepository(
    initialSettings: CalorieGoalSettings.single(
      dailyKcalGoal: 2000,
      calculatorProfile: const CalorieCalculatorProfile.defaults(),
      effectiveDate: _today.subtract(const Duration(days: 2)),
    ),
  );
  final log = FakeCalorieLogRepository(initialEntries: [...entries]);
  addTearDown(settings.dispose);
  addTearDown(log.dispose);
  // Steps are on, with data, so that the steps card has something to show.
  await healthStepsPreference.set(preferences, on: true);
  final (app, container) = _buildApp(preferences, settings, log);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  return container;
}

Finder _tile(String id) => find.byKey(DiaryDashboardKeys.tile(id));

List<String> _shown(ProviderContainer container) => [
  for (final t in container.read(diaryDashboardLayoutControllerProvider).tiles)
    t.id,
];

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Shows every tile but those of [except] and draws each in every size and
/// mode. Steps are on with data (see [_pumpDiary]), so the steps card draws
/// too.
Future<void> _drawEveryTile(
  WidgetTester tester,
  ProviderContainer container, {
  Set<String> except = const {},
}) async {
  final layout = container.read(
    diaryDashboardLayoutControllerProvider.notifier,
  );
  final specs = [
    for (final spec in diaryDashboardTileSpecs)
      if (!except.contains(spec.id)) spec,
  ];
  for (final spec in specs) {
    await layout.show(spec.id);
  }
  await tester.pumpAndSettle();

  for (final spec in specs) {
    for (final size in spec.sizes) {
      for (final mode in spec.modes) {
        await layout.setSize(spec.id, size);
        await layout.setMode(spec.id, mode);
        await tester.pumpAndSettle();
        expect(_tile(spec.id), findsOneWidget, reason: spec.id);
        if (spec.id == DiaryTileIds.steps) {
          expect(find.byKey(DiaryStepsCard.cardKey), findsOneWidget);
        }
        expect(
          tester.takeException(),
          isNull,
          reason: '${spec.id} ${size.name} $mode',
        );
      }
    }
  }
}

/// A saved layout that shows the weight and meals tiles, which the default
/// layout hides.
MemoryAppPreferences _withWeightAndMeals() {
  var layout = withFoodListView(
    DiaryDashboardLayout.initial(diaryDashboardTileSpecs),
  );
  for (final spec in diaryDashboardTileSpecs) {
    if (spec.id == DiaryTileIds.weight || spec.id == DiaryTileIds.meals) {
      layout = layout.show(spec);
    }
  }
  return MemoryAppPreferences(
    initialStrings: {_layoutKey: jsonEncode(layout.toJson())},
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a long press arranges the tiles, and the layout is saved', (
    tester,
  ) async {
    final preferences = _withWeightAndMeals();
    final before = preferences.getStringSync(_layoutKey);
    final container = await _pumpDiary(tester, preferences);

    // The budget card leads the tiles.
    expect(find.byKey(DiaryBudgetCardKeys.card), findsOneWidget);
    for (final id in [
      DiaryTileIds.budget,
      DiaryTileIds.weight,
      DiaryTileIds.meals,
    ]) {
      expect(_tile(id), findsOneWidget, reason: id);
    }
    expect(_tile(DiaryTileIds.kcal), findsNothing);

    // The weight tile lies below the week, steps and food tiles (D2).
    await tester.ensureVisible(_tile(DiaryTileIds.weight));
    await tester.pumpAndSettle();
    await tester.longPress(_tile(DiaryTileIds.weight));
    await tester.pumpAndSettle();
    expect(find.byKey(DiaryDashboardKeys.done), findsOneWidget);

    // The menu of the held tile offers its actions; "Ausblenden" takes the
    // tile off the dashboard.
    expect(find.byKey(DiaryTileEditKeys.menuView), findsOneWidget);
    await _tapVisible(tester, find.byKey(DiaryTileEditKeys.menuHide));
    expect(_tile(DiaryTileIds.weight), findsNothing);
    expect(_shown(container), isNot(contains(DiaryTileIds.weight)));

    // The "+" tile at the end brings a hidden tile back, at the end of
    // the dashboard.
    await _tapVisible(tester, find.byKey(DiaryTileEditKeys.plusTile));
    await _tapVisible(
      tester,
      find.byKey(DiaryDashboardKeys.addTile(DiaryTileIds.kcal)),
    );
    expect(_shown(container).last, DiaryTileIds.kcal);

    await _tapVisible(tester, find.byKey(DiaryDashboardKeys.done));
    expect(find.byKey(DiaryDashboardKeys.done), findsNothing);
    expect(preferences.getStringSync(_layoutKey), isNot(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the meal rows draw the macro columns and open a merged row', (
    tester,
  ) async {
    await _pumpDiary(
      tester,
      _withWeightAndMeals(),
      entries: [_nuts('nuts-1'), _nuts('nuts-2')],
    );

    // #1015: two identical foods are one row with the count on the image.
    final row = find.byKey(DiaryMealsSectionKeys.entryTile('nuts-1'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
    expect(find.text('2 Einträge'), findsNothing);
    expect(
      find.descendant(
        of: row,
        matching: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
      ),
      findsOneWidget,
    );
    for (final key in [
      DiaryMealsSectionKeys.macroSeparatorFirst,
      DiaryMealsSectionKeys.macroSeparatorSecond,
    ]) {
      expect(
        find.descendant(of: row, matching: find.byKey(key)),
        findsOneWidget,
      );
    }

    // The kcal of both entries stand in the bar under the picture.
    expect(kcalBarLines(tester, row), hasLength(1));

    // A tap opens the group: the foods show, the macro line stays.
    await _tapVisible(tester, row);
    expect(
      find.byKey(DiaryMealsSectionKeys.entryTile('nuts-2')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('every tile draws in each of its sizes and modes', (
    tester,
  ) async {
    final container = await _pumpDiary(tester, MemoryAppPreferences());

    // D2 (changes T1): before any change the page shows the budget, week,
    // steps and food tiles, and not the weight and meals tiles.
    expect(_shown(container), [
      DiaryTileIds.budget,
      DiaryTileIds.week,
      DiaryTileIds.steps,
      DiaryTileIds.entries,
    ]);
    expect(_tile(DiaryTileIds.weight), findsNothing);
    expect(_tile(DiaryTileIds.meals), findsNothing);

    await _drawEveryTile(tester, container);
  });

  testWidgets('the grid tiles draw in each size and mode at large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Leaves out the budget card, whose view switch does not fit this text
    // size yet, also outside the dashboard.
    final withoutBudget = DiaryDashboardLayout.initial(diaryDashboardTileSpecs)
        .hide(DiaryTileIds.budget);
    final container = await _pumpDiary(
      tester,
      MemoryAppPreferences(
        initialStrings: {_layoutKey: jsonEncode(withoutBudget.toJson())},
      ),
    );

    await _drawEveryTile(tester, container, except: {DiaryTileIds.budget});
  });
}
