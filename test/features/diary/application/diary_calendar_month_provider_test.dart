import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/diary/application/diary_calendar_month_provider.dart';
import 'package:yamt/features/diary/domain/diary_calendar_month.dart';

import '../acceptance/acceptance_harness.dart' hide WeekBalanceMode;

DateTime _december(int day) => DateTime(2026, 12, day);

final DateTime _monday = _december(14);

/// The example of KA1 to KA11: today is Monday, 14 December, the goal of
/// 2.000 counts since 27 November.
DiaryAcceptanceHarness _account({
  DateTime? now,
  Map<DateTime, double>? eaten,
  Set<DateTime> pauseDays = const {},
  Set<DateTime> trainingDays = const {},
  Map<DateTime, double> planned = const {},
  GoalChange? goalChange,
}) => DiaryAcceptanceHarness(
  now: morningOf(now ?? _monday),
  goalStart: DateTime(2026, 11, 27),
  goalKcal: 2000,
  eaten:
      eaten ??
      {
        for (final day in [1, 2, 4, 6, 7, 11]) _december(day): 2000,
        for (final day in [3, 5, 8, 9]) _december(day): 2600,
        for (final day in [12, 13, 14]) _december(day): 2000,
      },
  pauseDays: pauseDays,
  trainingDays: trainingDays,
  planned: planned,
  goalChange: goalChange,
);

ProviderContainer _container(DiaryAcceptanceHarness account) {
  final container = ProviderContainer(overrides: account.overrides());
  addTearDown(container.dispose);
  return container;
}

Future<DiaryCalendarMonth> _month(
  DiaryAcceptanceHarness account, [
  DateTime? month,
]) async {
  final container = _container(account);
  final sub = container.listen(
    diaryCalendarMonthProvider(month ?? _december(1)).future,
    (_, _) {},
  );
  addTearDown(sub.close);
  return await sub.read();
}

