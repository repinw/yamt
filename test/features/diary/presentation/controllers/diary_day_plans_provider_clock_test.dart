import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';

import '../../support/diary_day_plans_provider_support.dart';

void main() {
  test('offers and counts the plans of the day the dashboard still shows as '
      'today, although the clock already says the next day', () {
    final container = dayPlansContainer(now: DateTime(2026, 4, 28, 0, 5));

    final plans = container.read(diaryDayPlansProvider(dayPlansDay))!;

    expect(plans.isOffered, isTrue);
    expect(plans.counted, isTrue);
    expect(plans.kcal, 500);
  });

  test('follows the status of the dashboard, not the clock', () {
    final container = dayPlansContainer(status: DiaryDayStatus.past);

    expect(
      container.read(diaryDayPlansProvider(dayPlansDay))!.isOffered,
      isFalse,
    );
  });
}
