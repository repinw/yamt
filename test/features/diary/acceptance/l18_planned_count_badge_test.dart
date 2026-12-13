// L18 (#1015): a planned several-food entry shows its count on the image
// badge, as the eaten several-food entry does (L10), and no count text.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'entry_macro_line_harness.dart';

const _threeFoods = [
  CalorieEntryBundleComponentLike(
    'Basmatireis',
    protein: 10.5,
    carbs: 20.4,
    fat: 3.5,
  ),
  CalorieEntryBundleComponentLike(
    'Hähnchenbrust',
    protein: 2.2,
    carbs: 7.7,
    fat: 0.4,
  ),
  CalorieEntryBundleComponentLike(
    'Brokkoli',
    protein: 1.3,
    carbs: 1.9,
    fat: 0.1,
  ),
];

DiaryMealEntry _bowl(String id) => eaten(
  id,
  'Reisbowl',
  meal: MealType.dinner,
  protein: 14,
  carbs: 30,
  fat: 4,
  kcal: 320,
  foods: _threeFoods,
);

String _badgeText(WidgetTester tester, Finder row) {
  final badge = find.descendant(
    of: row,
    matching: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
  );
  expect(badge, findsOneWidget, reason: 'a count badge in the row');
  final texts = find.descendant(of: badge, matching: find.byType(Text));
  return tester.widget<Text>(texts.first).data ?? '';
}

void main() {
  for (final (locale, count) in [
    (const Locale('de'), '3 Lebensmittel'),
    (const Locale('en'), '3 foods'),
  ]) {
    testWidgets('L18: a planned three-food entry shows the badge with the '
        'same number as the eaten one, no count text '
        '(${locale.languageCode})', (tester) async {
      await pumpMeals(
        tester,
        [
          meal(
            MealType.dinner,
            entries: [_bowl('e')],
            planned: [_bowl('pl')],
          ),
        ],
        locale: locale,
        withAcceptButton: true,
        planPortionTexts: const {'pl': '300 g'},
      );
      final planned = plannedRow('pl');
      final eatenBadge = _badgeText(tester, entryRow('e'));
      expect(eatenBadge, '3');
      expect(_badgeText(tester, planned), eatenBadge);
      expect(find.text(count), findsNothing, reason: count);
      expect(
        textsIn(tester, planned).where(
          (t) =>
              t.$1.contains('Lebensmittel') ||
              RegExp(r'\bfoods?\b').hasMatch(t.$1),
        ),
        isEmpty,
      );
    });
  }
}
