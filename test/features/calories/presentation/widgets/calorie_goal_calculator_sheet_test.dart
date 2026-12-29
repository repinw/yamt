import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_activity_level_option.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_source.dart';
import 'package:yamt/features/calories/domain/calorie_goal_weekly_check_in_snapshot.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_body_summary.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_calculator_keys.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_calculator_reset_sheet.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_calculator_sheet.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calories_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/root_navigator_test_utils.dart';
import '../../support/fake_calories_repositories.dart';

Widget _buildHarness({
  required FakeCalorieSettingsRepository settingsRepository,
  CalorieGoalSettings initialSettings = const CalorieGoalSettings.empty(),
  FakeCalorieLogRepository? logRepository,
  String locale = 'en',
}) {
  final container = ProviderContainer(
    overrides: [
      calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
      if (logRepository != null)
        calorieLogRepositoryProvider.overrideWithValue(logRepository),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return FilledButton(
              onPressed: () {
                unawaited(
                  showCalorieGoalCalculatorSheet(
                    context,
                    initialSettings: initialSettings,
                  ),
                );
              },
              child: const Text('Open'),
            );
          },
        ),
      ),
    ),
  );
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

Future<void> _ensureSaveButtonVisible(WidgetTester tester) async {
  await tester.ensureVisible(
    find.byKey(CalorieGoalCalculatorSheetKeys.saveButton),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapNext(WidgetTester tester) async {
  await tester.ensureVisible(
    find.byKey(CalorieGoalCalculatorSheetKeys.nextButton),
  );
  await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.nextButton));
  await tester.pumpAndSettle();
}

Future<void> _tapBack(WidgetTester tester) async {
  await tester.ensureVisible(
    find.byKey(CalorieGoalCalculatorSheetKeys.backButton),
  );
  await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.backButton));
  await tester.pumpAndSettle();
}

Future<void> _goToResultsWithDefaults(WidgetTester tester) async {
  // Without a profile the flow asks sex, weight, height, and age; with one it
  // lists the body data in one step. Both end in activity, goal mode, and the
  // results (maintain default).
  while (find
      .byKey(CalorieGoalCalculatorSheetKeys.nextButton)
      .evaluate()
      .isNotEmpty) {
    await _tapNext(tester);
  }
}

CalorieGoalSettings _learnedTdeeSettings() {
  final goalStartDate = DateTime(2026, 4, 10);
  return CalorieGoalSettings.single(
    dailyKcalGoal: 2450,
    calculatorProfile: const CalorieCalculatorProfile(
      sex: CalorieCalculatorSex.female,
      weightKg: 65,
      heightCm: 170,
      ageYears: 28,
      activityLevel: 1.7,
      goalMode: CalorieGoalMode.maintain,
      goalSpeedKgPerWeek: 0,
    ),
    effectiveDate: goalStartDate,
    countingStartDate: goalStartDate,
    source: CalorieGoalSource.calculator,
    weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
      windowStartDate: addLocalDays(goalStartDate, -7),
      windowEndDate: addLocalDays(goalStartDate, -1),
      trendWeightChangePerDay: -0.08,
      calculatedTdeeKcal: 2450,
      lowConfidence: false,
    ),
  );
}

