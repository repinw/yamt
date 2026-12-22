import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_layout.dart';

DiaryMealBarLayout _layout({
  required int eaten,
  required int? target,
  double width = 300,
  int planned = 0,
  double numberWidth = 60,
  double? numberWidth100,
  double labelWidth = 30,
  double gap = 0,
  double minEatenWidth = 0,
}) => DiaryMealBarLayout.of(
  width: width,
  eaten: eaten,
  planned: planned,
  target: target,
  numberWidth: numberWidth,
  numberWidth100: numberWidth100,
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
      final layout = _layout(eaten: 100, planned: 500, target: 800);

      expect(layout.plannedWidth, 187.5);
      expect(layout.showsPlannedLabel, isTrue);
    });

    test('a thin planned part carries no "+N"', () {
      final layout = _layout(eaten: 100, planned: 40, target: 800);

      expect(layout.plannedWidth, 15);
      expect(layout.showsPlannedLabel, isFalse);
    });

    test('eaten plus planned above the target stretch the bar: the plan '
        'part ends at the target, the rest is orange (M10)', () {
      final layout = _layout(eaten: 400, planned: 600, target: 800);

      expect(layout.eatenWidth, 120);
      expect(layout.plannedWidth, 120);
      expect(layout.overWidth, 60);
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

    test('a number that fits no part at full size stands in the widest part, '
        'shrunk until it fits with its side padding, and hides a "+N" it '
        'would cover (M11 d)', () {
      final layout = _layout(
        width: 100,
        eaten: 400,
        planned: 500,
        target: 1000,
        numberWidth: 80,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.planned, reason: 'widest');
      expect(layout.numberScale, closeTo((50 - 20) / 80, 1e-9));
      expect(layout.numberLeft, layout.plannedStart + 10);
      expect(
        layout.numberLeft + 80 * layout.numberScale,
        lessThanOrEqualTo(layout.plannedStart + layout.plannedWidth - 10),
        reason: 'the shrunk number keeps its side padding',
      );
      expect(layout.showsPlannedLabel, isFalse);
    });

    test('M11 a: a number that fits the eaten part stands there at its full '
        'size', () {
      final layout = _layout(eaten: 400, target: 800);

      expect(layout.numberSlot, DiaryMealBarSlot.eaten);
      expect(layout.numberScale, 1);
    });

    test('M11 b: a number that fits the eaten part only shrunk stands there, '
        'not below its width at 100 %, and "+N" keeps its room', () {
      final layout = _layout(
        eaten: 300,
        planned: 400,
        target: 800,
        numberWidth: 120,
        numberWidth100: 60,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.eaten);
      expect(layout.numberScale, lessThan(1));
      expect(layout.numberScale * 120, greaterThanOrEqualTo(60));
      expect(layout.numberScale * 120, closeTo(layout.eatenWidth - 20, 1e-9));
      expect(layout.showsPlannedLabel, isTrue, reason: 'the room is there');
    });

    test('M11 c: a number that does not fit the eaten part even at its width '
        'at 100 % stands at full size in the next part with room', () {
      final layout = _layout(
        eaten: 100,
        planned: 600,
        target: 800,
        numberWidth: 60,
        numberWidth100: 60,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.planned);
      expect(layout.numberScale, 1);
      expect(layout.numberLeft, layout.plannedStart + 10);
    });

    test('M11 c: where two later parts have room at full size, the leftmost '
        'one wins', () {
      final layout = _layout(
        eaten: 100,
        planned: 300,
        target: 800,
        numberWidth: 60,
        numberWidth100: 60,
      );

      expect(layout.plannedWidth, greaterThanOrEqualTo(80), reason: 'setup');
      expect(layout.tailWidth, greaterThanOrEqualTo(80), reason: 'setup');
      expect(layout.numberSlot, DiaryMealBarSlot.planned);
      expect(layout.numberScale, 1);
    });

    test('M11: the empty bar without a target shows the number at full '
        'size', () {
      final layout = _layout(eaten: 0, target: null);

      expect(layout.numberSlot, DiaryMealBarSlot.tail);
      expect(layout.numberScale, 1);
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

    test('the number stands in the eaten part when it fits there (M11)', () {
      final layout = _layout(
        eaten: 300,
        planned: 200,
        target: 800,
        gap: 4,
        numberWidth: 60,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.eaten);
      expect(layout.numberLeft, greaterThanOrEqualTo(0));
      expect(
        layout.numberLeft + 60,
        lessThanOrEqualTo(layout.eatenWidth + 1e-9),
      );
    });

    test('the number never stands over a gap: when the eaten part is too '
        'narrow it keeps wholly to the planned part (M11)', () {
      final layout = _layout(
        eaten: 20,
        planned: 300,
        target: 800,
        gap: 4,
        numberWidth: 60,
      );

      expect(layout.numberSlot, DiaryMealBarSlot.planned);
      expect(layout.numberLeft, greaterThanOrEqualTo(layout.plannedStart));
      expect(
        layout.numberLeft + 60,
        lessThanOrEqualTo(layout.plannedStart + layout.plannedWidth + 1e-9),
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

    test('"+N" and the number in the same part keep the side padding (10 dp) '
        'between them, else "+N" is left out (M10)', () {
      var shown = 0;
      var sameWidth = 0;
      for (var width = 100; width <= 500; width += 1) {
        final layout = _layout(
          width: width.toDouble(),
          eaten: 15,
          planned: 300,
          target: 730,
          numberWidth: 60,
          labelWidth: 30,
        );
        if (layout.numberSlot != DiaryMealBarSlot.planned) continue;
        sameWidth += 1;
        if (!layout.showsPlannedLabel) continue;
        shown += 1;
        final labelLeft = layout.plannedStart + layout.plannedWidth - 10 - 30;
        expect(
          labelLeft - (layout.numberLeft + 60),
          greaterThanOrEqualTo(10 - 1e-9),
          reason: 'at width $width the "+N" is too close to the number',
        );
      }
      expect(
        sameWidth,
        greaterThan(0),
        reason: 'setup: the number in the plan part',
      );
      expect(shown, greaterThan(0), reason: 'setup: "+N" shows at wide bars');
    });
  });
}
