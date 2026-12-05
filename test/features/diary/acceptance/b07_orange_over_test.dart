// B7 of lib/features/diary/CRITERIA.md (#1006): orange is the warning
// colour for "drüber" on the budget card, in the big number and in the part
// of the bars over their target, in every design. The exact tone is "Phone
// only"; the tests check the hue. "Every design, Individuell included" is
// tested with a theme whose error colour is a pink: the orange does not
// follow the theme.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';

final DateTime _today = runDay(3);

DiaryAcceptanceHarness _account(
  CalorieGoalMode goal,
  double eaten, {
  Set<DateTime> pauseDays = const <DateTime>{},
}) => DiaryAcceptanceHarness(
  now: morningOf(_today),
  goalKcal: 2098,
  goalMode: goal,
  eaten: {_today: eaten},
  pauseDays: pauseDays,
);

/// The fill of the part [key] when it is there and has a width, else null.
Color? _overFill(WidgetTester tester, Key key) {
  final part = find.byKey(key);
  if (part.evaluate().isEmpty) return null;
  if (globalRect(tester, part).width < 0.5) return null;
  return fillColorOf(tester, part);
}

bool _hasOverPart(WidgetTester tester, Key key) =>
    find.byKey(key).evaluate().isNotEmpty &&
    globalRect(tester, find.byKey(key)).width >= 0.5;

Color? _number(WidgetTester tester) =>
    textColorOf(tester, find.byKey(DiaryBudgetCardKeys.kcalValue));

Future<void> _showEaten(WidgetTester tester) async {
  await tester.tap(find.byKey(DiaryBudgetCardKeys.viewSegment(eaten: true)));
  await settle(tester);
}

void main() {
  for (final (goal, name) in [
    (CalorieGoalMode.lose, 'Abnehmen'),
    (CalorieGoalMode.maintain, 'Halten'),
  ]) {
    group('B7 $name', () {
      testWidgets('B7: $name, drüber, Übrig: "+113" and the part of the '
          'kcal bar over the budget are orange, in any theme', (tester) async {
        await _account(goal, 2211).pumpDiary(tester, theme: pinkErrorTheme());

        expect(budgetKcalText(tester), '+113');
        expect(isOrange(_number(tester)), isTrue, reason: 'the number');
        expect(
          isOrange(_overFill(tester, BudgetCardKeys.kcalBarOver)),
          isTrue,
          reason: 'the part of the kcal bar over the budget',
        );
      });

      testWidgets('B7: $name: nothing on the card is pink', (tester) async {
        await _account(goal, 2211).pumpDiary(tester, theme: pinkErrorTheme());
        await toggleDetails(tester);

        final card = find.byKey(DiaryBudgetCardKeys.card);
        for (final fill in fillColorsUnder(tester, card)) {
          expect(fill, isNot(themePink));
          expect(isPink(fill), isFalse);
        }
        for (final element
            in find
                .descendant(of: card, matching: find.byType(Text))
                .evaluate()) {
          final color = textColorOf(tester, find.byWidget(element.widget));
          expect(color, isNot(themePink), reason: 'a text is pink');
          expect(isPink(color), isFalse);
        }
      });
    });
  }

  group('B7 other rows', () {
    testWidgets('B7: Zunehmen, drüber, Übrig: "+113" and the part over are '
        'not orange (and not red)', (tester) async {
      await _account(CalorieGoalMode.gain, 2211).pumpDiary(tester);
      final red = redOf(tester);

      expect(budgetKcalText(tester), '+113');
      expect(isOrange(_number(tester)), isFalse);
      expect(_number(tester), isNot(red));
      final over = _overFill(tester, BudgetCardKeys.kcalBarOver);
      expect(isOrange(over), isFalse);
      expect(over, isNot(red));
    });

    testWidgets('B7: Abnehmen, drüber, Gegessen: "2.211" is not orange, the '
        'part of the kcal bar over the budget is', (tester) async {
      await _account(
        CalorieGoalMode.lose,
        2211,
      ).pumpDiary(tester, theme: pinkErrorTheme());
      await _showEaten(tester);

      expect(budgetKcalText(tester), '2.211');
      expect(isOrange(_number(tester)), isFalse);
      expect(isOrange(_overFill(tester, BudgetCardKeys.kcalBarOver)), isTrue);
    });

    testWidgets('B7: Abnehmen, unter, Übrig: "900" is not orange and there '
        'is no part over the budget', (tester) async {
      await _account(
        CalorieGoalMode.lose,
        1198,
      ).pumpDiary(tester, theme: pinkErrorTheme());

      expect(budgetKcalText(tester), '900');
      expect(isOrange(_number(tester)), isFalse);
      expect(_hasOverPart(tester, BudgetCardKeys.kcalBarOver), isFalse);
    });

    testWidgets('B7: Abnehmen, exactly 2.098 eaten: "0" is not orange and '
        'there is no part over', (tester) async {
      await _account(
        CalorieGoalMode.lose,
        2098,
      ).pumpDiary(tester, theme: pinkErrorTheme());

      expect(budgetKcalText(tester), '0');
      expect(isOrange(_number(tester)), isFalse);
      expect(_hasOverPart(tester, BudgetCardKeys.kcalBarOver), isFalse);
    });

    testWidgets('B7: Abnehmen, pause day with 2.211 eaten: "Pausentag" is '
        'not orange and the card shows no orange', (tester) async {
      await _account(
        CalorieGoalMode.lose,
        2211,
        pauseDays: {_today},
      ).pumpDiary(tester, theme: pinkErrorTheme());

      expect(budgetKcalText(tester), 'Pausentag');
      expect(isOrange(_number(tester)), isFalse);
      expect(
        fillColorsUnder(
          tester,
          find.byKey(BudgetCardKeys.kcalBar),
        ).where(isOrange),
        isEmpty,
        reason: 'no orange in the bar of a pause day',
      );
    });

    testWidgets('B7: Abnehmen: a macro bar over its target has an orange '
        'part over it, one under its target has none', (tester) async {
      // 6.000 kcal eaten: far over every macro target.
      await _account(
        CalorieGoalMode.lose,
        6000,
      ).pumpDiary(tester, theme: pinkErrorTheme());
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(
          isOrange(_overFill(tester, BudgetCardKeys.macroBarOver(kind))),
          isTrue,
          reason: '$kind over its target',
        );
      }
    });

    testWidgets('B7: Abnehmen: macro bars under their target have no part '
        'over', (tester) async {
      await _account(
        CalorieGoalMode.lose,
        100,
      ).pumpDiary(tester, theme: pinkErrorTheme());
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(
          _hasOverPart(tester, BudgetCardKeys.macroBarOver(kind)),
          isFalse,
          reason: '$kind under its target',
        );
      }
    });
  });
}
