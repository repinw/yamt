import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_layout.dart';

DiaryMealBarLayout _layout({
  required int eaten,
  required int? target,
  double width = 300,
  int planned = 0,
  double numberWidth = 60,
  double labelWidth = 30,
  double gap = 0,
  double minEatenWidth = 0,
}) => DiaryMealBarLayout.of(
  width: width,
  eaten: eaten,
  planned: planned,
  target: target,
  numberWidth: numberWidth,
  plannedLabelWidth: labelWidth,
  gap: gap,
  minEatenWidth: minEatenWidth,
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

    test('a small eaten part is at least the minimum wide', () {
      final layout = _layout(eaten: 5, target: 800, minEatenWidth: 10);

      expect(layout.eatenWidth, 10);
      expect(_sum(layout), closeTo(300, 1e-9));
    });

    test('no eaten kcal draw no eaten part, whatever the minimum', () {
      final layout = _layout(eaten: 0, target: 800, minEatenWidth: 10);

      expect(layout.eatenWidth, 0);
    });

    test('the minimum never makes the part wider than the bar', () {
      final layout = _layout(eaten: 5, target: 800, minEatenWidth: 500);

      expect(layout.eatenWidth, 300);
    });

    test('a bar that is only eaten has no gap', () {
      final layout = _layout(eaten: 300, target: 800, gap: 4);

      expect(layout.segmented, isFalse);
      expect(layout.eatenWidth, 112.5);
      expect(layout.tailStart, 112.5);
      expect(layout.tailWidth, 187.5);
    });

    test('a planned part stands apart by the gap, taken from that part', () {
      final layout = _layout(eaten: 300, planned: 200, target: 800, gap: 4);

      expect(layout.segmented, isTrue);
      expect(layout.eatenWidth, 112.5);
      expect(layout.plannedStart, 116.5);
      expect(layout.plannedWidth, 71);
      expect(layout.plannedStart + layout.plannedWidth, closeTo(187.5, 1e-9));
    });

    test('a part above the target stands apart by the gap', () {
      final layout = _layout(eaten: 1000, target: 800, gap: 4);

      expect(layout.eatenWidth, 240);
      expect(layout.overStart, 244);
      expect(layout.overWidth, 56);
      expect(layout.overStart + layout.overWidth, closeTo(300, 1e-9));
    });

    test('the number never stands over a gap: it keeps to one part', () {
      final layout = _layout(
        eaten: 300,
        planned: 200,
        target: 800,
        gap: 4,
        numberWidth: 60,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.tail);
      expect(layout.numberLeft, greaterThanOrEqualTo(layout.tailStart));
      expect(
        layout.numberLeft + 60,
        lessThanOrEqualTo(layout.tailStart + layout.tailWidth + 1e-9),
      );
    });

    test(
      'a minimum width that stays narrow leaves the number to the empty rest',
      () {
        final layout = _layout(
          eaten: 5,
          target: 800,
          numberWidth: 40,
          minEatenWidth: 50,
        );

        expect(layout.numberSlot, DiaryMealBarSlot.tail);
      },
    );

    // M50: the minimum width of a tiny eaten part does not push the parts
    // that follow; they still end where their kcal end.
    test('the minimum width of 5 eaten does not push the planned part: 600 '
        'planned end where 605 kcal end', () {
      final layout = _layout(
        width: 330,
        eaten: 5,
        planned: 600,
        target: 730,
        minEatenWidth: 12,
        gap: 1.25,
      );

      expect(
        layout.plannedStart + layout.plannedWidth,
        closeTo(330 * 605 / 730, 0.5),
      );
    });

    test('725 planned after 5 eaten end at the end of the bar, nothing past '
        'it', () {
      final layout = _layout(
        width: 330,
        eaten: 5,
        planned: 725,
        target: 730,
        minEatenWidth: 12,
        gap: 1.25,
      );

      expect(layout.plannedStart + layout.plannedWidth, closeTo(330, 0.5));
      expect(
        layout.plannedStart + layout.plannedWidth,
        lessThanOrEqualTo(330 + 1e-9),
      );
    });

    test('a tiny eaten part over the target does not push the "drüber" part '
        'past its end', () {
      final layout = _layout(
        width: 330,
        eaten: 740,
        target: 730,
        minEatenWidth: 12,
        gap: 1.25,
      );

      expect(layout.overStart + layout.overWidth, closeTo(330, 0.5));
      expect(
        layout.overStart + layout.overWidth,
        lessThanOrEqualTo(330 + 1e-9),
      );
    });

    test('no part runs past the end of the bar whatever the minimum width', () {
      for (final (eaten, planned, target) in [
        (5, 725, 730),
        (5, 600, 730),
        (740, 0, 730),
        (730, 40, 730),
        (1, 1000, 730),
      ]) {
        final layout = _layout(
          width: 330,
          eaten: eaten,
          planned: planned,
          target: target,
          minEatenWidth: 12,
          gap: 1.25,
        );

        final end = [
          layout.eatenWidth,
          layout.overStart + layout.overWidth,
          layout.plannedStart + layout.plannedWidth,
          layout.tailStart + layout.tailWidth,
        ].reduce((a, b) => a > b ? a : b);
        expect(end, lessThanOrEqualTo(330 + 1e-9), reason: '$eaten/$planned');
      }
    });
  });
}
