// M10 and M11 of lib/features/diary/CRITERIA.md (#1015 step 2): what the bar
// of a meal block shows (eaten, planned, "drüber", the number "eaten /
// target", the label "+N") and where its number stands.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

const _lunch = 'lunch';

/// The rectangle of a part of the bar, or null when it is absent or has no
/// width.
Rect? _part(WidgetTester tester, Key key) {
  final rect = rectOf(tester, key);
  return rect == null || rect.width < 0.5 ? null : rect;
}

Rect _need(WidgetTester tester, Key key) {
  final rect = _part(tester, key);
  expect(rect, isNotNull, reason: 'the part $key is drawn');
  return rect!;
}

Rect _bar(WidgetTester tester, String meal) =>
    tester.getRect(find.byKey(MealBarKeys.bar(meal)));

Rect _number(WidgetTester tester, String meal) {
  expect(find.byKey(MealBarKeys.barNumber(meal)), findsOneWidget);
  return tester.getRect(find.byKey(MealBarKeys.barNumber(meal)));
}

String _numberText(WidgetTester tester, String meal) {
  expect(find.byKey(MealBarKeys.barNumber(meal)), findsOneWidget);
  return tester
      .widget<Text>(find.byKey(MealBarKeys.barNumber(meal)))
      .data!
      .replaceAll(' kcal', '');
}

bool _isOrange(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl.hue >= 15 && hsl.hue <= 45 && hsl.saturation >= 0.6;
}

Future<void> _pump(
  WidgetTester tester, {
  required double eaten,
  double planned = 0,
  bool afterPlanOn = true,
  MealType meal = MealType.lunch,
}) async {
  final harness = await mealDay(
    eaten: [if (eaten > 0) food('e1', 'Essen', meal, kcal: eaten)],
    planned: [if (planned > 0) food('p1', 'Geplant', meal, kcal: planned)],
    view: FoodListView.bars,
  );
  await harness.pumpDiary(tester);
  if (!afterPlanOn) {
    await turnAfterPlanOff(tester);
  }
}

/// Whether [number] lies wholly inside [part] (with a hair of slack).
bool _inside(Rect number, Rect part) =>
    number.left >= part.left - 0.5 && number.right <= part.right + 0.5;

/// M11: the number stands wholly inside one part or wholly outside all
/// parts; no border between two colours runs through it.
void _expectNoBorderThrough(WidgetTester tester, String meal) {
  final number = _number(tester, meal);
  final parts = {
    'eaten': _part(tester, MealBarKeys.barEaten(meal)),
    'planned': _part(tester, MealBarKeys.barPlanned(meal)),
    'over': _part(tester, MealBarKeys.barOver(meal)),
  };
  final bar = _bar(tester, meal);
  expect(
    number.left >= bar.left - 0.5 && number.right <= bar.right + 0.5,
    isTrue,
    reason: 'the number $number stands in the bar $bar',
  );
  for (final MapEntry(key: name, value: part) in parts.entries) {
    if (part == null) continue;
    final overlaps =
        number.right > part.left + 0.5 && number.left < part.right - 0.5;
    expect(
      !overlaps || _inside(number, part),
      isTrue,
      reason: 'the number $number runs over the border of the $name part $part',
    );
  }
  final label = rectOf(tester, MealBarKeys.barPlannedLabel(meal));
  if (label != null) {
    expect(
      number.overlaps(label),
      isFalse,
      reason: '"+N" is left out when the number needs its room',
    );
  }
}

/// The text "+N" of the planned label of [meal], or null when it is left out.
Rect? _label(WidgetTester tester, String meal) =>
    rectOf(tester, MealBarKeys.barPlannedLabel(meal));

/// M10: "+N" stands wholly in the plan-colour part up to the target, or it is
/// left out; it never stands in the orange part or over a border.
void _expectLabelOnlyInPlanPart(WidgetTester tester, String meal) {
  final label = _label(tester, meal);
  if (label == null) return;
  final plan = _part(tester, MealBarKeys.barPlanned(meal));
  expect(plan, isNotNull, reason: '"+N" needs the plan-colour part');
  expect(
    _inside(label, plan!),
    isTrue,
    reason: '"+N" $label stands wholly in the plan-colour part $plan',
  );
}

