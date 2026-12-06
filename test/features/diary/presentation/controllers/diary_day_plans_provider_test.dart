import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';

import '../../support/diary_day_plans_provider_support.dart';

void main() {
  test('does not count the plans once the user turns them off', () {
    final container = dayPlansContainer();
    container.read(diaryAfterPlanControllerProvider.notifier).toggle();

    final plans = container.read(diaryDayPlansProvider(dayPlansDay))!;

    expect(plans.isOffered, isTrue);
    expect(plans.counted, isFalse);
  });

  test('offers nothing on a practice day', () {
    final container = dayPlansContainer(
      card: DiaryBalanceCardData.practiceDay(practiceDay: dayPlansNotCounting),
    );

    expect(
      container.read(diaryDayPlansProvider(dayPlansDay))!.isOffered,
      isFalse,
    );
  });

  test('offers nothing on a day before a scheduled restart', () {
    final container = dayPlansContainer(
      card: DiaryBalanceCardData.scheduledRestart(
        scheduledRestart: dayPlansNotCounting,
      ),
    );

    expect(
      container.read(diaryDayPlansProvider(dayPlansDay))!.isOffered,
      isFalse,
    );
  });
}
