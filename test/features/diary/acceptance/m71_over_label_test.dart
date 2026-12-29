// M71 of lib/features/diary/CRITERIA.md (#1061): the part of a meal's bar
// above the target says by how much, and with the weight goal "Zunehmen" it is
// not orange.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/diary/presentation/diary_meal_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar_keys.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

const _lunch = 'lunch';
final Finder _over = find.byKey(MealBarKeys.barOver(_lunch));
final Finder _label = find.byKey(MealBarKeys.barOverLabel(_lunch));
final Finder _planLabel = find.byKey(MealBarKeys.barPlannedLabel(_lunch));
final Finder _number = find.byKey(MealBarKeys.barNumber(_lunch));

Future<void> _pumpBar(
  WidgetTester tester, {
  required int target,
  required int eaten,
  required int planned,
  double textScale = 1,
  bool overIsMiss = true,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: appLocalizationsDelegates,
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: Center(
        child: SizedBox(
          width: 330,
          child: DiaryMealKcalBar(
            keys: DiaryMealKcalBarKeys.ofMeal(MealType.lunch),
            eaten: eaten,
            planned: planned,
            target: target,
            format: de,
            overIsMiss: overIsMiss,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadAppFonts);

  for (final (target, eaten, planned, over, plan) in [
    (663, 995, 0, '+332', null),
    (780, 400, 700, '+320', '+700'),
    (730, 900, 200, '+370', null),
    (730, 740, 0, null, null),
    (730, 730, 0, null, null),
  ]) {
    testWidgets('M71: $eaten eaten and $planned planned of $target: '
        '${over ?? 'no label'}', (tester) async {
      await _pumpBar(tester, target: target, eaten: eaten, planned: planned);

      expect(_label, over == null ? findsNothing : findsOneWidget);
      if (over != null) expect(textUnder(tester, _label), over);
      expect(_planLabel, plan == null ? findsNothing : findsOneWidget);
      if (plan != null) expect(textUnder(tester, _planLabel), plan);
      expect(_over, eaten == target ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('M71: at every text size the label stands wholly in the orange '
      'part and beside the number, or is left out', (tester) async {
    var shown = 0;
    var leftOut = 0;
    for (final scale in [1.0, 1.3, 1.6, 2.0, 3.0]) {
      for (final (eaten, target) in [(995, 663), (1400, 300), (5000, 40)]) {
        await _pumpBar(
          tester,
          target: target,
          eaten: eaten,
          planned: 0,
          textScale: scale,
        );
        if (_label.evaluate().isEmpty) {
          leftOut += 1;
          continue;
        }
        shown += 1;
        final label = globalRect(tester, _label);
        final part = globalRect(tester, _over);
        expect(label.left, greaterThanOrEqualTo(part.left));
        expect(label.right, closeTo(part.right - AppMealView.barTextPad, 0.5));
        expect(label.overlaps(globalRect(tester, _number)), isFalse);
        expect(tester.takeException(), isNull);
      }
    }
    expect(shown, greaterThan(0));
    expect(leftOut, greaterThan(0));
  });

  testWidgets('M71: the diary shows "+365" for 1.095 of 730 kcal in orange', (
    tester,
  ) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Essen', MealType.lunch, kcal: 1095)],
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);

    expect(textUnder(tester, _label), '+365');
    expect(isOrange(fillColorOf(tester, _over)), isTrue);
  });

  testWidgets('M71: with "Zunehmen" the part is in the text colour and the '
      'plus stays', (tester) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Essen', MealType.lunch, kcal: 1095)],
      view: FoodListView.bars,
      goalMode: CalorieGoalMode.gain,
    );
    await harness.pumpDiary(tester);

    expect(textUnder(tester, _label), '+365');
    expect(
      fillColorOf(tester, _over),
      FoodLabelColors.of(tester.element(_over)).ink,
    );
  });

  testWidgets('M71: with "Zunehmen" "1.095" on the meal page is not orange', (
    tester,
  ) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Essen', MealType.lunch, kcal: 1095)],
      goalMode: CalorieGoalMode.gain,
    );
    await harness.pumpApp(tester, const DiaryMealPage(meal: MealType.lunch));

    expect(
      find.descendant(
        of: find.byKey(MealPageKeys.kcalBar),
        matching: find.byType(Text),
      ),
      findsNothing,
      reason: 'the thin bar has no text',
    );
    final number = find.byKey(MealPageKeys.kcalNumber);
    expect(textUnder(tester, number), '1.095');
    expect(isOrange(textColorOf(tester, number)), isFalse);
  });

  testWidgets('M71: with "Zunehmen" "1.095" is not orange in the view '
      '"Liste"', (tester) async {
    for (final (goal, orange) in [
      (CalorieGoalMode.gain, false),
      (CalorieGoalMode.lose, true),
    ]) {
      final harness = await mealDay(
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: 1095)],
        view: FoodListView.list,
        goalMode: goal,
      );
      await harness.pumpDiary(tester);
      final colors = <Color?>[];
      for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
        rich.text.visitChildren((span) {
          if (span is TextSpan && span.text == '1.095') {
            colors.add(span.style?.color);
          }
          return true;
        });
      }
      expect(colors.any(isOrange), orange, reason: goal.name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