void main() {
  group('M10', () {
    testWidgets('M10: 730 / 300 eaten / 200 planned, "Nach Plan" on: eaten '
        'part, then planned part with "+200", number "300 / 730"', (
      tester,
    ) async {
      await _pump(tester, eaten: 300, planned: 200);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final planned = _need(tester, MealBarKeys.barPlanned(_lunch));
      expect(_numberText(tester, _lunch), '300 / 730');
      expect(eaten.width / bar.width, closeTo(300 / 730, 0.02));
      expect(planned.width / bar.width, closeTo(200 / 730, 0.02));
      expect(planned.left, closeTo(eaten.right, 1.5), reason: 'then planned');
      expect(
        find.descendant(
          of: find.byKey(MealBarKeys.barPlanned(_lunch)),
          matching: find.text('+200'),
        ),
        findsOneWidget,
      );
      expect(_part(tester, MealBarKeys.barOver(_lunch)), isNull);
    });

    testWidgets('M10: the same day with "Nach Plan" off: only the eaten '
        'part, no planned part, number "300 / 730"', (tester) async {
      await _pump(tester, eaten: 300, planned: 200, afterPlanOn: false);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      expect(_numberText(tester, _lunch), '300 / 730');
      expect(eaten.width / bar.width, closeTo(300 / 730, 0.02));
      expect(_part(tester, MealBarKeys.barPlanned(_lunch)), isNull);
      expect(find.text('+200'), findsNothing);
    });

    testWidgets('M10: 600 eaten and 400 planned: the full bar stands for '
        '1.000, green to 600, plan colour to the target 730, orange above, '
        'number "600 / 730"', (tester) async {
      await _pump(tester, eaten: 600, planned: 400);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final planned = _need(tester, MealBarKeys.barPlanned(_lunch));
      final over = _need(tester, MealBarKeys.barOver(_lunch));
      expect(_numberText(tester, _lunch), '600 / 730');
      expect(eaten.width / bar.width, closeTo(600 / 1000, 0.02));
      expect(planned.width / bar.width, closeTo(130 / 1000, 0.02));
      expect(over.width / bar.width, closeTo(270 / 1000, 0.02));
      expect(
        _isOrange(
          fillColorOf(tester, find.byKey(MealBarKeys.barOver(_lunch)))!,
        ),
        isTrue,
        reason: 'the planned kcal above the target are orange',
      );
      expect(
        _isOrange(
          fillColorOf(tester, find.byKey(MealBarKeys.barPlanned(_lunch)))!,
        ),
        isFalse,
        reason: 'the plan-colour part is not orange',
      );
      _expectLabelOnlyInPlanPart(tester, _lunch);
    });

    testWidgets('M10: 400 eaten and 700 planned (target 730): green to 400, '
        'plan colour to the target, orange above, "+700" only in the plan '
        'part', (tester) async {
      await _pump(tester, eaten: 400, planned: 700);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final planned = _need(tester, MealBarKeys.barPlanned(_lunch));
      final over = _need(tester, MealBarKeys.barOver(_lunch));
      expect(eaten.width / bar.width, closeTo(400 / 1100, 0.02));
      expect(planned.width / bar.width, closeTo(330 / 1100, 0.02));
      expect(over.width / bar.width, closeTo(370 / 1100, 0.02));
      expect(over.left, greaterThan(planned.right - 0.5));
      expect(
        _isOrange(
          fillColorOf(tester, find.byKey(MealBarKeys.barOver(_lunch)))!,
        ),
        isTrue,
        reason: 'everything above the target is orange, also when planned',
      );
      _expectLabelOnlyInPlanPart(tester, _lunch);
    });

    testWidgets('M10: 900 eaten and 200 planned (target 730): green to 730, '
        'no plan-colour part, one orange part to 1.100, no "+200"', (
      tester,
    ) async {
      await _pump(tester, eaten: 900, planned: 200);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final over = _need(tester, MealBarKeys.barOver(_lunch));
      expect(eaten.width / bar.width, closeTo(730 / 1100, 0.02));
      expect(over.width / bar.width, closeTo(370 / 1100, 0.02));
      expect(_part(tester, MealBarKeys.barPlanned(_lunch)), isNull);
      expect(_label(tester, _lunch), isNull);
      expect(find.text('+200'), findsNothing);
      expect(
        _isOrange(
          fillColorOf(tester, find.byKey(MealBarKeys.barOver(_lunch)))!,
        ),
        isTrue,
      );
    });

    testWidgets('M10: 500 eaten and 230 planned: exactly at the target, no '
        'orange part, "+230" only in the plan part', (tester) async {
      await _pump(tester, eaten: 500, planned: 230);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final planned = _need(tester, MealBarKeys.barPlanned(_lunch));
      expect(eaten.width / bar.width, closeTo(500 / 730, 0.02));
      expect(planned.width / bar.width, closeTo(230 / 730, 0.02));
      expect(_part(tester, MealBarKeys.barOver(_lunch)), isNull);
      _expectLabelOnlyInPlanPart(tester, _lunch);
    });

    testWidgets('M10: "Nach Plan" off, 300 eaten and 700 planned: only the '
        'eaten part, nothing orange, no "+700"', (tester) async {
      await _pump(tester, eaten: 300, planned: 700, afterPlanOn: false);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      expect(eaten.width / bar.width, closeTo(300 / 730, 0.02));
      expect(_part(tester, MealBarKeys.barPlanned(_lunch)), isNull);
      expect(_part(tester, MealBarKeys.barOver(_lunch)), isNull);
      expect(find.text('+700'), findsNothing);
    });

    testWidgets('M10: "Nach Plan" off, 900 eaten and 200 planned: green to '
        '730, orange to 900, the plans not counted', (tester) async {
      await _pump(tester, eaten: 900, planned: 200, afterPlanOn: false);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final over = _need(tester, MealBarKeys.barOver(_lunch));
      expect(eaten.width / bar.width, closeTo(730 / 900, 0.02));
      expect(over.width / bar.width, closeTo(170 / 900, 0.02));
      expect(_part(tester, MealBarKeys.barPlanned(_lunch)), isNull);
      expect(find.text('+200'), findsNothing);
    });

    testWidgets('M10: a planned part of 10 kcal is too narrow for "+10"', (
      tester,
    ) async {
      await _pump(tester, eaten: 300, planned: 10);

      expect(_part(tester, MealBarKeys.barPlanned(_lunch)), isNotNull);
      expect(find.text('+10'), findsNothing);
      expect(_numberText(tester, _lunch), '300 / 730');
    });

    testWidgets('M10: 900 eaten against 730: the part above the target is '
        'its own part, orange, number "900 / 730"', (tester) async {
      await _pump(tester, eaten: 900);

      final bar = _bar(tester, _lunch);
      final eaten = _need(tester, MealBarKeys.barEaten(_lunch));
      final over = _need(tester, MealBarKeys.barOver(_lunch));
      expect(_numberText(tester, _lunch), '900 / 730');
      expect(eaten.width / bar.width, closeTo(730 / 900, 0.02));
      expect(over.width / bar.width, closeTo(170 / 900, 0.02));
      expect(over.left, closeTo(eaten.right, 1.5), reason: 'set apart');
      expect(
        _isOrange(
          fillColorOf(tester, find.byKey(MealBarKeys.barOver(_lunch)))!,
        ),
        isTrue,
        reason: 'the "drüber" part is orange',
      );
    });

    testWidgets('M10: the number reads eaten / target also with the plans '
        'on, never the plans added', (tester) async {
      await _pump(tester, eaten: 300, planned: 200);

      expect(_numberText(tester, _lunch), isNot('500 / 730'));
    });

    testWidgets('M10: on a coming planned day the plans count as with '
        '"Nach Plan" on: "0 / 730", planned part with "+500"', (tester) async {
      final harness = await mealDay(view: FoodListView.bars);
      harness.plans.plans.add(
        food('p1', 'Geplant', MealType.lunch, kcal: 500, dayOffset: 4),
      );
      await harness.pumpDiary(tester);
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.next));
      await settle(tester);

      final bar = _bar(tester, _lunch);
      final planned = _need(tester, MealBarKeys.barPlanned(_lunch));
      expect(_numberText(tester, _lunch), '0 / 730');
      expect(planned.width / bar.width, closeTo(500 / 730, 0.02));
      expect(find.text('+500'), findsOneWidget);
    });
  });

  group('M11', () {
    for (final (eaten, rule) in [
      (365.0, 'inside the filled part'),
      (730.0, 'inside the filled part'),
    ]) {
      testWidgets('M11: target 730, $eaten eaten (filled 45 % or more): the '
          'number stands $rule', (tester) async {
        await _pump(tester, eaten: eaten);

        final eatenPart = _need(tester, MealBarKeys.barEaten(_lunch));
        expect(_inside(_number(tester, _lunch), eatenPart), isTrue);
        _expectNoBorderThrough(tester, _lunch);
      });
    }

    testWidgets('M11: target 730, 292 eaten (40 %): the number fits in the '
        'eaten part, so it stands wholly in it (no 45 % rule)', (tester) async {
      await _pump(tester, eaten: 292);

      final eatenPart = _need(tester, MealBarKeys.barEaten(_lunch));
      expect(_inside(_number(tester, _lunch), eatenPart), isTrue);
      _expectNoBorderThrough(tester, _lunch);
    });

    testWidgets('M11: target 730, 15 eaten: the eaten part is too narrow, so '
        'the number stands right of it on the empty part', (tester) async {
      await _pump(tester, eaten: 15);

      final eatenPart = _need(tester, MealBarKeys.barEaten(_lunch));
      expect(_numberText(tester, _lunch), '15 / 730');
      expect(
        _number(tester, _lunch).left,
        greaterThanOrEqualTo(eatenPart.right - 0.5),
      );
      _expectNoBorderThrough(tester, _lunch);
    });

    testWidgets('M11: 15 eaten and 300 planned, "Nach Plan" on: the number '
        'does not fit in the eaten part and stands wholly in the plan-colour '
        'part', (tester) async {
      await _pump(tester, eaten: 15, planned: 300);

      final planned = _need(tester, MealBarKeys.barPlanned(_lunch));
      expect(_numberText(tester, _lunch), '15 / 730');
      expect(_inside(_number(tester, _lunch), planned), isTrue);
      _expectNoBorderThrough(tester, _lunch);
    });

    testWidgets('M11: 400 eaten and 700 planned: the number stands in the '
        'green part', (tester) async {
      await _pump(tester, eaten: 400, planned: 700);

      final eatenPart = _need(tester, MealBarKeys.barEaten(_lunch));
      expect(_inside(_number(tester, _lunch), eatenPart), isTrue);
      _expectNoBorderThrough(tester, _lunch);
    });

    testWidgets('M11: one entry of 0 kcal (not an empty meal time, M54): the '
        'number stands on the empty bar', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Wasser', MealType.lunch, kcal: 0)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      expect(_part(tester, MealBarKeys.barEaten(_lunch)), isNull);
      expect(_numberText(tester, _lunch), '0 / 730');
      _expectNoBorderThrough(tester, _lunch);
    });

    testWidgets('M11: over, the number fits in the eaten part: it stands '
        'wholly in it', (tester) async {
      await _pump(tester, eaten: 900);

      expect(
        _inside(
          _number(tester, _lunch),
          _need(tester, MealBarKeys.barEaten(_lunch)),
        ),
        isTrue,
      );
      _expectNoBorderThrough(tester, _lunch);
    });

    testWidgets('M11: over by far (1.000 kcal at a snack of 146): the '
        'number stands wholly in one part or right-aligned', (tester) async {
      await _pump(tester, eaten: 1000, meal: MealType.snack);

      final number = _number(tester, 'snack');
      final eatenPart = _need(tester, MealBarKeys.barEaten('snack'));
      final over = _need(tester, MealBarKeys.barOver('snack'));
      final bar = _bar(tester, 'snack');
      if (number.width <= eatenPart.width) {
        expect(_inside(number, eatenPart), isTrue);
      } else if (number.width <= over.width) {
        expect(_inside(number, over), isTrue, reason: 'wholly in "drüber"');
      } else {
        expect(number.right, closeTo(bar.right, 1.5), reason: 'right-aligned');
      }
    });

    testWidgets('M11: 292 eaten, 300 planned, "Nach Plan" on: the number '
        'stands in the eaten part, crosses no border, "+300" never covers '
        'it', (tester) async {
      await _pump(tester, eaten: 292, planned: 300);

      final eatenPart = _need(tester, MealBarKeys.barEaten(_lunch));
      expect(
        eatenPart.width / _bar(tester, _lunch).width,
        closeTo(292 / 730, 0.02),
      );
      expect(_numberText(tester, _lunch), '292 / 730');
      expect(_inside(_number(tester, _lunch), eatenPart), isTrue);
      _expectNoBorderThrough(tester, _lunch);
      _expectLabelOnlyInPlanPart(tester, _lunch);
    });
  });
}
