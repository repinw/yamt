// K59 to K61 (look, user 2026-12-17, "A: ganz zeigen"): long names in the
// diary's entry rows, the "Aus Vorrat essen" tiles and the meal heading show
// in full, and the kcal and amounts stay whole.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_inventory_food_picker/diary_inventory_food_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../../helpers/look_text_checks.dart'
    show expectNotClipped, expectPartsOnOneLine;
import 'entry_macro_line_harness.dart';
import 'name_in_full_harness.dart';

const _longName =
    'Eiweißbrot – Proteinkorn mit Sonnenblumenkernen, Leinsamen und '
    'Kürbiskernen, ganzes Korn';

const _subtitle = 'Alnatura Bio Premium Hersteller GmbH & Co. KG Spezialität';

Widget _meals(List<DiaryMealSection> sections) {
  return Column(
    children: [
      for (final section in sections)
        DiaryMealGroup(
          section: section,
          targetKcal: 900,
          onTapEntry: (_) {},
          onTapPlan: (_) {},
        ),
    ],
  );
}

void main() {
  for (final scale in nameInFullScales) {
    testWidgets('K59: a long entry name shows in full, kcal whole '
        '(text size $scale)', (tester) async {
      await pumpPhone(
        tester,
        _meals([
          meal(
            MealType.breakfast,
            entries: [
              eaten(
                'e',
                _longName,
                protein: 20,
                carbs: 30,
                fat: 56,
                kcal: 1190,
              ),
            ],
          ),
        ]),
        scale: scale,
      );
      final row = entryRow('e');
      expectShownInFull(
        tester,
        find.descendant(of: row, matching: find.text(_longName)),
        'the entry name',
      );
      expectOneLine(
        tester,
        find.descendant(of: row, matching: find.textContaining('kcal')),
        'the kcal',
      );
    });

    testWidgets('K59: a long name of a several-food entry shows in full '
        '(text size $scale)', (tester) async {
      await pumpPhone(
        tester,
        _meals([
          meal(
            MealType.lunch,
            entries: [
              eaten(
                'm',
                _longName,
                protein: 14,
                carbs: 30,
                fat: 4,
                kcal: 320,
                foods: const [
                  CalorieEntryBundleComponentLike(
                    'Brot',
                    protein: 10,
                    carbs: 20,
                    fat: 3,
                  ),
                  CalorieEntryBundleComponentLike(
                    'Butter',
                    protein: 4,
                    carbs: 10,
                    fat: 1,
                  ),
                ],
              ),
            ],
          ),
        ]),
        scale: scale,
      );
      expectShownInFull(
        tester,
        find.descendant(of: entryRow('m'), matching: find.text(_longName)),
        'the name of the several-food entry',
      );
    });

    testWidgets('K60: a long title and subtitle show in full '
        '(text size $scale)', (tester) async {
      await pumpPhone(
        tester,
        DiaryInventoryFoodTile(
          title: _longName,
          subtitle: _subtitle,
          kcal: (kcal: '350 kcal', reference: 'je 100 g'),
          pictureWidth: 64,
          onTap: () {},
        ),
        scale: scale,
      );
      expectShownInFull(tester, find.text(_longName), 'the title');
      expectShownInFull(tester, find.text(_subtitle), 'the subtitle');
    });

    testWidgets('K61: the meal heading shows in full, its kcal whole '
        '(text size $scale)', (tester) async {
      await pumpPhone(
        tester,
        _meals([
          meal(
            MealType.breakfast,
            entries: [
              eaten('e', 'Brot', protein: 1, carbs: 2, fat: 3, kcal: 1190),
            ],
          ),
        ]),
        scale: scale,
      );
      final group = find.byKey(
        DiaryMealsSectionKeys.mealGroup(MealType.breakfast),
      );
      expectShownInFull(
        tester,
        find.descendant(of: group, matching: find.text('Frühstück')),
        'the meal heading',
      );
      final kcal = find.byKey(
        DiaryMealsSectionKeys.mealKcalOfTarget(MealType.breakfast),
      );
      final kcalParagraph = find
          .descendant(of: kcal, matching: find.byType(RichText))
          .first;
      if (scale < 2) {
        expectOneLine(tester, kcal, 'the kcal of the heading');
      } else {
        // At text size 2.0 "1.190 / 900 kcal" is wider than the line in
        // the test font, so it wraps between its groups; each group stays
        // whole ("A: ganz zeigen": numbers and units never split).
        final checked = expectPartsOnOneLine(tester, kcalParagraph, [
          '1.190',
          '900 kcal',
        ]);
        expect(checked, greaterThan(0), reason: 'the groups were checked');
        expect(
          tester.renderObject<RenderParagraph>(kcalParagraph).didExceedMaxLines,
          isFalse,
          reason: 'the kcal of the heading are cut',
        );
      }
      expectNotClipped(tester, kcalParagraph, 'the kcal of the heading');
      // On the right: the kcal end at the right end of the heading, also
      // when they moved under the name.
      final heading = tester.getRect(
        find.descendant(of: group, matching: find.text('Frühstück')),
      );
      final right = tester.getRect(kcal).right;
      final groupRight = tester.getRect(group).right;
      expect(
        groupRight - right,
        lessThan(heading.left - tester.getRect(group).left + 1),
        reason:
            'the kcal end where the heading ends on the right, '
            'as far in as the name starts on the left',
      );
    });
  }
}
