import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';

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
  status: status,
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
}
