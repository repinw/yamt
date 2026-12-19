import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_layout.dart';

DiaryMealBarLayout _layout({
  required int eaten,
  required int? target,
  double width = 300,
  int planned = 0,
  double numberWidth = 60,
  double labelWidth = 30,
}) => DiaryMealBarLayout.of(
  width: width,
  eaten: eaten,
  planned: planned,
  target: target,
  numberWidth: numberWidth,
  plannedLabelWidth: labelWidth,
);

double _sum(DiaryMealBarLayout l) =>
    l.eatenWidth + l.overWidth + l.plannedWidth + l.tailWidth;

void main() {
  group('DiaryMealBarLayout', () {
    test('without a target the bar draws no part', () {
      final layout = _layout(eaten: 500, planned: 100, target: null);

      expect(layout.eatenWidth, 0);
      expect(layout.overWidth, 0);
      expect(layout.plannedWidth, 0);
      expect(layout.tailWidth, 300);
      expect(layout.numberSlot, DiaryMealBarSlot.tail);
      expect(layout.numberLeft, 230);
      expect(layout.showsPlannedLabel, isFalse);
    });

    test('a wide eaten part holds the number inside it', () {
      final layout = _layout(eaten: 400, target: 800);

      expect(layout.eatenWidth, 150);
      expect(layout.tailWidth, 150);
      expect(layout.numberSlot, DiaryMealBarSlot.eaten);
      expect(layout.numberLeft, 10);
    });

    test('a narrow eaten part leaves the number to the empty rest', () {
      final layout = _layout(eaten: 100, target: 800);

      expect(layout.eatenWidth, 37.5);
      expect(layout.numberSlot, DiaryMealBarSlot.tail);
      expect(layout.numberLeft, 230);
    });

    test('over the target the number stays where the eating is', () {
      final layout = _layout(eaten: 1000, target: 800);

      expect(layout.eatenWidth, 240);
      expect(layout.overWidth, 60);
      expect(layout.tailWidth, 0);
      expect(layout.numberSlot, DiaryMealBarSlot.eaten);
    });

    test('a planned part wide enough carries its "+N"', () {
      final layout = _layout(eaten: 100, planned: 300, target: 800);

      expect(layout.plannedWidth, 112.5);
      expect(layout.showsPlannedLabel, isTrue);
    });

    test('a thin planned part carries no "+N"', () {
      final layout = _layout(eaten: 100, planned: 40, target: 800);

      expect(layout.plannedWidth, 15);
      expect(layout.showsPlannedLabel, isFalse);
    });

    test('eaten plus planned above the target stretch the bar', () {
      final layout = _layout(eaten: 400, planned: 600, target: 800);

      expect(layout.eatenWidth, 120);
      expect(layout.plannedWidth, 180);
      expect(layout.tailWidth, 0);
    });

    test('the parts abut and fill the bar whatever the numbers', () {
      for (final (eaten, planned, target) in [
        (0, 0, 800),
        (100, 300, 800),
        (1000, 0, 800),
        (1000, 500, 800),
        (50, 50, 1000),
      ]) {
        final layout = _layout(eaten: eaten, planned: planned, target: target);

        expect(_sum(layout), closeTo(300, 1e-9), reason: '$eaten/$planned');
      }
    });

    test('a number that fits no part is right-aligned and hides a "+N" it '
        'would cover', () {
      final layout = _layout(
        width: 100,
        eaten: 450,
        planned: 450,
        target: 1000,
        numberWidth: 80,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.end);
      expect(layout.numberLeft, 10);
      expect(layout.showsPlannedLabel, isFalse);
    });
  });
}
