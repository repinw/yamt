import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_plan_days.dart';

void main() {
  group('planDaysFrom', () {
    final today = DateTime(2026, 12, 9, 15, 30);

    test('keeps later days and their order', () {
      expect(
        planDaysFrom([DateTime(2026, 12, 14), DateTime(2026, 12, 10)], today),
        [DateTime(2026, 12, 14), DateTime(2026, 12, 10)],
      );
    });

    test('a day before today becomes today', () {
      expect(planDaysFrom([DateTime(2026, 12, 3, 8)], today), [
        DateTime(2026, 12, 9),
      ]);
    });

    test('each day shows once, at the place of its first mention', () {
      expect(
        planDaysFrom([
          DateTime(2026, 12, 11),
          DateTime(2026, 12),
          DateTime(2026, 12, 11, 18),
          DateTime(2026, 12, 9, 7),
          DateTime(2026, 12, 2),
        ], today),
        [DateTime(2026, 12, 11), DateTime(2026, 12, 9)],
      );
    });

    test('drops the time of day', () {
      expect(planDaysFrom([DateTime(2026, 12, 10, 23, 59)], today), [
        DateTime(2026, 12, 10),
      ]);
    });

    test('no days give no days', () {
      expect(planDaysFrom(const [], today), isEmpty);
    });
  });
}
