import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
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
import 'package:yamt/core/router/home_shell_routes.dart';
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
import 'package:yamt/features/diary/data/diary_intro_seen_preference.dart';
import 'package:yamt/features/diary/presentation/diary_meal_page.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_intro_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plans_without_meal/diary_plans_without_meal_section.dart';
import 'package:yamt/features/health/data/health_connection_service_provider.dart';
import 'package:yamt/features/health/data/health_weight_service_provider.dart';
import 'package:yamt/features/health/data/manual_health_weight_repository_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/features/diary/acceptance/acceptance_contract.dart'
    show MealBarKeys;
import '../../test/helpers/auth_user_data_key_session.dart';
import '../../test/helpers/memory_app_preferences.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

final _now = DateTime(2026, 10, 31, 12, 30);
final _today = DateTime(2026, 10, 31);

CalorieEntry _food(String id, String name, MealType meal, {int hour = 12}) =>
    CalorieEntry.create(
      id: id,
      userId: 'user-1',
      name: name,
      mealType: meal,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 300,
      per100Protein: 20,
      per100Carbs: 30,
      per100Fat: 10,
      loggedAt: _today.add(Duration(hours: hour)),
      createdAt: _today,
      updatedAt: _today,
    );

/// The home shell on the diary tab, with the diary's data in fakes.
(Widget, ProviderContainer) _buildApp(
  AppPreferences preferences,
  FakeCalorieSettingsRepository settings,
  FakeCalorieLogRepository log,
  FakePlannedEntryRepository plans,
) {
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final auth = _MockFirebaseAuth();
  when(() => auth.currentUser).thenReturn(user);
  // The real routes of the home shell, so a break in them shows here.
  final router = GoRouter(
    initialLocation: AppRoutes.homeDiary,
    routes: [buildHomeShellRoute()],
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
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      burnWeekLiveSyncTickerPeriodProvider.overrideWithValue(null),
      burnWeekRunStateRepositoryProvider.overrideWithValue(
        FakeBurnWeekRunStateRepository(),
      ),
      healthConnectionServiceProvider.overrideWithValue(
        FakeHealthConnectionService(const HealthConnectionStatus.unsupported()),
      ),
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

/// Shows the diary as a new install does, with the plans [more] too. The
/// plans repository comes back.
Future<FakePlannedEntryRepository> _pumpDiary(
  WidgetTester tester, {
  List<CalorieEntry> more = const [],
  bool isFirstTime = false,
}) async {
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
  final log = FakeCalorieLogRepository(
    initialEntries: [_food('lunch-1', 'Nudeln', MealType.lunch)],
  );
  final plans = FakePlannedEntryRepository(
    plans: [
      _food('plan-1', 'Skyr', MealType.lunch),
      _food('plan-2', 'Quark', MealType.lunch),
      ...more,
    ],
  );
  addTearDown(settings.dispose);
  addTearDown(log.dispose);
  // A new install: no saved layout, so the food list shows "Balken".
  final preferences = MemoryAppPreferences();
  if (isFirstTime) {
    await preferences.setString(diaryIntroSeen.forUser('user-1').name, '');
  }
  final (app, _) = _buildApp(preferences, settings, log, plans);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  return plans;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a meal block opens the page of its meal time and back again', (
    tester,
  ) async {
    await _pumpDiary(tester);

    final heading = find.byKey(DiaryMealBarKeys.heading(MealType.lunch));
    expect(heading, findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.page), findsNothing);

    await _tapVisible(tester, heading);

    expect(find.byType(DiaryMealPage), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.page), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.title), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.eatenHeading), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.plannedHeading), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.addButton), findsOneWidget);
    expect(
      find.byKey(DiaryMealPageKeys.macroTile(DiaryBudgetMacroKind.protein)),
      findsOneWidget,
    );

    // The switch counts the planned food in or out of the table, and marks
    // the side that is picked.
    Finder picked(Key side) => find.descendant(
      of: find.byKey(side),
      matching: find.byKey(DiaryMealPageKeys.switchSelected),
    );
    await _tapVisible(tester, find.byKey(DiaryMealPageKeys.switchEaten));
    expect(picked(DiaryMealPageKeys.switchEaten), findsOneWidget);
    expect(picked(DiaryMealPageKeys.switchWithPlanned), findsNothing);
    await _tapVisible(tester, find.byKey(DiaryMealPageKeys.switchWithPlanned));
    expect(picked(DiaryMealPageKeys.switchWithPlanned), findsOneWidget);
    expect(picked(DiaryMealPageKeys.switchEaten), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(DiaryMealPageKeys.page), findsNothing);
    expect(heading, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the one line of an empty meal time opens its page without '
      'entries (M54)', (tester) async {
    await _pumpDiary(tester);

    await _tapVisible(
      tester,
      find.byKey(MealBarKeys.emptyLine(MealType.dinner.name)),
    );

    expect(find.byType(DiaryMealPage), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.page), findsOneWidget);
    expect(find.byKey(DiaryMealPageKeys.eatenHeading), findsNothing);
    expect(find.byKey(DiaryMealPageKeys.plannedHeading), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the image row opens the rows in place, the line "Gegessen" '
      'closes them again (M56)', (tester) async {
    await _pumpDiary(tester);
    final imageRow = find.byKey(DiaryMealBarKeys.imageRow(MealType.lunch));
    expect(imageRow, findsOneWidget);

    await _tapVisible(tester, imageRow);

    expect(imageRow, findsNothing, reason: 'the rows replace the image row');
    expect(find.byKey(DiaryMealPageKeys.page), findsNothing);
    final opened = find.byKey(DiaryMealBarKeys.block(MealType.lunch));
    for (final key in [
      MealBarKeys.openedEaten(MealType.lunch.name),
      DiaryMealsSectionKeys.mealCopyButton(MealType.lunch),
    ]) {
      expect(
        find.descendant(of: opened, matching: find.byKey(key)),
        findsOneWidget,
        reason: '$key',
      );
    }

    await _tapVisible(
      tester,
      find.byKey(MealBarKeys.openedEaten(MealType.lunch.name)),
    );

    expect(imageRow, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the first opening explains the diary; then a plan without a '
      'meal is dragged from "Geplant" to dinner (GP1, GP5, GP6, GP15)', (
    tester,
  ) async {
    final plans = await _pumpDiary(
      tester,
      more: [
        _food('open', 'Lasagne', MealType.lunch).copyWith(withoutMeal: true),
      ],
      isFirstTime: true,
    );
    await tester.tap(find.byKey(DiaryIntroSheet.confirmKey));
    await tester.pumpAndSettle();
    expect(find.byType(DiaryIntroSheet), findsNothing);
    final section = find.byKey(DiaryPlansWithoutMealSection.sectionKey);
    expect(section, findsOneWidget);

    final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile('open'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(tester.getCenter(row));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump();
    await gesture.moveTo(
      tester.getCenter(find.byKey(MealBarKeys.emptyLine(MealType.dinner.name))),
    );
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(section, findsNothing);
    final moved = plans.plans.firstWhere((plan) => plan.id == 'open');
    expect(moved.mealOrNone, MealType.dinner);
    expect(tester.takeException(), isNull);
  });
}
