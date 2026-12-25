import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_controller.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/data/'
    'burn_week_run_state_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_history.dart';
import 'package:yamt/features/calories/domain/calorie_goal_source.dart';
import 'package:yamt/features/calories/domain/calorie_goal_weekly_check_in_snapshot.dart';
import 'package:yamt/features/calories/domain/pending_calorie_goal_weekly_check_in.dart';
import 'package:yamt/features/health/application/weight_series_provider.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/data/manual_health_weight_repository.dart';
import 'package:yamt/features/health/data/'
    'manual_health_weight_repository_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';

import '../support/fake_calories_repositories.dart';

class _FakeBurnWeekRunStateRepository implements BurnWeekRunStateRepository {
  const new(this.state);

  final BurnWeekRunState state;

  @override
  Future<BurnWeekRunState> readState() async => state;

  @override
  Future<bool> saveState(BurnWeekRunState state) async => true;
}

const _notReadyStatus = HealthConnectionStatus(
  platform: HealthPlatform.android,
  healthConnectAvailability: HealthConnectAvailability.available,
  permissionState: HealthPermissionState.notGranted,
  historyAccess: HealthHistoryAccess.notGranted,
);

const _readyStatus = HealthConnectionStatus(
  platform: HealthPlatform.android,
  healthConnectAvailability: HealthConnectAvailability.available,
  permissionState: HealthPermissionState.granted,
  historyAccess: HealthHistoryAccess.granted,
);

CalorieEntry _entry(String id, DateTime loggedAt, double kcal) {
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: 'Item $id',
    mealType: MealType.breakfast,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: kcal,
    per100Protein: 10,
    per100Carbs: 5,
    per100Fat: 2,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

/// A repository whose local cache holds only [cachedEntries] while the server
/// read returns everything.
class _IncompleteCacheLogRepository extends FakeCalorieLogRepository {
  new({required super.initialEntries, required this.cachedEntries});

  final List<CalorieEntry> cachedEntries;

  @override
  Stream<List<CalorieEntry>> watchEntriesFrom(DateTime startInclusive) {
    watchEntriesFromStarts.add(startInclusive);
    return Stream<List<CalorieEntry>>.value(cachedEntries);
  }
}

/// A repository whose server read also returns [serverOnlyEntries], as if they
/// were logged on another device and never reached the local cache.
class _ServerOnlyEntriesLogRepository extends FakeCalorieLogRepository {
  new({required super.initialEntries});

  final List<CalorieEntry> serverOnlyEntries = <CalorieEntry>[];

  @override
  Future<List<CalorieEntry>> readEntriesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final stored = await super.readEntriesInRange(
      startInclusive: startInclusive,
      endExclusive: endExclusive,
    );
    return <CalorieEntry>[
      ...stored,
      for (final entry in serverOnlyEntries)
        if (!entry.loggedAt.isBefore(startInclusive) &&
            entry.loggedAt.isBefore(endExclusive))
          entry,
    ];
  }
}

ProviderContainer _createContainer({
  required DateTime today,
  required FakeCalorieLogRepository logRepository,
  required FakeCalorieSettingsRepository settingsRepository,
  required ManualHealthWeightRepository manualRepository,
  HealthConnectionService? healthConnectionService,
  FakeHealthWeightService? healthWeightService,
  BurnWeekRunState burnWeekRunState = const BurnWeekRunState.initial(),
}) {
  return ProviderContainer(
    overrides: [
      clockProvider.overrideWith(
        (ref) =>
            () => today,
      ),
      calorieLogRepositoryProvider.overrideWithValue(logRepository),
      calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
      burnWeekRunStateRepositoryProvider.overrideWithValue(
        _FakeBurnWeekRunStateRepository(burnWeekRunState),
      ),
      healthConnectionServiceProvider.overrideWith(
        (ref) =>
            healthConnectionService ??
            FakeHealthConnectionService(_notReadyStatus),
      ),
      if (healthWeightService != null)
        healthWeightSamplesProvider.overrideWith(
          (ref) => Stream.value(healthWeightService.samples),
        ),
      manualHealthWeightRepositoryProvider.overrideWith(
        (ref) => manualRepository,
      ),
    ],
  );
}

