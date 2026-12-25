import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/application/burn_week_run_controller.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_provider.dart';
import 'package:yamt/features/calories/application/macro_goal_settings_controller.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/data/diary_day_dashboard_cache_repository.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';

import '../../../../helpers/auth_user_data_key_session.dart';
import '../../../../helpers/memory_app_preferences.dart';
import '../../../calories/support/fake_calories_repositories.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';
import '../../support/diary_dashboard_test_support.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

class _CountingLogRepository extends FakeCalorieLogRepository {
  int reads = 0;

  @override
  Future<List<CalorieEntry>> readEntriesForDay(DateTime day) {
    reads += 1;
    return super.readEntriesForDay(day);
  }
}

class _FakeRunController extends BurnWeekRunController {
  @override
  Future<BurnWeekRunState> build() async => const BurnWeekRunState.initial();
}

/// What a test needs to look at after the container is built.
class _Setup {
  new({
    required this.container,
    required this.preferences,
    required this.logRepository,
  });

  final ProviderContainer container;
  final MemoryAppPreferences preferences;
  final _CountingLogRepository logRepository;
  int weekOverviewBuilds = 0;

  DiaryDayDashboardState get state => container.read(_provider);

  /// The saved snapshot of the day; null when nothing was saved.
  DiaryDayDashboardSnapshot? get saved =>
      const DiaryDayDashboardCacheRepository().readSync(
        preferences: preferences,
        userId: 'user-1',
        day: _day,
      );

  Future<void> saveMacros(MacroGoalSettings settings) => container
      .read(macroGoalSettingsControllerProvider.notifier)
      .updateSettings(settings);
}

final _day = DateTime(2026, 5, 24);
final DiaryDayDashboardControllerProvider _provider =
    diaryDayDashboardControllerProvider(_day);

const _moreProtein = MacroGoalSettings(customProteinMultiplier: 3);

/// A container whose daily TDEE has loaded, unless `tdeeLoaded` says otherwise.
_Setup _setup({
  Future<void>? weekOverviewGate,
  List<Override> extraOverrides = const <Override>[],
  bool tdeeLoaded = true,
  bool weekOverviewWaitsForBudget = false,
}) {
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final preferences = MemoryAppPreferences();
  final logRepository = _CountingLogRepository();
  addTearDown(logRepository.dispose);
  late final _Setup setup;
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(preferences),
      calorieSettingsRepositoryProvider.overrideWithValue(
        FakeCalorieSettingsRepository(),
      ),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(user)),
      firebaseAuthProvider.overrideWithValue(auth),
      burnWeekLiveSyncProvider.overrideWith((ref) => null),
      burnWeekRunControllerProvider.overrideWith(_FakeRunController.new),
      calorieLogRepositoryProvider.overrideWithValue(logRepository),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      userDataCipherProvider.overrideWith((ref) => testUserDataCipher),
      calorieWeekOverviewForWindowProvider(_day).overrideWith((ref) async {
        setup.weekOverviewBuilds += 1;
        if (weekOverviewWaitsForBudget) {
          await ref.watch(calorieBudgetSettingsProvider.future);
        }
        await weekOverviewGate;
        return diaryWeekOverviewForTest(selectedDay: _day, goalKcal: 2400);
      }),
      goalTdeeOffsetsByDayProvider.overrideWith(
        (ref) => tdeeLoaded
            ? Future.value(
                GoalTdeeOffsets(
                  settings: CalorieGoalSettings.single(
                    dailyKcalGoal: 2400,
                    calculatorProfile: null,
                    effectiveDate: DateTime(2026, 5),
                  ),
                  byDay: const {},
                ),
              )
            : Completer<GoalTdeeOffsets>().future,
      ),
      ...extraOverrides,
    ],
  );
  addTearDown(container.dispose);
  return setup = _Setup(
    container: container,
    preferences: preferences,
    logRepository: logRepository,
  );
}

