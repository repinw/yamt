import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_days_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

// Source: K19, "Not changed" in lib/features/inventory/CRITERIA.md (#942):
// the diary sheets that use the same day grid keep their start on Monday and
// the days they show today. Today is Saturday 2026-12-12.
void main() {
  testWidgets('K19: the diary plan sheet still starts on the Monday of this '
      'week, the weekday labels start with Mo', (tester) async {
    final today = DateTime(2026, 12, 12, 12);
    final plan = buildQuickCalorieEntry(
      id: 'plan',
      userId: 'user-1',
      name: 'Pasta',
      mealType: MealType.dinner,
      loggedAt: DateTime(2026, 12, 13, 19),
      now: today,
      kcal: 700,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DiaryPlanDaysSheet(plan: plan, today: today),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder cell(int day) =>
        find.byKey(DiaryPlanDaysGrid.dayKey(DateTime(2026, 12, day)));
    // Monday 2026-12-07 is the first cell, in the first column.
    expect(cell(7), findsOneWidget);
    expect(cell(12), findsOneWidget);
    final monday = tester.getCenter(cell(7));
    final saturday = tester.getCenter(cell(12));
    expect(saturday.dy, closeTo(monday.dy, 1), reason: 'same first row');
    expect(saturday.dx, greaterThan(monday.dx));
    final labelMo = find.text('Mo');
    final labelSa = find.text('Sa');
    expect(labelMo, findsWidgets);
    expect(
      tester.getCenter(labelMo.first).dx,
      lessThan(tester.getCenter(labelSa.first).dx),
      reason: 'Mo is the first weekday label',
    );
    expect(tester.getCenter(labelMo.first).dx, closeTo(monday.dx, 2));
  });
}
