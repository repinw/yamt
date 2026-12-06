import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_balance_loaded_metrics.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';

DiaryBudgetCardData _data({
  DiaryDayStatus status = DiaryDayStatus.today,
  bool isPauseDay = false,
  double dayLeftKcal = 1000,
  ({double protein, double carbs, double fat}) eaten = (
    protein: 50,
    carbs: 100,
    fat: 30,
  ),
  DiaryDayPlans? plans,
  DiaryBudgetNotCounting? notCounting,
  double targetKcal = 2000,
}) {
  DiaryBudgetMacro macro(DiaryBudgetMacroKind kind, double grams) =>
      (kind: kind, eaten: grams, planned: 0, target: 100);
  return DiaryBudgetCardData(
    day: DateTime(2026, 4, 27),
    status: status,
    metrics: DiaryDailyBalanceMetrics(
      bufferAdjustmentKcal: 0,
      realEatenKcal: targetKcal - dayLeftKcal,
      eatenKcal: targetKcal - dayLeftKcal,
      realDayLeftKcal: dayLeftKcal,
      dayLeftKcal: dayLeftKcal,
      targetKcal: targetKcal,
    ),
    isPauseDay: isPauseDay,
    notCounting: notCounting,
    plans: plans,
    macros: [
      macro(DiaryBudgetMacroKind.protein, eaten.protein),
      macro(DiaryBudgetMacroKind.carbs, eaten.carbs),
      macro(DiaryBudgetMacroKind.fat, eaten.fat),
    ],
  );
}

