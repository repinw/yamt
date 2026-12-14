import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';

import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K29 and K30 in lib/features/inventory/CRITERIA.md (#942). Today is
// Saturday 2026-12-12; the grid runs from today to 2026-12-25 (14 days).
void main() {
  Future<void> openSheet(
    WidgetTester tester, {
    List<(int, int, int)> planned = const [],
  }) async {
    final item = haferflocken();
    await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday12,
      existingPlans: [
        for (final (index, (year, month, day)) in planned.indexed)
          buildQuickCalorieEntry(
            id: 'seed-$index',
            userId: 'user-1',
            name: 'Seed',
            mealType: MealType.dinner,
            loggedAt: DateTime(year, month, day, 19),
            now: planToday12,
            kcal: 100,
          ),
      ],
    );
    await openEatPage(tester, grams: 60);
    await openDaysSheet(tester);
  }

  /// The visible circle of a day cell.
  Material circle(WidgetTester tester, int month, int day) => tester.widget(
    find
        .descendant(
          of: dayCell(2026, month, day),
          matching: find.byType(Material),
        )
        .first,
  );

  bool isFilled(WidgetTester tester, int month, int day) {
    final color = circle(tester, month, day).color;
    return color != null && color.a > 0;
  }

  /// Days of the grid that show a filled circle.
  Set<int> filledDays(WidgetTester tester) => {
    for (var day = 12; day <= 31; day++)
      if (dayCell(2026, 12, day).evaluate().isNotEmpty &&
          isFilled(tester, 12, day))
        day,
  };

  final anyDot = find.byWidgetPredicate(
    (widget) =>
        widget.key is ValueKey<String> &&
        (widget.key! as ValueKey<String>).value.startsWith(
          'diary-calendar-dot-',
        ),
    description: 'a dot under a day',
  );

  testWidgets('K29: the header reads "Nächste 14 Tage"', (tester) async {
    await openSheet(tester);

    expect(find.text('Nächste 14 Tage'), findsOneWidget);
    expect(find.textContaining('Dezember'), findsNothing);
    expect(find.textContaining('2 Wochen'), findsNothing);
  });

  testWidgets('K29: the grid shows exactly the 14 days the header names', (
    tester,
  ) async {
    await openSheet(tester);

    for (var day = 12; day <= 25; day++) {
      expect(dayCell(2026, 12, day), findsOneWidget, reason: 'day $day');
    }
    expect(dayCell(2026, 12, 11), findsNothing);
    expect(dayCell(2026, 12, 26), findsNothing);
    // Two full rows of 7 that start with today (a Saturday).
    final tops = {
      for (var day = 12; day <= 25; day++)
        tester.getCenter(dayCell(2026, 12, day)).dy.round(),
    };
    expect(tops, hasLength(2));
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: find.text('Sa')),
      findsWidgets,
    );
    expect(
      tester.getCenter(dayCell(2026, 12, 12)).dx,
      lessThan(tester.getCenter(dayCell(2026, 12, 13)).dx),
    );
  });

  testWidgets('K30: nothing picked: no day shows a filled circle', (
    tester,
  ) async {
    await openSheet(tester);

    expect(
      filledDays(tester),
      isEmpty,
      reason: 'today is marked, but not with a filled circle',
    );
  });

  testWidgets('K30: today is marked in some way, unlike tomorrow', (
    tester,
  ) async {
    await openSheet(tester);

    String look(int day) {
      final cell = dayCell(2026, 12, day);
      final text = tester.widget<Text>(
        find.descendant(of: cell, matching: find.text('$day')),
      );
      final material = circle(tester, 12, day);
      final boxes = find
          .descendant(of: cell, matching: find.byType(DecoratedBox))
          .evaluate()
          .length;
      return '${material.color}|${material.shape}|${text.style?.fontWeight}|'
          '${text.style?.color}|$boxes';
    }

    expect(look(12), isNot(look(13)), reason: 'today is marked as today');
  });

  testWidgets('K30: picking today and 2026-12-14 fills exactly those two', (
    tester,
  ) async {
    await openSheet(tester);

    await pickDays(tester, [(2026, 12, 12), (2026, 12, 14)]);

    expect(filledDays(tester), {12, 14});
  });

  testWidgets('K30: no dot and no legend, also on days that hold plans', (
    tester,
  ) async {
    await openSheet(tester, planned: [(2026, 12, 14), (2026, 12, 18)]);

    expect(anyDot, findsNothing);
    expect(find.textContaining('schon geplant'), findsNothing);
  });
}
