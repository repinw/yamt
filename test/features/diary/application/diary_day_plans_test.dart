import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

import '../support/diary_dashboard_test_support.dart';

final _day = DateTime(2026, 4, 27);

CalorieEntry _plan(double kcal) => CalorieEntry.create(
  id: 'plan-$kcal',
  userId: 'user-1',
  name: 'Plan',
  mealType: MealType.lunch,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: kcal,
  per100Protein: 10,
  per100Carbs: 20,
  per100Fat: 5,
  loggedAt: _day.add(const Duration(hours: 12)),
  createdAt: _day,
  updatedAt: _day,
);

DiaryDayPlans _plans({
  required DiaryDayStatus status,
  List<CalorieEntry>? plans,
  bool offerable = true,
  bool userCounts = true,
}) => DiaryDayPlans.of(
  diaryDashboardLoadedStateForTest(
    selectedDay: _day,
    plannedEntries: plans ?? [_plan(300), _plan(200)],
    status: status,
  ).data!,
  offerable: offerable,
  userCounts: userCounts,
);

void main() {
  test('today sums its plans', () {
    final plans = _plans(status: DiaryDayStatus.today);

    expect(plans.kcal, 500);
    expect(plans.protein, 20);
    expect(plans.carbs, 40);
    expect(plans.fat, 10);
    expect(plans.isOffered, isTrue);
    expect(plans.counted, isTrue);
  });

  test('nothing to offer without plans, once overdue, or on a planned '
      'day', () {
    expect(
      _plans(status: DiaryDayStatus.today, plans: const []).isOffered,
      isFalse,
    );
    expect(_plans(status: DiaryDayStatus.past).isOffered, isFalse);
    expect(_plans(status: DiaryDayStatus.planned).isOffered, isFalse);
    expect(_plans(status: DiaryDayStatus.planned).counted, isFalse);
    expect(_plans(status: DiaryDayStatus.planned).kcal, 0);
  });

  test('reminders without kcal leave nothing to count', () {
    final reminder = _plan(0).copyWith(nutritionPending: true);

    expect(
      _plans(status: DiaryDayStatus.today, plans: [reminder]).isOffered,
      isFalse,
    );
    expect(
      _plans(status: DiaryDayStatus.today, plans: [reminder, _plan(300)]).kcal,
      300,
    );
  });

  test('a day after a closed one offers and counts its plans', () {
    final plans = _plans(status: DiaryDayStatus.afterClosedDay);

    expect(plans.isOffered, isTrue);
    expect(plans.counted, isTrue);
    expect(plans.kcal, 500);
  });

  test('plans are offered but not counted when the user does not count '
      'them', () {
    for (final status in [
      DiaryDayStatus.today,
      DiaryDayStatus.afterClosedDay,
    ]) {
      final plans = _plans(status: status, userCounts: false);

      expect(plans.isOffered, isTrue, reason: '$status');
      expect(plans.counted, isFalse, reason: '$status');
      expect(plans.kcal, 500, reason: '$status');
    }
  });

  test('a past or planned day neither offers nor counts, whatever the user '
      'chose', () {
    for (final status in [DiaryDayStatus.past, DiaryDayStatus.planned]) {
      for (final userCounts in [true, false]) {
        final plans = _plans(status: status, userCounts: userCounts);

        expect(plans.isOffered, isFalse, reason: '$status $userCounts');
        expect(plans.counted, isFalse, reason: '$status $userCounts');
        expect(plans.kcal, 0, reason: '$status $userCounts');
        expect(plans.protein, 0, reason: '$status $userCounts');
      }
    }
  });

  test('a day that is not offerable offers and counts nothing', () {
    for (final status in DiaryDayStatus.values) {
      final plans = _plans(status: status, offerable: false);

      expect(plans.isOffered, isFalse, reason: '$status');
      expect(plans.counted, isFalse, reason: '$status');
      expect(plans.kcal, 0, reason: '$status');
    }
  });

  test('reminders with open nutrition stay out of every sum', () {
    final reminder = _plan(900).copyWith(nutritionPending: true);

    final plans = _plans(
      status: DiaryDayStatus.today,
      plans: [reminder, _plan(300)],
    );

    expect(plans.kcal, 300);
    expect(plans.protein, 10);
    expect(plans.carbs, 20);
    expect(plans.fat, 5);
    expect(
      _plans(status: DiaryDayStatus.afterClosedDay, plans: [reminder]).counted,
      isFalse,
    );
  });

  group('startsMealPageWithPlans', () {
    test('follows "Nach Plan" where it is offered', () {
      expect(
        _plans(status: DiaryDayStatus.today).startsMealPageWithPlans,
        isTrue,
      );
      expect(
        _plans(
          status: DiaryDayStatus.today,
          userCounts: false,
        ).startsMealPageWithPlans,
        isFalse,
      );
    });

    test('is on where "Nach Plan" is not shown', () {
      expect(
        _plans(status: DiaryDayStatus.past).startsMealPageWithPlans,
        isTrue,
      );
      expect(
        _plans(status: DiaryDayStatus.planned).startsMealPageWithPlans,
        isTrue,
      );
      expect(
        _plans(
          status: DiaryDayStatus.today,
          plans: const [],
        ).startsMealPageWithPlans,
        isTrue,
      );
    });
  });

  group('startsMealPageWithPlansOf', () {
    const entry = DiaryMealEntry(
      id: 'e1',
      mealType: MealType.lunch,
      name: 'Nudeln',
      totalKcal: 300,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
    );
    DiaryMealSection section({
      List<DiaryMealEntry> entries = const [],
      List<DiaryMealEntry> planned = const [],
    }) => DiaryMealSection(
      mealType: MealType.lunch,
      totalKcal: 0,
      entries: entries,
      plannedEntries: planned,
      countsPlans: false,
    );

    test('never without plans in the meal time, loaded or not', () {
      final counted = _plans(status: DiaryDayStatus.today);
      final none = section(entries: [entry]);

      expect(counted.startsMealPageWithPlansOf(none), isFalse);
      expect(null.startsMealPageWithPlansOf(none), isFalse);
      expect(counted.startsMealPageWithPlansOf(section()), isFalse);
    });

    test('always with only plans, whatever the day says', () {
      final notCounted = _plans(
        status: DiaryDayStatus.today,
        userCounts: false,
      );
      final onlyPlans = section(planned: [entry]);

      expect(notCounted.counted, isFalse, reason: 'setup');
      expect(notCounted.startsMealPageWithPlansOf(onlyPlans), isTrue);
      expect(null.startsMealPageWithPlansOf(onlyPlans), isTrue);
    });

    test('with eaten and planned entries as the day says', () {
      final both = section(entries: [entry], planned: [entry]);

      expect(
        _plans(status: DiaryDayStatus.today).startsMealPageWithPlansOf(both),
        isTrue,
      );
      expect(
        _plans(
          status: DiaryDayStatus.today,
          userCounts: false,
        ).startsMealPageWithPlansOf(both),
        isFalse,
      );
      expect(
        _plans(status: DiaryDayStatus.past).startsMealPageWithPlansOf(both),
        isTrue,
        reason: 'plans are not offered on a past day, so they count',
      );
    });
  });
}
