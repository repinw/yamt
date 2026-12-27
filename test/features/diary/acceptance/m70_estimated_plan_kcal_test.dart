// M70 (look finding of the phone test 2026-12-27): the page opened from an
// estimated recipe plan shows its kcal with "≈", as the diary row does, in
// the strip on the picture and in the row "Brennwert" of the table.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../cookbook_new/acceptance/list_harness.dart' show listRecipe;
import '../../inventory/acceptance/eat_head_handles.dart';
import '../../inventory/acceptance/eat_head_pages.dart' show phone;
import 'am_harness.dart';

CalorieEntry _plan(
  PreparedMeal recipe, {
  required bool estimated,
  double kcal = 255,
}) => newRecipePlan(
  id: entryId,
  recipe: recipe,
  versionId: null,
  values: (
    facts: NutritionFacts(kcal: kcal, protein: 19, carbs: 16, fat: 21),
    estimated: estimated,
    atLeast: const {},
  ),
  mealType: MealType.lunch,
  loggedAt: DateTime(2026, 12, 13, 12),
  now: DateTime(2026, 12, 12),
).copyWith(userId: 'user-1');

Future<void> _openRecipePlan(
  WidgetTester tester, {
  required bool estimated,
  double kcal = 255,
}) async {
  phone(tester);
  final recipe = listRecipe('r1', 'Shakshuka', kcal: kcal);
  final plan = _plan(recipe, estimated: estimated, kcal: kcal);
  await openPlan(
    tester,
    plan,
    more: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FakePreparedMealTemplateRepository(templates: [recipe]),
      ),
      iconServerOverride(FakeItemIconServer()),
    ],
  );
}

/// The texts on screen that name kcal, spaces normalised.
List<String> _kcalTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    if (text.data case final data? when data.contains('kcal')) norm(data),
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('M70: an estimated plan shows "≈ 255 kcal" in the strip and in '
      'the table, its kJ and macros as before', (tester) async {
    await _openRecipePlan(tester, estimated: true);

    expect(stripText(tester, eatHeadStrip), '≈ 255 kcal');
    expect(_kcalTexts(tester), contains('1.067 kJ ≈ 255 kcal'));
    final macros = tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(eatHeadMacrosKey),
        matching: find.byType(Text),
      ),
    );
    expect(macros.where((text) => text.data!.contains('≈')), isEmpty);
  });

  testWidgets('M70: a four digit estimate stays on one line of the strip', (
    tester,
  ) async {
    await _openRecipePlan(tester, estimated: true, kcal: 1189);

    expect(stripText(tester, eatHeadStrip), '≈ 1.189 kcal');
    expect(stripLines(tester, eatHeadStrip), (lines: 1, overflows: false));
  });

  testWidgets('M70: the page of an eaten entry with estimated values shows '
      '"≈" too', (tester) async {
    phone(tester);
    final recipe = listRecipe('r1', 'Shakshuka', kcal: 255);
    await openEntry(
      tester,
      _plan(
        recipe,
        estimated: true,
      ).copyWith(loggedAt: DateTime(2026, 12, 12, 8)),
      more: [iconServerOverride(FakeItemIconServer())],
    );

    expect(stripText(tester, eatHeadStrip), '≈ 255 kcal');
  });

  testWidgets('M70: a plan with real values shows no "≈"', (tester) async {
    await _openRecipePlan(tester, estimated: false);

    expect(stripText(tester, eatHeadStrip), '255 kcal');
    expect(_kcalTexts(tester), contains('1.067 kJ 255 kcal'));
  });
}