void main() {
  test('day 8 creates pending weekly check-in and ready calculation', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: goalStart,
      ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 82),
        ManualHealthWeightEntry(
          day: addLocalDays(goalStart, 6),
          weightKg: 81.4,
        ),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isTrue);
    expect(checkInData.shouldAutoOpen, isTrue);
    expect(checkInData.isReady, isTrue);
    expect(
      checkInData.pendingWeeklyCheckIn?.windowStartDate,
      DateTime(2026, 4, 8),
    );
    expect(
      checkInData.pendingWeeklyCheckIn?.windowEndDate,
      DateTime(2026, 4, 14),
    );
    expect(checkInData.lowConfidence, isTrue);
    expect(checkInData.calculation?.newGoalKcal, greaterThan(0));
    // Trend weight on the window end: 82 kg easing towards 81.4 kg.
    expect(checkInData.macroWeightKg, closeTo(81.8217, 0.0001));
  });

  test(
    'pause day stays in check-in window and substitutes goal intake',
    () async {
      final today = DateTime(2026, 4, 16);
      final goalStart = DateTime(2026, 4, 8);
      final pauseDay = DateTime(2026, 4, 10);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2400,
          calculatorProfile: null,
          effectiveDate: goalStart,
        ).setPauseDay(day: pauseDay, isPause: true),
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 8; index += 1)
            _entry(
              'entry-$index',
              addLocalDays(goalStart, index).add(const Duration(hours: 8)),
              index == 2 ? 8000 : 2100,
            ),
        ],
      );
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[
          ManualHealthWeightEntry(day: goalStart, weightKg: 82),
          ManualHealthWeightEntry(
            day: addLocalDays(goalStart, 7),
            weightKg: 81.4,
          ),
        ],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.isReady, isTrue);
      expect(
        checkInData.pendingWeeklyCheckIn?.windowStartDate,
        DateTime(2026, 4, 8),
      );
      expect(
        checkInData.pendingWeeklyCheckIn?.windowEndDate,
        DateTime(2026, 4, 14),
      );
      expect(checkInData.days, hasLength(7));

      final pauseWindowDay = checkInData.days.firstWhere(
        (day) => day.day == pauseDay,
      );
      expect(pauseWindowDay.isPauseDay, isTrue);
      expect(pauseWindowDay.hasEntries, isFalse);
      expect(pauseWindowDay.loggedIntakeKcal, 0);
      expect(pauseWindowDay.resolvedIntakeKcal, 2100.0);
      expect(checkInData.calculation?.averageIntakeKcal, closeTo(2100.0, 0.01));
    },
  );

  test(
    'same-day starter creates first check-in after 6 normal tracked days',
    () async {
      final today = DateTime(2026, 4, 15);
      final goalStart = DateTime(2026, 4, 8, 18);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2400,
          calculatorProfile: null,
          effectiveDate: goalStart,
        ),
      );
      final logRepository = FakeCalorieLogRepository();
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.hasPending, isTrue);
      expect(checkInData.shouldAutoOpen, isTrue);
      expect(
        checkInData.pendingWeeklyCheckIn?.windowStartDate,
        DateTime(2026, 4, 9),
      );
      expect(
        checkInData.pendingWeeklyCheckIn?.windowEndDate,
        DateTime(2026, 4, 14),
      );
      expect(checkInData.days, hasLength(6));
      expect(checkInData.calculation, isNull);
    },
  );

  test(
    'mid-day start uses start-day weight as baseline for shifted first window',
    () async {
      final today = DateTime(2026, 4, 16);
      final goalStart = DateTime(2026, 4, 8, 18);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2400,
          calculatorProfile: null,
          effectiveDate: goalStart,
        ),
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 6; index += 1)
            _entry(
              'entry-$index',
              DateTime(2026, 4, 9).add(Duration(days: index, hours: 8)),
              2100 + (index * 10),
            ),
        ],
      );
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[
          ManualHealthWeightEntry(day: goalStart, weightKg: 82),
          ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 81.4),
        ],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.isReady, isTrue);
      expect(
        checkInData.pendingWeeklyCheckIn?.windowStartDate,
        DateTime(2026, 4, 9),
      );
      expect(
        checkInData.pendingWeeklyCheckIn?.windowEndDate,
        DateTime(2026, 4, 14),
      );
      expect(checkInData.days.first.day, DateTime(2026, 4, 9));
      expect(checkInData.days.first.weightKg, 82);
      expect(checkInData.days, hasLength(6));
    },
  );

  test('3 missing intake days block new learning', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: goalStart,
      ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 4; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 82),
        ManualHealthWeightEntry(
          day: addLocalDays(goalStart, 6),
          weightKg: 81.4,
        ),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isTrue);
    expect(checkInData.isBlocked, isTrue);
    expect(
      checkInData.blockedReason,
      CalorieWeeklyCheckInBlockedReason.tooManyMissingIntakeDays,
    );
    expect(checkInData.calculation, isNull);
  });

  test(
    'reopening a blocked check-in reads the days logged elsewhere',
    () async {
      final today = DateTime(2026, 4, 15);
      final goalStart = DateTime(2026, 4, 8);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2400,
          calculatorProfile: null,
          effectiveDate: goalStart,
        ),
      );
      CalorieEntry dayEntry(int index) => _entry(
        'entry-$index',
        addLocalDays(goalStart, index).add(const Duration(hours: 8)),
        2100 + (index * 10),
      );
      final logRepository = _ServerOnlyEntriesLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 4; index += 1) dayEntry(index),
        ],
      );
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[
          ManualHealthWeightEntry(day: goalStart, weightKg: 82),
          ManualHealthWeightEntry(
            day: addLocalDays(goalStart, 6),
            weightKg: 81.4,
          ),
        ],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);
      container.listen(calorieWeeklyCheckInDataProvider, (_, _) {});

      final blocked = await container.read(
        calorieWeeklyCheckInDataProvider.future,
      );
      expect(blocked.isBlocked, isTrue);
      expect(
        blocked.blockedReason,
        CalorieWeeklyCheckInBlockedReason.tooManyMissingIntakeDays,
      );

      // The missing days were logged on another device: only the server knows.
      logRepository.serverOnlyEntries.addAll(<CalorieEntry>[
        for (var index = 4; index < 7; index += 1) dayEntry(index),
      ]);

      final reopened = await container
          .read(calorieWeeklyCheckInControllerProvider.notifier)
          .showPendingWeeklyCheckInAgain(blocked.pendingWeeklyCheckIn!);
      final reread = await container.read(
        calorieWeeklyCheckInDataProvider.future,
      );

      expect(reopened, isTrue);
      expect(reread.isReady, isTrue);
      expect(reread.blockedReason, isNull);
      expect(reread.calculation, isNotNull);
    },
  );

  test('complete intake without weights blocks on start weight', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: goalStart,
      ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(
      checkInData.blockedReason,
      CalorieWeeklyCheckInBlockedReason.missingWindowStartWeight,
    );
    expect(checkInData.missingWeightDays, <DateTime>[goalStart]);
  });

  test('complete intake without end weight blocks on end weight', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: goalStart,
      ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 82),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(
      checkInData.blockedReason,
      CalorieWeeklyCheckInBlockedReason.missingWindowEndWeight,
    );
    expect(checkInData.missingWeightDays, <DateTime>[DateTime(2026, 4, 14)]);
  });

  test(
    'uses calculator start weight on anchor day when no real weight exists',
    () async {
      final today = DateTime(2026, 4, 15);
      final goalStart = DateTime(2026, 4, 8);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2400,
          calculatorProfile: const CalorieCalculatorProfile(
            sex: CalorieCalculatorSex.male,
            weightKg: 82,
            heightCm: 180,
            ageYears: 30,
            activityLevel: 1.2,
            goalMode: CalorieGoalMode.maintain,
            goalSpeedKgPerWeek: 0,
          ),
          effectiveDate: goalStart,
          source: CalorieGoalSource.calculator,
        ),
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 7; index += 1)
            _entry(
              'entry-$index',
              addLocalDays(goalStart, index).add(const Duration(hours: 8)),
              2100 + (index * 10),
            ),
        ],
      );
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[
          ManualHealthWeightEntry(
            day: addLocalDays(goalStart, 6),
            weightKg: 81.4,
          ),
        ],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.isReady, isTrue);
      expect(checkInData.days.first.weightKg, 82);
    },
  );

  test(
    'keeps noisy weight week calculable after same-day outlier reduction',
    () async {
      final today = DateTime(2026, 4, 15);
      final goalStart = DateTime(2026, 4, 8);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2426.88,
          calculatorProfile: const CalorieCalculatorProfile(
            sex: CalorieCalculatorSex.male,
            weightKg: 84,
            heightCm: 172,
            ageYears: 31,
            activityLevel: 1.375,
            goalMode: CalorieGoalMode.maintain,
            goalSpeedKgPerWeek: 0,
          ),
          effectiveDate: goalStart,
          source: CalorieGoalSource.calculator,
        ),
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          _entry('d0', DateTime(2026, 4, 8, 8), 2752.60),
          _entry('d1', DateTime(2026, 4, 9, 8), 3974.80),
          _entry('d2', DateTime(2026, 4, 10, 8), 906.37),
          _entry('d3', DateTime(2026, 4, 11, 8), 2744.72),
          _entry('d4', DateTime(2026, 4, 12, 8), 2039.88),
          _entry('d5', DateTime(2026, 4, 13, 8), 1811.05),
          _entry('d6', DateTime(2026, 4, 14, 8), 2996.53),
        ],
      );
      final healthWeightService = FakeHealthWeightService(<HealthWeightSample>[
        HealthWeightSample(recordedAt: DateTime(2026, 4, 8, 7), weightKg: 84),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 9, 7),
          weightKg: 84.15,
        ),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 10, 7),
          weightKg: 83.55,
        ),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 11, 7),
          weightKg: 83.6,
        ),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 11, 21),
          weightKg: 81.7,
        ),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 12, 7),
          weightKg: 83.65,
        ),
        HealthWeightSample(recordedAt: DateTime(2026, 4, 13, 7), weightKg: 83),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 14, 7),
          weightKg: 83.5,
        ),
      ]);
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
        healthConnectionService: FakeHealthConnectionService(_readyStatus),
        healthWeightService: healthWeightService,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.isReady, isTrue);
      expect(
        checkInData.days
            .firstWhere((day) => day.day == DateTime(2026, 4, 11))
            .weightKg,
        closeTo(82.65, 0.0001),
      );
      expect(checkInData.blockedReason, isNull);
      expect(checkInData.calculation, isNotNull);
      expect(checkInData.calculation!.newGoalKcal, greaterThan(2300));
    },
  );

  test('uses due-day health weight as end boundary for first window', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: goalStart,
      ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final healthWeightService = FakeHealthWeightService(<HealthWeightSample>[
      HealthWeightSample(recordedAt: DateTime(2026, 4, 8, 7), weightKg: 82),
      HealthWeightSample(recordedAt: DateTime(2026, 4, 15, 7), weightKg: 81.4),
    ]);
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
      healthConnectionService: FakeHealthConnectionService(_readyStatus),
      healthWeightService: healthWeightService,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.isReady, isTrue);
    expect(checkInData.missingWeightDays, isEmpty);
    expect(checkInData.days.first.weightKg, 82);
    expect(checkInData.days.last.weightKg, 81.4);
  });

  test(
    'uses available trend weights when exact start weight is missing',
    () async {
      final today = DateTime(2026, 4, 15);
      final goalStart = DateTime(2026, 4, 8);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2400,
          calculatorProfile: null,
          effectiveDate: goalStart,
        ),
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 7; index += 1)
            _entry(
              'entry-$index',
              addLocalDays(goalStart, index).add(const Duration(hours: 8)),
              2100 + (index * 10),
            ),
        ],
      );
      final healthWeightService = FakeHealthWeightService(<HealthWeightSample>[
        HealthWeightSample(recordedAt: DateTime(2026, 4, 9, 7), weightKg: 82),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 14, 7),
          weightKg: 81.4,
        ),
      ]);
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
        healthConnectionService: FakeHealthConnectionService(_readyStatus),
        healthWeightService: healthWeightService,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.isReady, isTrue);
      expect(checkInData.blockedReason, isNull);
      expect(checkInData.missingWeightDays, isEmpty);
      expect(checkInData.calculation, isNotNull);
    },
  );

  test(
    'second overdue window uses previous and next boundary weights',
    () async {
      final today = DateTime(2026, 4, 23);
      final settings = const CalorieGoalSettings.empty()
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 8),
            dailyKcalGoal: 2400,
            calculatorProfile: null,
          )
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 15, 10),
            dailyKcalGoal: 2350,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: DateTime(2026, 4, 8),
              windowEndDate: DateTime(2026, 4, 14),
              trendWeightChangePerDay: -0.05,
              calculatedTdeeKcal: 2400,
              lowConfidence: false,
            ),
          );
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: settings,
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 7; index += 1)
            _entry(
              'previous-entry-$index',
              DateTime(2026, 4, 8).add(Duration(days: index, hours: 8)),
              2000 + (index * 10),
            ),
          for (var index = 0; index < 7; index += 1)
            _entry(
              'entry-$index',
              DateTime(2026, 4, 15).add(Duration(days: index, hours: 8)),
              2100 + (index * 10),
            ),
        ],
      );
      final healthWeightService = FakeHealthWeightService(<HealthWeightSample>[
        HealthWeightSample(recordedAt: DateTime(2026, 4, 8, 7), weightKg: 82.6),
        HealthWeightSample(recordedAt: DateTime(2026, 4, 14, 7), weightKg: 82),
        HealthWeightSample(
          recordedAt: DateTime(2026, 4, 22, 7),
          weightKg: 81.4,
        ),
      ]);
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
        healthConnectionService: FakeHealthConnectionService(_readyStatus),
        healthWeightService: healthWeightService,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        calorieWeeklyCheckInDataProvider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.isReady, isTrue);
      expect(
        checkInData.pendingWeeklyCheckIn?.windowStartDate,
        DateTime(2026, 4, 15),
      );
      expect(
        checkInData.pendingWeeklyCheckIn?.windowEndDate,
        DateTime(2026, 4, 21),
      );
      expect(checkInData.missingWeightDays, isEmpty);
      expect(checkInData.days.first.weightKg, 82);
      expect(checkInData.days.last.weightKg, 81.4);
      expect(checkInData.calculation?.trendWeightChangePerDay, lessThan(0));
      // The average of the window days 2100..2160.
      expect(checkInData.calculation?.averageIntakeKcal, closeTo(2130, 0.01));

      await logRepository.saveEntry(
        _entry('previous-entry-0', DateTime(2026, 4, 8, 8), 3000),
      );
      container.read(calorieOverviewRevisionProvider.notifier).markChanged();

      final recomputedData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      // A changed day before the window still moves the daily TDEE.
      expect(
        recomputedData.calculation!.calculatedTdeeKcal,
        greaterThan(checkInData.calculation!.calculatedTdeeKcal),
      );
    },
  );

  test('dismissed pending window is treated as already seen', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings:
          CalorieGoalSettings.single(
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            effectiveDate: goalStart,
          ).copyWithPendingWeeklyCheckIn(
            PendingCalorieGoalWeeklyCheckIn(
              windowStartDate: DateTime(2026, 4, 8),
              windowEndDate: DateTime(2026, 4, 14),
              dueDate: DateTime(2026, 4, 15),
              dismissedAt: DateTime(2026, 4, 15, 10),
            ),
          ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 82),
        ManualHealthWeightEntry(
          day: addLocalDays(goalStart, 6),
          weightKg: 81.4,
        ),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isTrue);
    expect(checkInData.shouldAutoOpen, isFalse);
    expect(checkInData.showDiaryHint, isFalse);
  });

  test('dismissed summary without cache skips hidden sync', () async {
    final today = DateTime(2026, 4, 22);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings:
          CalorieGoalSettings.single(
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            effectiveDate: goalStart,
          ).copyWithPendingWeeklyCheckIn(
            PendingCalorieGoalWeeklyCheckIn(
              windowStartDate: DateTime(2026, 4, 8),
              windowEndDate: DateTime(2026, 4, 14),
              dueDate: DateTime(2026, 4, 15),
              dismissedAt: DateTime(2026, 4, 15, 10),
            ),
          ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 14; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            3000,
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 80),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 80),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 21), weightKg: 80),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(
      checkInData.pendingWeeklyCheckIn?.windowStartDate,
      DateTime(2026, 4, 8),
    );
    expect(
      checkInData.pendingWeeklyCheckIn?.windowEndDate,
      DateTime(2026, 4, 14),
    );
    expect(checkInData.isReady, isFalse);
    expect(checkInData.calculation, isNull);
    expect(checkInData.shouldAutoOpen, isFalse);
    expect(checkInData.showDiaryHint, isFalse);
    expect(logRepository.readEntriesInRangeStarts, isEmpty);
  });

  test('takes the daily TDEE at the window end', () async {
    final today = DateTime(2026, 4, 22);
    final goalStart = DateTime(2026, 4, 8);
    final weekOneSnapshot = CalorieGoalWeeklyCheckInSnapshot(
      windowStartDate: DateTime(2026, 4, 8),
      windowEndDate: DateTime(2026, 4, 14),
      trendWeightChangePerDay: 0,
      calculatedTdeeKcal: 2400,
      lowConfidence: false,
    );
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings:
          CalorieGoalSettings.single(
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            effectiveDate: goalStart,
          ).applyGoalChange(
            changedAt: DateTime(2026, 4, 15),
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: weekOneSnapshot,
          ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 14; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            3000,
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        for (var index = 0; index < 14; index += 1)
          ManualHealthWeightEntry(
            day: addLocalDays(goalStart, index),
            weightKg: 80,
          ),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(
      checkInData.pendingWeeklyCheckIn?.windowStartDate,
      DateTime(2026, 4, 15),
    );
    expect(checkInData.isReady, isTrue);
    // Flat weight, a weigh-in every day and 3000 kcal a day: the TDEE starts
    // at the planned 2400, holds on day 1 (one weigh-in day) and then rises
    // by the daily limit of 150 / 7 on each of the other 13 days, so on the
    // window end (day 14) it is 2400 + 13 x 150 / 7 = 2678.6.
    const tdeeAtWindowEnd = 2400 + 13 * 150 / 7;
    expect(
      checkInData.calculation?.calculatedTdeeKcal,
      closeTo(tdeeAtWindowEnd, 0.01),
    );
    // The 200 kcal limit counts from the corrected goal of the window end
    // (stored 2400 plus the TDEE rise since the check-in, 12 x 150 / 7, so
    // 2657.1), not from the stored goal: from 2400 the goal would stop at
    // 2600.
    expect(
      checkInData.calculation?.previousGoalKcal,
      closeTo(2400 + 12 * 150 / 7, 0.01),
    );
    expect(
      checkInData.calculation?.newGoalKcal,
      closeTo(tdeeAtWindowEnd, 0.01),
    );
  });

  test('previous snapshot does not limit next check-in source data', () async {
    final today = DateTime(2026, 4, 22);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings:
          CalorieGoalSettings.single(
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            effectiveDate: goalStart,
          ).applyGoalChange(
            changedAt: DateTime(2026, 4, 15),
            dailyKcalGoal: 2580,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: goalStart,
              windowEndDate: DateTime(2026, 4, 14),
              trendWeightChangePerDay: 0,
              calculatedTdeeKcal: 2580,
              lowConfidence: false,
              inputHash: 'v1:week-one',
            ),
          ),
    );
    final entries = <CalorieEntry>[
      for (var index = 0; index < 14; index += 1)
        _entry(
          'entry-$index',
          addLocalDays(goalStart, index).add(const Duration(hours: 8)),
          3000,
        ),
    ];
    final logRepository = FakeCalorieLogRepository(initialEntries: entries);
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 80),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 21), weightKg: 80),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.isReady, isTrue);
    // The source data starts at the first goal day, not after the snapshot.
    expect(logRepository.readEntriesInRangeStarts, contains(goalStart));
    expect(logRepository.watchEntriesFromStarts, isEmpty);
    expect(checkInData.inputHash, startsWith('v3:'));
    expect(checkInData.calculation?.averageIntakeKcal, closeTo(3000, 0.01));
  });

  test(
    'an incomplete cache neither fills the check-in nor its saved snapshot',
    () async {
      final today = DateTime(2026, 4, 29);
      final goalStart = DateTime(2026, 4, 8);
      final pending = PendingCalorieGoalWeeklyCheckIn(
        windowStartDate: goalStart,
        windowEndDate: DateTime(2026, 4, 14),
        dueDate: DateTime(2026, 4, 15),
      );
      final entries = <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            index < 3 ? 3000 : 2000,
          ),
      ];
      final weights = <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 80),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 80),
      ];
      FakeCalorieSettingsRepository newSettings() =>
          FakeCalorieSettingsRepository(
            initialSettings: CalorieGoalSettings.single(
              dailyKcalGoal: 2400,
              calculatorProfile: null,
              effectiveDate: goalStart,
            ).copyWithPendingWeeklyCheckIn(pending),
          );
      final partialSettings = newSettings();
      final partialLog = _IncompleteCacheLogRepository(
        initialEntries: entries,
        cachedEntries: entries.take(3).toList(),
      );
      final fullSettings = newSettings();
      final fullLog = FakeCalorieLogRepository(initialEntries: entries);
      final cacheOnlyLog = FakeCalorieLogRepository(
        initialEntries: entries.take(3).toList(),
      );
      addTearDown(partialLog.dispose);
      addTearDown(partialSettings.dispose);
      addTearDown(fullLog.dispose);
      addTearDown(fullSettings.dispose);
      addTearDown(cacheOnlyLog.dispose);
      ProviderContainer open(
        FakeCalorieLogRepository log,
        FakeCalorieSettingsRepository settings,
      ) {
        final container = _createContainer(
          today: today,
          logRepository: log,
          settingsRepository: settings,
          manualRepository: FakeManualHealthWeightRepository(weights),
        );
        addTearDown(container.dispose);
        return container;
      }

      final partial = open(partialLog, partialSettings);
      final full = open(fullLog, fullSettings);
      final cacheOnly = open(cacheOnlyLog, newSettings());

      final partialData = await partial
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();
      final fullData = await full
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      // The check-in takes the whole window from the server.
      expect(partialData.isReady, isTrue);
      expect(
        partialData.calculation?.averageIntakeKcal,
        closeTo(17000 / 7, 0.01),
      );
      expect(
        partialData.calculation?.calculatedTdeeKcal,
        fullData.calculation?.calculatedTdeeKcal,
      );
      expect(partialData.inputHash, fullData.inputHash);

      // The budget still follows the live cache stream.
      partial
        ..listen(dailyTdeeProvider, (_, _) {})
        ..listen(goalTdeeOffsetsByDayProvider, (_, _) {});
      cacheOnly.listen(goalTdeeOffsetsByDayProvider, (_, _) {});
      final liveTdee = await partial.read(dailyTdeeProvider.future);
      expect(liveTdee.entriesByDay.values.expand((day) => day), hasLength(3));
      final budget = await partial.read(goalTdeeOffsetsByDayProvider.future);
      final cacheOnlyBudget = await cacheOnly.read(
        goalTdeeOffsetsByDayProvider.future,
      );
      expect(budget.byDay, cacheOnlyBudget.byDay);

      // The hidden cache sync saves the snapshot of the full data.
      partial.listen(calorieGoalControllerProvider, (_, _) {});
      full.listen(calorieGoalControllerProvider, (_, _) {});
      await partial.read(calorieGoalControllerProvider.future);
      final saved = await partial
          .read(calorieWeeklyCheckInControllerProvider.notifier)
          .syncLearnedTdeeCache(partialData);
      await full.read(calorieGoalControllerProvider.future);
      await full
          .read(calorieWeeklyCheckInControllerProvider.notifier)
          .syncLearnedTdeeCache(fullData);
      expect(saved, isTrue);
      final partialSaved = await partialSettings.readSettings();
      final fullSaved = await fullSettings.readSettings();
      expect(partialSaved.hasLearnedTdee, isTrue);
      expect(
        partialSaved.latestLearnedTdeeKcal,
        fullSaved.latestLearnedTdeeKcal,
      );
    },
  );

  test('dirty snapshot becomes the next unresolved weekly check-in', () async {
    final today = DateTime(2026, 4, 22);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings:
          CalorieGoalSettings.single(
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            effectiveDate: goalStart,
          ).applyGoalChange(
            changedAt: DateTime(2026, 4, 15),
            dailyKcalGoal: 2580,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: goalStart,
              windowEndDate: DateTime(2026, 4, 14),
              trendWeightChangePerDay: 0,
              calculatedTdeeKcal: 2580,
              lowConfidence: false,
              invalidatedAt: DateTime(2026, 4, 20),
            ),
          ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            3000,
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 80),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 80),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isTrue);
    expect(checkInData.pendingWeeklyCheckIn?.windowStartDate, goalStart);
    expect(
      checkInData.pendingWeeklyCheckIn?.windowEndDate,
      DateTime(2026, 4, 14),
    );
    expect(checkInData.isReady, isTrue);
    expect(checkInData.inputHash, startsWith('v3:'));
  });

  test('fresh completed window skips hidden cache sync', () async {
    final today = DateTime(2026, 4, 16);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings:
          CalorieGoalSettings.single(
            dailyKcalGoal: 2400,
            calculatorProfile: null,
            effectiveDate: goalStart,
          ).applyGoalChange(
            changedAt: DateTime(2026, 4, 15),
            dailyKcalGoal: 2500,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: goalStart,
              windowEndDate: DateTime(2026, 4, 14),
              trendWeightChangePerDay: 0,
              calculatedTdeeKcal: 2500,
              lowConfidence: false,
            ),
          ),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            addLocalDays(goalStart, index).add(const Duration(hours: 8)),
            3000,
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 80),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 80),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isFalse);
    expect(checkInData.pendingWeeklyCheckIn, isNull);
    expect(checkInData.cacheWeeklyCheckIn, isNull);
    expect(checkInData.calculation, isNull);
    expect(checkInData.showDiaryHint, isFalse);
    expect(logRepository.readEntriesInRangeStarts, isEmpty);
  });

  test(
    'freshness becomes urgent after 28 days without learned refresh',
    () async {
      final today = DateTime(2026, 5, 10);
      final settings = const CalorieGoalSettings.empty()
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 1, 9),
            dailyKcalGoal: 2400,
            calculatorProfile: null,
          )
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 8, 9),
            dailyKcalGoal: 2350,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: DateTime(2026, 4),
              windowEndDate: DateTime(2026, 4, 7),
              trendWeightChangePerDay: -0.05,
              calculatedTdeeKcal: 2400,
              lowConfidence: false,
            ),
          );
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: settings,
      );
      final logRepository = FakeCalorieLogRepository();
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.freshness, CalorieLearnedTdeeFreshness.urgent);
    },
  );

  test(
    'freshness becomes stale after 14 days without learned refresh',
    () async {
      final today = DateTime(2026, 4, 22);
      final settings = const CalorieGoalSettings.empty()
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 1, 9),
            dailyKcalGoal: 2400,
            calculatorProfile: null,
          )
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 8, 9),
            dailyKcalGoal: 2350,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: DateTime(2026, 4),
              windowEndDate: DateTime(2026, 4, 7),
              trendWeightChangePerDay: -0.05,
              calculatedTdeeKcal: 2400,
              lowConfidence: false,
            ),
          );
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: settings,
      );
      final logRepository = FakeCalorieLogRepository();
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.freshness, CalorieLearnedTdeeFreshness.stale);
    },
  );

  test('stale learned TDEE refreshes latest completed cache window', () async {
    final today = DateTime(2026, 4, 28);
    final settings = const CalorieGoalSettings.empty()
        .applyGoalChange(
          changedAt: DateTime(2026, 4),
          dailyKcalGoal: 2400,
          calculatorProfile: null,
        )
        .applyGoalChange(
          changedAt: DateTime(2026, 4, 8),
          dailyKcalGoal: 2350,
          calculatorProfile: null,
          source: CalorieGoalSource.weeklyCheckIn,
          weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
            windowStartDate: DateTime(2026, 4),
            windowEndDate: DateTime(2026, 4, 7),
            trendWeightChangePerDay: -0.05,
            calculatedTdeeKcal: 2400,
            lowConfidence: false,
          ),
        )
        .applyGoalChange(
          changedAt: DateTime(2026, 4, 14),
          dailyKcalGoal: 2380,
          calculatorProfile: null,
          source: CalorieGoalSource.weeklyCheckIn,
          weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
            windowStartDate: DateTime(2026, 4, 8),
            windowEndDate: DateTime(2026, 4, 14),
            trendWeightChangePerDay: -0.04,
            calculatedTdeeKcal: 2380,
            lowConfidence: false,
          ),
        )
        .applyGoalChange(
          changedAt: DateTime(2026, 4, 14, 10),
          dailyKcalGoal: 2360,
          calculatorProfile: null,
          source: CalorieGoalSource.weeklyCheckIn,
          weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
            windowStartDate: DateTime(2026, 4, 15),
            windowEndDate: DateTime(2026, 4, 21),
            trendWeightChangePerDay: -0.03,
            calculatedTdeeKcal: 2360,
            lowConfidence: false,
          ),
        );
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: settings,
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            DateTime(2026, 4, 15).add(Duration(days: index, hours: 8)),
            2100 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: DateTime(2026, 4, 15), weightKg: 82),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 21), weightKg: 81.4),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.pendingWeeklyCheckIn, isNull);
    expect(
      checkInData.cacheWeeklyCheckIn?.windowStartDate,
      DateTime(2026, 4, 15),
    );
    expect(
      checkInData.cacheWeeklyCheckIn?.windowEndDate,
      DateTime(2026, 4, 21),
    );
    expect(checkInData.freshness, CalorieLearnedTdeeFreshness.stale);
    expect(checkInData.days, isNotEmpty);
  });

  test('dismissed pending summary skips heavy window calculation', () async {
    final today = DateTime(2026, 4, 22);
    final settings = const CalorieGoalSettings.empty()
        .applyGoalChange(
          changedAt: DateTime(2026, 4),
          dailyKcalGoal: 2400,
          calculatorProfile: null,
        )
        .applyGoalChange(
          changedAt: DateTime(2026, 4, 8),
          dailyKcalGoal: 2350,
          calculatorProfile: null,
          source: CalorieGoalSource.weeklyCheckIn,
          weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
            windowStartDate: DateTime(2026, 4),
            windowEndDate: DateTime(2026, 4, 7),
            trendWeightChangePerDay: -0.05,
            calculatedTdeeKcal: 2400,
            lowConfidence: false,
          ),
        )
        .copyWithPendingWeeklyCheckIn(
          PendingCalorieGoalWeeklyCheckIn(
            windowStartDate: DateTime(2026, 4, 8),
            windowEndDate: DateTime(2026, 4, 14),
            dueDate: DateTime(2026, 4, 15),
            dismissedAt: DateTime(2026, 4, 15, 10),
          ),
        );
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: settings,
    );
    final logRepository = FakeCalorieLogRepository();
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isTrue);
    expect(checkInData.pendingWeeklyCheckIn?.isDismissed, isTrue);
    expect(checkInData.isBlocked, isFalse);
    expect(checkInData.days, isEmpty);
    expect(checkInData.calculation, isNull);
    expect(checkInData.freshness, CalorieLearnedTdeeFreshness.stale);
    expect(checkInData.showDiaryHint, isFalse);
  });

  test(
    'first unresolved overdue window stays pending when multiple exist',
    () async {
      final today = DateTime(2026, 4, 22);
      final goalStart = DateTime(2026, 4);
      final settings = const CalorieGoalSettings.empty()
          .applyGoalChange(
            changedAt: goalStart,
            dailyKcalGoal: 2400,
            calculatorProfile: null,
          )
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 8, 10),
            dailyKcalGoal: 2350,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: DateTime(2026, 4),
              windowEndDate: DateTime(2026, 4, 7),
              trendWeightChangePerDay: -0.05,
              calculatedTdeeKcal: 2400,
              lowConfidence: false,
            ),
          );
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: settings,
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: <CalorieEntry>[
          for (var index = 0; index < 7; index += 1)
            _entry(
              'entry-$index',
              DateTime(2026, 4, 8).add(Duration(days: index, hours: 8)),
              2100 + (index * 10),
            ),
        ],
      );
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[
          ManualHealthWeightEntry(day: DateTime(2026, 4, 8), weightKg: 82),
          ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 81.4),
        ],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.hasPending, isTrue);
      expect(
        checkInData.pendingWeeklyCheckIn?.windowStartDate,
        DateTime(2026, 4, 8),
      );
      expect(
        checkInData.pendingWeeklyCheckIn?.windowEndDate,
        DateTime(2026, 4, 14),
      );
    },
  );

  test(
    'cached persisted summary does not block next unresolved window',
    () async {
      final today = DateTime(2026, 4, 22);
      final goalStart = DateTime(2026, 4, 8);
      final firstWindow = PendingCalorieGoalWeeklyCheckIn(
        windowStartDate: goalStart,
        windowEndDate: DateTime(2026, 4, 14),
        dueDate: DateTime(2026, 4, 15),
      );
      final settings = const CalorieGoalSettings.empty()
          .applyGoalChange(
            changedAt: goalStart,
            dailyKcalGoal: 2400,
            calculatorProfile: null,
          )
          .applyGoalChange(
            changedAt: DateTime(2026, 4, 15),
            dailyKcalGoal: 2580,
            calculatorProfile: null,
            source: CalorieGoalSource.weeklyCheckIn,
            weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
              windowStartDate: goalStart,
              windowEndDate: DateTime(2026, 4, 14),
              trendWeightChangePerDay: 0,
              calculatedTdeeKcal: 2580,
              lowConfidence: false,
            ),
          )
          .copyWithPendingWeeklyCheckIn(firstWindow);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: settings,
      );
      final logRepository = FakeCalorieLogRepository();
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.hasPending, isTrue);
      expect(
        checkInData.pendingWeeklyCheckIn?.windowStartDate,
        DateTime(2026, 4, 15),
      );
      expect(
        checkInData.pendingWeeklyCheckIn?.windowEndDate,
        DateTime(2026, 4, 21),
      );
    },
  );

  test('manual rerun resets weekly cadence anchor', () async {
    final today = DateTime(2026, 4, 27);
    final initialSettings = const CalorieGoalSettings.empty()
        .applyGoalChange(
          changedAt: DateTime(2026, 4),
          dailyKcalGoal: 2400,
          calculatorProfile: null,
        )
        .applyGoalChange(
          changedAt: DateTime(2026, 4, 15, 9),
          dailyKcalGoal: 2350,
          calculatorProfile: null,
          source: CalorieGoalSource.weeklyCheckIn,
          weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
            windowStartDate: DateTime(2026, 4, 8),
            windowEndDate: DateTime(2026, 4, 14),
            trendWeightChangePerDay: -0.08,
            calculatedTdeeKcal: 2450,
            lowConfidence: false,
          ),
        )
        .applyGoalChange(
          changedAt: DateTime(2026, 4, 20),
          dailyKcalGoal: 2100,
          calculatorProfile: const CalorieCalculatorProfile.defaults(),
          source: CalorieGoalSource.calculator,
        );
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: initialSettings,
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        for (var index = 0; index < 7; index += 1)
          _entry(
            'entry-$index',
            DateTime(2026, 4, 20).add(Duration(days: index, hours: 8)),
            2000 + (index * 10),
          ),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: DateTime(2026, 4, 20), weightKg: 82),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 26), weightKg: 81.4),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.hasPending, isTrue);
    expect(
      checkInData.pendingWeeklyCheckIn?.windowStartDate,
      DateTime(2026, 4, 20),
    );
    expect(
      checkInData.pendingWeeklyCheckIn?.windowEndDate,
      DateTime(2026, 4, 26),
    );
  });

  test(
    'future counting start pauses weekly check in during sandbox days',
    () async {
      final today = DateTime(2026, 4, 22);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: const CalorieGoalSettings.empty()
            .applyGoalChange(
              changedAt: DateTime(2026, 4),
              dailyKcalGoal: 2400,
              calculatorProfile: null,
            )
            .applyGoalChange(
              changedAt: DateTime(2026, 4, 8, 10),
              dailyKcalGoal: 2350,
              calculatorProfile: null,
              source: CalorieGoalSource.weeklyCheckIn,
              weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
                windowStartDate: DateTime(2026, 4),
                windowEndDate: DateTime(2026, 4, 7),
                trendWeightChangePerDay: -0.05,
                calculatedTdeeKcal: 2400,
                lowConfidence: false,
              ),
            )
            .applyGoalChange(
              changedAt: today,
              dailyKcalGoal: 2100,
              calculatorProfile: const CalorieCalculatorProfile.defaults(),
              countingStartDate: addLocalDays(today, 2),
            ),
      );
      final logRepository = FakeCalorieLogRepository();
      final manualRepository = FakeManualHealthWeightRepository(
        <ManualHealthWeightEntry>[],
      );
      addTearDown(logRepository.dispose);
      addTearDown(settingsRepository.dispose);

      final container = _createContainer(
        today: today,
        logRepository: logRepository,
        settingsRepository: settingsRepository,
        manualRepository: manualRepository,
      );
      addTearDown(container.dispose);

      final checkInData = await container
          .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
          .read();

      expect(checkInData.hasPending, isFalse);
      expect(checkInData.pendingWeeklyCheckIn, isNull);
    },
  );

  test('skipped intake day uses average of logged days in the window and '
      'still allows calculation', () async {
    final today = DateTime(2026, 4, 15);
    final goalStart = DateTime(2026, 4, 8);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        effectiveDate: goalStart,
      ).setSkippedIntakeDay(day: DateTime(2026, 4, 11), isSkipped: true),
    );
    final logRepository = FakeCalorieLogRepository(
      initialEntries: <CalorieEntry>[
        _entry('entry-0', DateTime(2026, 4, 8, 8), 2100),
        _entry('entry-1', DateTime(2026, 4, 9, 8), 2200),
        _entry('entry-2', DateTime(2026, 4, 10, 8), 2300),
        _entry('entry-4', DateTime(2026, 4, 12, 8), 2400),
        _entry('entry-5', DateTime(2026, 4, 13, 8), 2500),
        _entry('entry-6', DateTime(2026, 4, 14, 8), 2600),
      ],
    );
    final manualRepository = FakeManualHealthWeightRepository(
      <ManualHealthWeightEntry>[
        ManualHealthWeightEntry(day: goalStart, weightKg: 82),
        ManualHealthWeightEntry(
          day: addLocalDays(goalStart, 6),
          weightKg: 81.4,
        ),
      ],
    );
    addTearDown(logRepository.dispose);
    addTearDown(settingsRepository.dispose);

    final container = _createContainer(
      today: today,
      logRepository: logRepository,
      settingsRepository: settingsRepository,
      manualRepository: manualRepository,
    );
    addTearDown(container.dispose);

    final checkInData = await container
        .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
        .read();

    expect(checkInData.isReady, isTrue);
    final skippedDay = checkInData.days.firstWhere(
      (day) => day.day == DateTime(2026, 4, 11),
    );
    expect(skippedDay.isSkippedIntakeDay, isTrue);
    expect(skippedDay.resolvedIntakeKcal, closeTo(2350, 0.01));
  });
}