void main() {
  group('lowestMacro', () {
    test('is the macro with the lowest share of its target', () {
      expect(_data().lowestMacro, DiaryBudgetMacroKind.fat);
    });

    test('is none on a past day, a pause day, or with equal shares', () {
      expect(_data(status: DiaryDayStatus.past).lowestMacro, isNull);
      expect(_data(isPauseDay: true).lowestMacro, isNull);
      expect(
        _data(eaten: (protein: 40, carbs: 40, fat: 40)).lowestMacro,
        isNull,
      );
    });

    test('is none once every macro reached its target', () {
      expect(
        _data(eaten: (protein: 120, carbs: 100, fat: 110)).lowestMacro,
        isNull,
      );
    });

    test('a future day has one', () {
      expect(
        _data(status: DiaryDayStatus.planned).lowestMacro,
        DiaryBudgetMacroKind.fat,
      );
    });
  });

  group('kcal left', () {
    const plans = DiaryDayPlans(
      isOffered: true,
      counted: true,
      kcal: 300,
      protein: 10,
      carbs: 50,
      fat: 5,
    );

    test('counted plans come off what is left', () {
      final data = _data(plans: plans);

      expect(data.countsPlans, isTrue);
      expect(data.leftKcal, 700);
    });

    test('plans the user does not count leave it as it is', () {
      final data = _data(
        plans: const DiaryDayPlans(
          isOffered: true,
          counted: false,
          kcal: 300,
          protein: 10,
          carbs: 50,
          fat: 5,
        ),
      );

      expect(data.countsPlans, isFalse);
      expect(data.leftKcal, 1000);
    });

    test('is over below zero, but never on a pause day', () {
      expect(_data(dayLeftKcal: -1).isOver, isTrue);
      expect(_data(dayLeftKcal: 200, plans: plans).isOver, isTrue);
      expect(_data(dayLeftKcal: -500, isPauseDay: true).isOver, isFalse);
    });
  });

  group('plans by status', () {
    const plans = DiaryDayPlans(
      isOffered: true,
      counted: true,
      kcal: 300,
      protein: 10,
      carbs: 50,
      fat: 5,
    );
    const offeredOnly = DiaryDayPlans(
      isOffered: true,
      counted: false,
      kcal: 300,
      protein: 10,
      carbs: 50,
      fat: 5,
    );
    const none = DiaryDayPlans(
      isOffered: false,
      counted: false,
      kcal: 0,
      protein: 0,
      carbs: 0,
      fat: 0,
    );

    test('counted plans on today are offered, counted and included', () {
      final data = _data(plans: plans);

      expect(data.offersPlans, isTrue);
      expect(data.countsPlans, isTrue);
      expect(data.countedPlannedKcal, 300);
      expect(data.isPlannedDay, isFalse);
      expect(data.includesPlans, isTrue);
    });

    test('offered but uncounted plans add nothing and are not included', () {
      final data = _data(plans: offeredOnly);

      expect(data.offersPlans, isTrue);
      expect(data.countsPlans, isFalse);
      expect(data.countedPlannedKcal, 0);
      expect(data.includesPlans, isFalse);
    });

    test('a day without plans offers, counts and adds nothing', () {
      for (final given in <DiaryDayPlans?>[null, none]) {
        final data = _data(plans: given);

        expect(data.offersPlans, isFalse);
        expect(data.countsPlans, isFalse);
        expect(data.countedPlannedKcal, 0);
        expect(data.includesPlans, isFalse);
      }
    });

    test('a planned day includes its plans but adds 0 on top', () {
      final data = _data(status: DiaryDayStatus.planned, plans: none);

      expect(data.isPlannedDay, isTrue);
      expect(data.offersPlans, isFalse);
      expect(data.countedPlannedKcal, 0);
      expect(data.includesPlans, isTrue);
      expect(data.leftKcal, 1000);
    });

    test('past and after-closed-day follow the plans they are given', () {
      expect(
        _data(status: DiaryDayStatus.past, plans: none).includesPlans,
        isFalse,
      );
      expect(
        _data(
          status: DiaryDayStatus.afterClosedDay,
          plans: plans,
        ).includesPlans,
        isTrue,
      );
      expect(
        _data(
          status: DiaryDayStatus.afterClosedDay,
          plans: plans,
        ).countedPlannedKcal,
        300,
      );
    });
  });

  group('paceKcal', () {
    final day = DateTime(2026, 4, 27);

    DiaryDailyBalanceMetrics daily(double target) => DiaryDailyBalanceMetrics(
      bufferAdjustmentKcal: 0,
      realEatenKcal: 0,
      eatenKcal: 0,
      realDayLeftKcal: target,
      dayLeftKcal: target,
      targetKcal: target,
    );

    DiaryBalanceCardData loaded({
      double target = 2000,
      bool isPauseDay = false,
    }) => DiaryBalanceCardData.loaded(
      loadedMetrics: DiaryBalanceLoadedMetrics(
        selectedDay: day,
        status: DiaryDayStatus.today,
        daily: daily(target),
        state: DiaryBalanceLoadedState(
          isPauseDay: isPauseDay,
          showGameControls: false,
          runWeekNumber: 1,
        ),
      ),
    );

    DiaryBalanceNotCountingDayData notCounting(double target) =>
        DiaryBalanceNotCountingDayData(
          day: day,
          startDate: DateTime(2026, 4, 29),
          daily: daily(target),
        );

    double? paceKcal(DiaryBalanceCardData card, {double? paceShare}) =>
        DiaryBudgetCardData.from(
          card: card,
          today: day,
          paceShare: paceShare,
        ).paceKcal;

    test("is the day's target times the share due by now", () {
      expect(paceKcal(loaded(), paceShare: 0.25), 500);
      expect(paceKcal(loaded(target: 2218), paceShare: 0.5), 1109);
      expect(paceKcal(loaded(), paceShare: 1), 2000);
    });

    test('is 0 before the day starts, so the marker still shows', () {
      expect(paceKcal(loaded(), paceShare: 0), 0);
    });

    test('is null without a share, which is the marker off or a day that '
        'is not today', () {
      expect(paceKcal(loaded()), isNull);
    });

    test('is null on a pause day, which has no target to pace', () {
      expect(paceKcal(loaded(isPauseDay: true), paceShare: 0.5), isNull);
    });

    test('marks a practice day and a day before a restart against their '
        'own target', () {
      expect(
        paceKcal(
          DiaryBalanceCardData.practiceDay(practiceDay: notCounting(1200)),
          paceShare: 0.5,
        ),
        600,
      );
      expect(
        paceKcal(
          DiaryBalanceCardData.scheduledRestart(
            scheduledRestart: notCounting(1600),
          ),
          paceShare: 0.25,
        ),
        400,
      );
    });
  });

  group('runWeekDayCount', () {
    final monday = DateTime(2026, 11, 16);
    const daily = DiaryDailyBalanceMetrics(
      bufferAdjustmentKcal: 0,
      realEatenKcal: 0,
      eatenKcal: 0,
      realDayLeftKcal: 2200,
      dayLeftKcal: 2200,
      targetKcal: 2200,
    );

    WeekBalance balanceOf(int dayCount) => WeekBalance(
      mode: WeekBalanceMode.show,
      weightGoal: CalorieGoalMode.lose,
      days: [
        for (var i = 0; i < dayCount; i++)
          WeekBalanceDay(
            date: addLocalDays(monday, i),
            goalKcal: 2200,
            eatenKcal: 0,
            hasEntries: false,
            isPauseDay: false,
            balanceBeforeKcal: 0,
            daysLeft: 1,
            carryoverKcal: 0,
          ),
      ],
    );

    int countOf(DiaryBalanceCardData card) =>
        DiaryBudgetCardData.from(card: card, today: monday).runWeekDayCount;

    DiaryBalanceCardData loaded(WeekBalance? weekBalance) =>
        DiaryBalanceCardData.loaded(
          loadedMetrics: DiaryBalanceLoadedMetrics(
            selectedDay: addLocalDays(monday, 1),
            status: DiaryDayStatus.planned,
            daily: daily,
            state: const DiaryBalanceLoadedState(
              isPauseDay: false,
              showGameControls: false,
              runWeekNumber: 1,
            ),
            weekBalance: weekBalance,
          ),
        );

    test('K51: a run cut short to three days has three days', () {
      expect(countOf(loaded(balanceOf(3))), 3);
    });

    test('the run week starts on the first day of the goal run', () {
      expect(
        DiaryBudgetCardData.from(
          card: loaded(balanceOf(7)),
          today: monday,
        ).runWeekStart,
        monday,
      );
      expect(
        DiaryBudgetCardData.from(
          card: loaded(null),
          today: monday,
        ).runWeekStart,
        isNull,
      );
    });

    test('a full run has seven days', () {
      expect(countOf(loaded(balanceOf(7))), 7);
    });

    test('is seven without a week balance and on a day that does not '
        'count', () {
      expect(countOf(loaded(null)), 7);
      expect(
        countOf(
          DiaryBalanceCardData.practiceDay(
            practiceDay: DiaryBalanceNotCountingDayData(
              day: monday,
              startDate: DateTime(2026, 11, 18),
              daily: daily,
            ),
          ),
        ),
        7,
      );
    });

    test('the plain constructor keeps seven days', () {
      expect(_data().runWeekDayCount, 7);
    });
  });

  group('hitsTarget', () {
    test('holds exactly 5 % below and above the target', () {
      expect(_data(dayLeftKcal: 100).hitsTarget, isTrue);
      expect(_data(dayLeftKcal: -100).hitsTarget, isTrue);
      expect(_data(dayLeftKcal: 0).hitsTarget, isTrue);
    });

    test('does not hold just outside 5 %', () {
      expect(_data(dayLeftKcal: 100.5).hitsTarget, isFalse);
      expect(_data(dayLeftKcal: -100.5).hitsTarget, isFalse);
      expect(_data().hitsTarget, isFalse);
    });

    test('never holds on a pause day or a day that does not count', () {
      expect(_data(dayLeftKcal: 0, isPauseDay: true).hitsTarget, isFalse);
      expect(
        _data(
          dayLeftKcal: 0,
          notCounting: DiaryBudgetPracticeDay(DateTime(2026, 5)),
        ).hitsTarget,
        isFalse,
      );
      expect(
        _data(
          dayLeftKcal: 0,
          notCounting: DiaryBudgetRunEnded(DateTime(2026, 5)),
        ).hitsTarget,
        isFalse,
      );
    });

    test('never holds without a target', () {
      expect(_data(targetKcal: 0, dayLeftKcal: 0).hitsTarget, isFalse);
    });

    DiaryDayPlans plans(double kcal, {bool counted = true}) => DiaryDayPlans(
      isOffered: true,
      counted: counted,
      kcal: kcal,
      protein: 0,
      carbs: 0,
      fat: 0,
    );

    test('holds when eaten and planned land on the target', () {
      expect(_data(plans: plans(1000)).hitsTarget, isTrue);
      expect(_data(dayLeftKcal: 2000, plans: plans(2000)).hitsTarget, isTrue);
    });

    test('counts plans the user does not count toward what is left', () {
      expect(_data(plans: plans(1000, counted: false)).hitsTarget, isTrue);
    });

    test('does not hold when eaten and planned go over the band', () {
      expect(_data(dayLeftKcal: 0, plans: plans(300)).hitsTarget, isFalse);
    });
  });
}