/// Opens the day and waits until it has settled; the listener stays.
Future<void> _open(_Setup setup) async {
  final subscription = setup.container.listen(_provider, (_, _) {});
  addTearDown(subscription.close);
  for (var i = 0; i < 40 && setup.state.isRefreshing; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  await pumpEventQueue();
}

double? _protein(DiaryDayDashboardState state) =>
    state.data?.nutritionBars.goals.protein;

void main() {
  test('new macro goals reach the state and the saved day without loading '
      'entries or the week overview again', () async {
    final setup = _setup();
    await _open(setup);
    final proteinBefore = _protein(setup.state);
    expect(proteinBefore, isNotNull);
    expect(setup.saved?.macroTargets.protein, proteinBefore);
    final reads = setup.logRepository.reads;
    final builds = setup.weekOverviewBuilds;

    await setup.saveMacros(_moreProtein);
    await pumpEventQueue();

    final proteinAfter = _protein(setup.state);
    expect(proteinAfter, greaterThan(proteinBefore!));
    expect(setup.state.isRefreshing, isFalse);
    expect(setup.state.error, isNull);
    expect(setup.saved?.macroTargets.protein, proteinAfter);
    expect(setup.logRepository.reads, reads, reason: 'entries read again');
    expect(setup.weekOverviewBuilds, builds, reason: 'week read again');
  });

  test('new macro goals while the live data loads show nothing and save '
      'nothing; the data that arrives has them', () async {
    final gate = Completer<void>();
    final setup = _setup(weekOverviewGate: gate.future);
    await _open(setup);
    expect(setup.state.data, isNull);

    await setup.saveMacros(_moreProtein);
    await pumpEventQueue();

    expect(setup.state.data, isNull, reason: 'nothing shown while loading');
    expect(setup.state.isRefreshing, isTrue);
    expect(setup.state.error, isNull);
    expect(setup.saved, isNull, reason: 'nothing saved while loading');

    gate.complete();
    for (var i = 0; i < 40 && setup.state.isRefreshing; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    await pumpEventQueue();
    // The same account with the higher multiplier from the start.
    final fresh = _setup();
    await fresh.saveMacros(_moreProtein);
    await _open(fresh);
    expect(_protein(setup.state), _protein(fresh.state));
    expect(setup.saved?.macroTargets.protein, _protein(fresh.state));
  });

  test('new macro goals while the budget has an error keep the error and '
      'save nothing', () async {
    final budgetError = StateError('daily TDEE failed');
    final setup = _setup(
      // The real week overview waits for the budget, and fails with it.
      weekOverviewWaitsForBudget: true,
      extraOverrides: [
        calorieBudgetSettingsProvider.overrideWith((ref) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          throw budgetError;
        }),
      ],
    );
    await _open(setup);
    expect(setup.state.error, same(budgetError));

    await setup.saveMacros(_moreProtein);
    await pumpEventQueue();

    expect(setup.state.error, same(budgetError));
    expect(setup.state.data, isNull);
    expect(setup.saved, isNull);
  });

  test('new macro goals while the daily TDEE loads show on the day but are '
      'not saved', () async {
    final setup = _setup(tdeeLoaded: false);
    await _open(setup);
    final proteinBefore = _protein(setup.state);
    expect(proteinBefore, isNotNull);
    expect(setup.saved, isNull, reason: 'interim budget is not saved');

    await setup.saveMacros(_moreProtein);
    await pumpEventQueue();

    expect(_protein(setup.state), greaterThan(proteinBefore!));
    expect(setup.saved, isNull, reason: 'still not saved while TDEE loads');
  });

  testWidgets('new macro goals saved while another page covers the diary '
      'show once the diary is visible again', (tester) async {
    final setup = _setup();
    final navigator = GlobalKey<NavigatorState>();
    // The diary page reads the day through a widget, as the app does; a
    // route above it pauses that widget's subscriptions.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: setup.container,
        child: MaterialApp(
          navigatorKey: navigator,
          home: Consumer(
            builder: (context, ref, _) {
              final protein = _protein(ref.watch(_provider));
              return Text('protein ${protein?.round()}');
            },
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    final before = _protein(setup.state);
    expect(before, isNotNull);
    expect(find.text('protein ${before!.round()}'), findsOneWidget);

    navigator.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('settings')),
    );
    await tester.pumpAndSettle();
    expect(find.text('settings'), findsOneWidget);
    await tester.runAsync(() async {
      await setup.saveMacros(_moreProtein);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    final after = _protein(setup.state);
    expect(after, greaterThan(before));
    expect(find.text('protein ${after!.round()}'), findsOneWidget);
    expect(setup.saved?.macroTargets.protein, after);
  });
}
