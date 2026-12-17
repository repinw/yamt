// The unified look (#1021, lib/core/theme/CRITERIA.md) in the diary: the calm
// placeholder, the calendar marker for today, the entry count as a badge on
// the image (#1015), and the macro line in the plan days sheet.
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_inventory_food_picker/diary_inventory_food_image.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meal_group/diary_meal_entry_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meal_group/diary_meal_thumb.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_days_sheet.dart';

import '../../../../core/theme/acceptance/acceptance_harness.dart';
import '../../../../helpers/look_text_checks.dart';

const _entry = DiaryMealEntry(
  id: 'food_1',
  mealType: MealType.breakfast,
  name: 'Haferflocken',
  totalKcal: 200,
  totalProtein: 10,
  totalCarbs: 30,
  totalFat: 5,
);

Material _cellMaterial(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(
        of: find.byType(DiaryCalendarDayCell),
        matching: find.byType(Material),
      )
      .first,
);

DiaryCalendarDayCell _cell({required bool isSelected, required bool isToday}) =>
    DiaryCalendarDayCell(
      day: DateTime(2026, 4, 27),
      isSelected: isSelected,
      isToday: isToday,
      plan: null,
      onTap: () {},
    );

void main() {
  group('calm placeholder as image fallback', () {
    testWidgets('MealThumb without an image shows AppImagePlaceholder', (
      tester,
    ) async {
      await pumpGerman(tester, ProviderScope(child: MealThumb(entry: _entry)));

      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      expect(find.text('H'), findsOneWidget);
    });

    testWidgets('MealThumb.food without an image shows AppImagePlaceholder', (
      tester,
    ) async {
      await pumpGerman(
        tester,
        ProviderScope(
          child: MealThumb.food(
            food: const CalorieEntryBundleComponent(
              name: 'Quark',
              amountLabel: '100 g',
              totalKcal: 10,
              totalProtein: 1,
              totalCarbs: 1,
              totalFat: 1,
            ),
          ),
        ),
      );

      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      expect(find.text('Q'), findsOneWidget);
    });

    testWidgets('DiaryInventoryFoodImage without an image shows the '
        'placeholder', (tester) async {
      await pumpGerman(tester, const DiaryInventoryFoodImage(name: 'Milch'));

      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
    });

    testWidgets('DiaryInventoryFoodImage with broken bytes falls back to the '
        'placeholder', (tester) async {
      await pumpGerman(
        tester,
        DiaryInventoryFoodImage(
          name: 'Milch',
          imageBytes: Uint8List.fromList([1, 2, 3]),
        ),
      );
      await tester.pump();

      expect(find.byType(AppImagePlaceholder), findsOneWidget);
    });
  });

  group('calendar marks today by tint', () {
    testWidgets('today is tinted with the today accent and not heavy', (
      tester,
    ) async {
      await pumpGerman(tester, _cell(isSelected: false, isToday: true));

      final accent = MetricAccentColors.of(
        tester.element(find.byType(DiaryCalendarDayCell)),
      ).today;
      expect(
        _cellMaterial(tester).color,
        accent.withValues(alpha: AppOpacities.strongTint),
      );
      final text = tester.widget<Text>(find.text('27'));
      expect(text.style?.fontWeight, isNot(FontWeight.w900));
    });

    testWidgets('a plain day has no fill', (tester) async {
      await pumpGerman(tester, _cell(isSelected: false, isToday: false));

      expect(_cellMaterial(tester).color, Colors.transparent);
    });

    testWidgets('the selected day keeps the solid accent and is not heavy', (
      tester,
    ) async {
      await pumpGerman(tester, _cell(isSelected: true, isToday: true));

      final accent = MetricAccentColors.of(
        tester.element(find.byType(DiaryCalendarDayCell)),
      ).today;
      expect(_cellMaterial(tester).color, accent);
      final text = tester.widget<Text>(find.text('27'));
      expect(text.style?.fontWeight, isNot(FontWeight.w900));
    });
  });

  group('entry count as a badge on the image', () {
    testWidgets('a merged row shows its count on the image, no count text', (
      tester,
    ) async {
      await pumpGerman(
        tester,
        DiaryMealEntryTile(entry: _entry, count: 3, onTap: () {}),
      );

      expect(find.text('3 Einträge'), findsNothing);
      final badge = find.descendant(
        of: find.byType(DiaryMealEntryTile),
        matching: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
      );
      expect(badge, findsOneWidget);
      expect(
        find.descendant(of: badge, matching: find.text('3')),
        findsOneWidget,
      );
      // The badge sits at the corner of the image.
      final image = tester.getRect(find.byType(MealThumb));
      final center = tester.getCenter(badge);
      expect(center.dx, greaterThan(image.center.dx));
      expect(center.dy, greaterThan(image.center.dy));
    });

    testWidgets('a single entry shows no count', (tester) async {
      await pumpGerman(tester, DiaryMealEntryTile(entry: _entry, onTap: () {}));

      expect(find.textContaining('Einträge'), findsNothing);
      expect(find.text('1 Eintrag'), findsNothing);
      expect(find.byKey(DiaryMealsSectionKeys.entryCountBadge), findsNothing);
    });

    testWidgets('the badge reads the words aloud, countLabel replaces them', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpGerman(
        tester,
        DiaryMealEntryTile(entry: _entry, count: 3, onTap: () {}),
      );
      expect(find.bySemanticsLabel(RegExp('3 Einträge')), findsOneWidget);

      await pumpGerman(
        tester,
        DiaryMealEntryTile(
          entry: _entry,
          count: 2,
          countLabel: 'zweimal',
          onTap: () {},
        ),
      );
      expect(find.bySemanticsLabel(RegExp('zweimal')), findsOneWidget);
      expect(find.text('zweimal'), findsNothing);
      semantics.dispose();
    });
  });

  testWidgets('the plan days sheet shows the plan as an AppMacroLine', (
    tester,
  ) async {
    final plan = buildQuickCalorieEntry(
      id: 'plan',
      userId: 'user-1',
      name: 'Pasta',
      mealType: MealType.dinner,
      loggedAt: DateTime(2026, 4, 28, 19),
      now: DateTime(2026, 4, 27),
      kcal: 700,
      protein: 30,
      carbs: 80,
      fat: 20,
    );
    await pumpGerman(
      tester,
      ProviderScope(
        child: SingleChildScrollView(
          child: DiaryPlanDaysSheet(plan: plan, today: DateTime(2026, 4, 27)),
        ),
      ),
    );

    expect(find.byType(AppMacroLine), findsOneWidget);
    final line = tester.widget<AppMacroLine>(find.byType(AppMacroLine));
    expect(
      (line.kcal, line.protein, line.carbs, line.fat),
      (700.0, 30.0, 80.0, 20.0),
    );
    expect(
      paragraphWhere(
        (words) => words.contains('700 kcal · E 30 · K 80 · F 20'),
      ),
      findsOneWidget,
    );
    expect(find.text('Auch planen für'), findsOneWidget);
    expect(find.text('AUCH PLANEN FÜR'), findsNothing);
  });
}