void main() {
  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  test('KA2: 6 of 10 days; today, pause days and empty days do not '
      'count', () async {
    final month = await _month(
      _account(pauseDays: {_december(12), _december(13)}),
    );

    expect(month.hitDays, {
      for (final day in [1, 2, 4, 6, 7, 11]) _december(day),
    });
    expect(month.countedDayCount, 10);
  });

  test('KA2: a month ahead and the first day of the goal count no '
      'day', () async {
    final ahead = await _month(_account(), DateTime(2027));
    expect(ahead.countedDayCount, 0);
    expect(ahead.hitDays, isEmpty);

    final first = await _month(
      _account(now: DateTime(2026, 11, 27), eaten: const {}),
      DateTime(2026, 11),
    );
    expect(first.countedDayCount, 0);
  });

  test('KA2: days before the goal and days between two goals do not '
      'count', () async {
    final november = await _month(
      _account(
        eaten: {
          for (var day = 20; day <= 30; day += 1) DateTime(2026, 11, day): 2000,
        },
      ),
      DateTime(2026, 11),
    );
    // 27, 28, 29 and 30 November.
    expect(november.countedDayCount, 4);

    // Set on 8 December, counts from 11 December: 8, 9 and 10 are practice.
    final december = await _month(
      _account(
        goalChange: GoalChange(
          setOn: _december(8),
          countsFrom: _december(11),
          kcal: 2600,
        ),
      ),
    );
    expect(december.countedDayCount, 10);
    expect(december.hitDays, {
      for (final day in [1, 2, 4, 6, 7]) _december(day),
    });
  });

  test('KA1: a training day counts against its own higher goal', () async {
    final month = await _month(
      _account(
        eaten: {_december(1): 2250, _december(2): 2250},
        trainingDays: {_december(1)},
      ),
    );

    expect(month.hitDays, {_december(1)});
    expect(month.countedDayCount, 2);
  });

  test('KA1: a plan of a past day that was not eaten does not count', () async {
    final month = await _month(
      _account(eaten: {_december(10): 1500}, planned: {_december(10): 500}),
    );

    expect(month.hitDays, isEmpty);
    expect(month.countedDayCount, 1);
  });

  group('KA1: the budget is the one with the carryover', () {
    // Monday to Wednesday left 400 kcal over the four days from Thursday on.
    Future<bool> thursdayHits(double eaten, WeekBalanceMode mode) async {
      final account = DiaryAcceptanceHarness(
        now: morningOf(runDay(4)),
        eaten: {
          runDay(0): 1800,
          runDay(1): 2200,
          runDay(2): 2200,
          runDay(3): eaten,
        },
      );
      await account.settings.saveSettings(
        (await account.settings.readSettings()).copyWith(weekBalanceMode: mode),
      );
      final month = await _month(account, DateTime(2026, 11));
      return month.hitDays.contains(runDay(3));
    }

    for (final (eaten, mode, hits) in [
      (2310.0, WeekBalanceMode.carryover, true),
      (2310.0, WeekBalanceMode.show, true),
      (2350.0, WeekBalanceMode.carryover, true),
      (2350.0, WeekBalanceMode.show, false),
    ]) {
      test('$eaten kcal in $mode: $hits', () async {
        expect(await thursdayHits(eaten, mode), hits);
      });
    }

    test('also for a section that began in the month before', () async {
      final account = DiaryAcceptanceHarness(
        now: morningOf(_december(3)),
        goalStart: DateTime(2026, 11, 28),
        eaten: {
          DateTime(2026, 11, 28): 1800,
          DateTime(2026, 11, 29): 2000,
          DateTime(2026, 11, 30): 2200,
          _december(1): 2350,
        },
      );
      await account.settings.saveSettings(
        (await account.settings.readSettings()).copyWith(
          weekBalanceMode: WeekBalanceMode.carryover,
        ),
      );

      final month = await _month(account);

      expect(month.hitDays, {_december(1)});
    });
  });

  test('KA1: with carryover, a new goal ends the section and what it '
      'carried', () async {
    // The section from 4 December ends on 7 December: the plus of its days
    // does not reach the section that starts with the goal of 8 December.
    final account = _account(
      now: _december(10),
      eaten: {
        _december(4): 1700,
        _december(5): 1700,
        _december(6): 2150,
        _december(8): 2600,
        _december(9): 2350,
      },
      goalChange: GoalChange(
        setOn: _december(8),
        countsFrom: _december(8),
        kcal: 2600,
      ),
    );
    await account.settings.saveSettings(
      (await account.settings.readSettings()).copyWith(
        weekBalanceMode: WeekBalanceMode.carryover,
      ),
    );

    final month = await _month(account);

    expect(month.hitDays, {_december(6), _december(8)});
    expect(month.countedDayCount, 5);
  });

  test('KA10: retry also loads a failed budget again', () async {
    var fails = true;
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ..._account().overrides(),
        // Fails like the real budget: with the offsets it stands on.
        calorieBudgetSettingsProvider.overrideWith((ref) async {
          await ref.watch(goalTdeeOffsetsByDayProvider.future);
          if (fails) throw StateError('offline');
          return await ref.watch(calorieGoalControllerProvider.future);
        }),
      ],
    );
    addTearDown(container.dispose);
    final provider = diaryCalendarMonthProvider(_december(1));
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    expect(sub.read().hasError, isTrue);

    fails = false;
    container.read(provider.notifier).retry();
    await pumpEventQueue();
    expect(sub.read().hasError, isFalse);
    // Without pause days, 12 and 13 December count too.
    expect(sub.read().requireValue.countedDayCount, 12);
  });

  test('KA4, KA5: training and pause days up to today', () async {
    final month = await _month(
      _account(
        trainingDays: {
          for (final day in [2, 4, 7, 9, 11, 13, 14, 16, 18]) _december(day),
        },
        pauseDays: {_december(12), _december(13), _december(17)},
      ),
    );

    expect(month.trainingDays, {
      for (final day in [2, 4, 7, 9, 11, 14]) _december(day),
    });
    expect(month.pauseDays, {_december(12), _december(13)});
  });

  group('KA7: the running section', () {
    Future<DiaryRunningSection?> section(DiaryAcceptanceHarness account) async {
      final container = _container(account);
      final sub = container.listen(diaryRunningSectionProvider, (_, _) {});
      addTearDown(sub.close);
      await container
          .listen(calorieGoalControllerProvider.future, (_, _) {})
          .read();
      return sub.read();
    }

    test('runs seven days from its start', () async {
      expect(await section(_account()), (
        start: _december(11),
        end: _december(17),
      ));
    });

    test('is missing while a new goal waits for its start', () async {
      final waiting = _account(
        goalChange: GoalChange(
          setOn: _monday,
          countsFrom: _december(16),
          kcal: 2200,
        ),
      );
      expect(await section(waiting), isNull);
    });

    test('is missing before the goal counts', () async {
      expect(await section(_account(now: DateTime(2026, 11, 20))), isNull);
    });
  });
}