void main() {
  testWidgets('calculator sheet opens on root navigator by default', (
    tester,
  ) async {
    final rootObserver = RecordingNavigatorObserver();
    final nestedObserver = RecordingNavigatorObserver();
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          calorieSettingsRepositoryProvider.overrideWithValue(repository),
        ],
        child: nestedNavigatorHarness(
          rootObserver: rootObserver,
          nestedObserver: nestedObserver,
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          child: Scaffold(
            body: Builder(
              builder: (context) {
                return FilledButton(
                  onPressed: () {
                    unawaited(
                      showCalorieGoalCalculatorSheet(
                        context,
                        initialSettings: const CalorieGoalSettings.empty(),
                      ),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        ),
      ),
    );

    rootObserver.clear();
    nestedObserver.clear();
    await _openSheet(tester);

    expectRootPopupRoutePushed(
      rootObserver: rootObserver,
      nestedObserver: nestedObserver,
    );
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.stepCounter),
      findsOneWidget,
    );
  });

  testWidgets('reset sheet opens on root navigator by default', (tester) async {
    final rootObserver = RecordingNavigatorObserver();
    final nestedObserver = RecordingNavigatorObserver();

    await tester.pumpWidget(
      ProviderScope(
        child: nestedNavigatorHarness(
          rootObserver: rootObserver,
          nestedObserver: nestedObserver,
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          child: Scaffold(
            body: Builder(
              builder: (context) {
                return FilledButton(
                  onPressed: () {
                    unawaited(
                      showCalorieGoalCalculatorResetSheet(
                        context,
                        initialSettings: const CalorieGoalSettings.empty(),
                      ),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        ),
      ),
    );

    rootObserver.clear();
    nestedObserver.clear();
    await _openSheet(tester);

    expectRootPopupRoutePushed(
      rootObserver: rootObserver,
      nestedObserver: nestedObserver,
    );
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.stepCounter),
      findsOneWidget,
    );
  });

  testWidgets('routes learned TDEE settings to learned TDEE sheet', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        initialSettings: _learnedTdeeSettings(),
      ),
    );
    await _openSheet(tester);

    expect(find.byKey(CalorieLearnedTdeeSheetKeys.sheet), findsOneWidget);
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.stepCounter),
      findsNothing,
    );
  });

  testWidgets('asks values step by step before showing results', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildHarness(settingsRepository: repository));
    await _openSheet(tester);

    expect(find.text('Sex'), findsOneWidget);
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.weightField),
      findsNothing,
    );
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.stepCounter),
      findsOneWidget,
    );

    await _tapNext(tester);
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.weightField),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.weightField),
      '70',
    );
    await tester.pumpAndSettle();

    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);

    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.resultsCard),
      findsOneWidget,
    );
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalStartCard),
      findsOneWidget,
    );
    expect(find.text('1,680 kcal'), findsOneWidget);
  });

  testWidgets(
    'activity step shows selectable options instead of a text field',
    (tester) async {
      final repository = FakeCalorieSettingsRepository();
      addTearDown(repository.dispose);

      await tester.pumpWidget(_buildHarness(settingsRepository: repository));
      await _openSheet(tester);

      await _tapNext(tester);
      await _tapNext(tester);
      await _tapNext(tester);
      await _tapNext(tester);

      expect(
        find.byKey(CalorieGoalCalculatorSheetKeys.activityLevelOptions),
        findsOneWidget,
      );
      expect(
        find.byKey(
          CalorieGoalCalculatorSheetKeys.activityLevelOption(
            CalorieActivityLevelOption.low.name,
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNothing);

      final highActivityOption = find.byKey(
        CalorieGoalCalculatorSheetKeys.activityLevelOption(
          CalorieActivityLevelOption.high.name,
        ),
      );
      await tester.ensureVisible(highActivityOption);
      await tester.tap(highActivityOption);
      await tester.pumpAndSettle();
      await _tapNext(tester);
      await _tapNext(tester);

      expect(find.text('3,071 kcal'), findsNWidgets(2));
    },
  );

  testWidgets('maintain mode disables goal speed and restores previous value', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildHarness(settingsRepository: repository));
    await _openSheet(tester);

    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);

    await tester.tap(find.text('Lose'));
    await tester.pumpAndSettle();
    await _tapNext(tester);

    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalSpeedField),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalSpeedField),
      '0.75',
    );
    await tester.pumpAndSettle();

    await _tapBack(tester);
    await tester.tap(find.text('Maintain'));
    await tester.pumpAndSettle();
    await _tapNext(tester);

    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalSpeedField),
      findsNothing,
    );
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.resultsCard),
      findsOneWidget,
    );

    await _tapBack(tester);
    await tester.tap(find.text('Gain'));
    await tester.pumpAndSettle();
    await _tapNext(tester);

    final restoredField = tester.widget<TextField>(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalSpeedField),
    );
    expect(restoredField.controller?.text, '0.75');
  });

  testWidgets('shows warning and clamps result to 1200 kcal', (tester) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildHarness(settingsRepository: repository));
    await _openSheet(tester);

    await _tapNext(tester);
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.weightField),
      '50',
    );
    await _tapNext(tester);
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.heightField),
      '155',
    );
    await _tapNext(tester);
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.ageField),
      '60',
    );
    await _tapNext(tester);
    final noneActivityOption = find.byKey(
      CalorieGoalCalculatorSheetKeys.activityLevelOption(
        CalorieActivityLevelOption.none.name,
      ),
    );
    await tester.ensureVisible(noneActivityOption);
    await tester.tap(noneActivityOption);
    await tester.pumpAndSettle();
    await _tapNext(tester);
    await tester.tap(find.text('Lose'));
    await tester.pumpAndSettle();
    await _tapNext(tester);
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.targetWeightField),
      '45',
    );
    await tester.enterText(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalSpeedField),
      '0.75',
    );
    await tester.pumpAndSettle();
    await _tapNext(tester);

    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.warningCard),
      findsOneWidget,
    );
    expect(find.text('1,200 kcal'), findsOneWidget);
  });

  testWidgets('successful save closes the sheet and persists the profile', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildHarness(settingsRepository: repository));
    await _openSheet(tester);

    await _goToResultsWithDefaults(tester);
    await _ensureSaveButtonVisible(tester);
    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    // The save button spins while the start day question is open (#721).
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(
      find.byKey(CalorieGoalStartFoodTrackingDialogKeys.noButton),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calorie calculator'), findsNothing);
    final settings = await repository.readSettings();
    expect(settings.calculatorProfile, isNotNull);
    expect(settings.dailyKcalGoal, 2136);
  });

  testWidgets('a double tap on save asks once and saves once (#703)', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);
    final reading = Completer<void>();
    final logRepository = FakeCalorieLogRepository()
      ..onReadEntriesForDay = (_) async {
        await reading.future;
        return const [];
      };
    addTearDown(logRepository.dispose);

    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        logRepository: logRepository,
      ),
    );
    await _openSheet(tester);
    await _goToResultsWithDefaults(tester);
    await _ensureSaveButtonVisible(tester);

    var saves = 0;
    repository.onSaveSettings = (_) async => saves++;

    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    await tester.pump();
    // The steps are locked while the save reads today (#721).
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is IgnorePointer &&
            widget.ignoring &&
            widget.child is AnimatedSwitcher,
      ),
      findsOneWidget,
    );
    reading.complete();
    // The save button spins while the start day question is open (#721).
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.byKey(CalorieGoalStartFoodTrackingDialogKeys.noButton),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(CalorieGoalStartFoodTrackingDialogKeys.noButton),
    );
    await tester.pumpAndSettle();
    expect(saves, 1);
  });

  testWidgets('save failure keeps the sheet open and shows feedback', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository()..saveShouldFail = true;
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildHarness(settingsRepository: repository));
    await _openSheet(tester);

    await _goToResultsWithDefaults(tester);
    await _ensureSaveButtonVisible(tester);
    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    // The save button spins while the start day question is open (#721).
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(
      find.byKey(CalorieGoalStartFoodTrackingDialogKeys.noButton),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calorie calculator'), findsOneWidget);
    expect(
      find.text('Could not save the calculated calorie target.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed read of today shows the error (#710)', (tester) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);
    final logRepository = FakeCalorieLogRepository()
      ..onReadEntriesForDay = (_) async => throw StateError('offline');
    addTearDown(logRepository.dispose);

    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        logRepository: logRepository,
      ),
    );
    await _openSheet(tester);
    await _goToResultsWithDefaults(tester);
    await _ensureSaveButtonVisible(tester);
    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    await tester.pumpAndSettle();

    expect(find.text('Calorie calculator'), findsOneWidget);
    expect(
      find.text('Could not save the calculated calorie target.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(CalorieGoalCalculatorSheetKeys.saveButton),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('keeps existing goal start date when editing calculator goal', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    final goalStartDate = DateTime(2026, 4, 10, 16, 30);
    final countingStartDate = DateTime(2026, 4, 12);
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2136,
          calculatorProfile: const CalorieCalculatorProfile(
            sex: CalorieCalculatorSex.male,
            weightKg: 80,
            heightCm: 180,
            ageYears: 30,
            activityLevel: 1.2,
            goalMode: CalorieGoalMode.maintain,
            goalSpeedKgPerWeek: 0,
          ),
          effectiveDate: goalStartDate,
          countingStartDate: countingStartDate,
          source: CalorieGoalSource.calculator,
        ),
      ),
    );
    await _openSheet(tester);
    await _goToResultsWithDefaults(tester);

    final goalStartValue = tester.widget<Text>(
      find.byKey(CalorieGoalCalculatorSheetKeys.goalStartValue),
    );

    expect(
      goalStartValue.data,
      DateFormat.yMMMd('en').format(countingStartDate),
    );
  });

  testWidgets('save keeps future official start for existing sandbox goal', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    final futureGoalStart = addLocalDays(DateTime.now(), 2);
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 1680,
          calculatorProfile: const CalorieCalculatorProfile.defaults(),
          effectiveDate: DateTime.now(),
          countingStartDate: futureGoalStart,
          source: CalorieGoalSource.calculator,
        ),
      ),
    );
    await _openSheet(tester);
    await _goToResultsWithDefaults(tester);
    await _ensureSaveButtonVisible(tester);

    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save the calculated calorie target.'),
      findsNothing,
    );
    final settings = await repository.readSettings();
    expect(
      settings.latestGoalEntry?.effectiveCountingStartDate,
      DateTime(
        futureGoalStart.year,
        futureGoalStart.month,
        futureGoalStart.day,
      ),
    );
  });

  testWidgets('lists known body data instead of asking it again', (
    tester,
  ) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2136,
          calculatorProfile: const CalorieCalculatorProfile.defaults(),
          effectiveDate: DateTime(2026, 4, 10),
          source: CalorieGoalSource.calculator,
        ),
      ),
    );
    await _openSheet(tester);

    expect(find.text('Your body data'), findsOneWidget);
    expect(find.text('180 cm'), findsOneWidget);
    expect(find.byKey(CalorieGoalBodySummary.editInProfileKey), findsOneWidget);

    await _tapNext(tester);

    expect(find.byKey(CalorieGoalCalculatorSheetKeys.weightField), findsOne);
    await _tapNext(tester);
    expect(
      find.byKey(CalorieGoalCalculatorSheetKeys.heightField),
      findsNothing,
    );
    expect(find.byKey(CalorieGoalCalculatorSheetKeys.ageField), findsNothing);
  });

  testWidgets('A4: a saved age of 17 still gets a new goal', (tester) async {
    final repository = FakeCalorieSettingsRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      _buildHarness(
        settingsRepository: repository,
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2136,
          calculatorProfile: const CalorieCalculatorProfile.defaults().copyWith(
            ageYears: 17,
            birthDate: DateTime(2009, 5, 5),
          ),
          effectiveDate: DateTime(2026, 4, 10),
          source: CalorieGoalSource.calculator,
        ),
      ),
    );
    await _openSheet(tester);
    await _goToResultsWithDefaults(tester);
    await _ensureSaveButtonVisible(tester);
    await tester.tap(find.byKey(CalorieGoalCalculatorSheetKeys.saveButton));
    await tester.pumpAndSettle();

    final settings = await repository.readSettings();
    final profile = settings.latestGoalEntry?.calculatorProfile;
    expect(profile?.ageYears, 17);
    expect(profile?.birthDate, DateTime(2009, 5, 5));
  });

  for (final (locale, message) in [
    ('de', 'Bitte gib ein Alter von 18 bis 100 Jahren ein.'),
    ('en', 'Please enter an age from 18 to 100.'),
  ]) {
    testWidgets('A3: a typed age has to be 18 to 100 ($locale)', (
      tester,
    ) async {
      final repository = FakeCalorieSettingsRepository();
      addTearDown(repository.dispose);
      await tester.pumpWidget(
        _buildHarness(settingsRepository: repository, locale: locale),
      );
      await _openSheet(tester);

      final ageField = find.byKey(CalorieGoalCalculatorSheetKeys.ageField);
      await _tapNext(tester);
      await tester.enterText(
        find.byKey(CalorieGoalCalculatorSheetKeys.weightField),
        '70',
      );
      await _tapNext(tester);
      await tester.enterText(
        find.byKey(CalorieGoalCalculatorSheetKeys.heightField),
        '170',
      );
      await _tapNext(tester);

      for (final age in ['17', '101']) {
        await tester.enterText(ageField, age);
        await tester.pump();
        expect(find.text(message), findsOneWidget, reason: age);
        await _tapNext(tester);
        expect(ageField, findsOneWidget, reason: age);
      }
      for (final age in ['18', '100']) {
        await tester.enterText(ageField, age);
        await tester.pump();
        expect(find.text(message), findsNothing, reason: age);
        await _tapNext(tester);
        expect(ageField, findsNothing, reason: age);
        await _tapBack(tester);
      }
    });
  }
}
