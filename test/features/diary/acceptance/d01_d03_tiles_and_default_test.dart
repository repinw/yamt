// D1, D2, D3 of lib/features/diary/CRITERIA.md (#1061): week, steps and the
// food list are tiles; the default layout; the date header above the tiles.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

const List<String> _extras = [
  DiaryTileIds.kcal,
  DiaryTileIds.macros,
  DiaryTileIds.weight,
  DiaryTileIds.tdee,
  DiaryTileIds.dayType,
  DiaryTileIds.meals,
  DiaryTileIds.overdue,
];

void main() {
  group('D1', () {
    testWidgets('D1: week card, steps card and food list are tiles of the '
        'dashboard like the budget card', (tester) async {
      await dashboardDay().pumpDiary(tester);

      expect(tileSlot(DiaryTileIds.budget), findsOneWidget);
      expect(tileSlot(DiaryTileIds.week), findsOneWidget);
      expect(tileSlot(DiaryTileIds.steps), findsOneWidget);
      expect(tileSlot(DiaryTileIds.entries), findsOneWidget);
      expect(
        find.descendant(
          of: tileSlot(DiaryTileIds.week),
          matching: find.byKey(WeekCardKeys.card),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tileSlot(DiaryTileIds.steps),
          matching: find.textContaining('Schritte'),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: tileSlot(DiaryTileIds.entries),
          matching: find.text('Mittagessen'),
        ),
        findsWidgets,
        reason: 'the food list holds the meal times with their entries',
      );
    });
  });

  group('D2', () {
    testWidgets('D2: a layout never changed shows Tagesbudget, '
        'Wochenzielbalance, Schritte, Essensliste in this order and hides '
        'the rest', (tester) async {
      await dashboardDay().pumpDiary(tester);

      expect(shownSlotIds(tester), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.entries,
      ]);
      for (final id in _extras) {
        expect(tileSlot(id), findsNothing, reason: '${tileNames[id]} hidden');
      }
    });

    testWidgets('D2: a layout saved before with Tagesbudget, Gewicht, '
        'Mahlzeiten gets week and steps after the budget card and the food '
        'list last', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.weight),
          place(DiaryTileIds.meals),
        ],
        hidden: const [
          DiaryTileIds.kcal,
          DiaryTileIds.macros,
          DiaryTileIds.tdee,
          DiaryTileIds.dayType,
          DiaryTileIds.overdue,
        ],
      );
      await harness.pumpDiary(tester);

      expect(shownSlotIds(tester), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.weight,
        DiaryTileIds.meals,
        DiaryTileIds.entries,
      ]);
      for (final id in const [
        DiaryTileIds.kcal,
        DiaryTileIds.macros,
        DiaryTileIds.tdee,
        DiaryTileIds.dayType,
        DiaryTileIds.overdue,
      ]) {
        expect(tileSlot(id), findsNothing, reason: '${tileNames[id]} stays');
      }
    });

    testWidgets('D2: a layout saved before with only Tagesbudget and '
        'Gewicht hidden shows budget, week, steps, food list', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.budget)],
        hidden: const [DiaryTileIds.weight, DiaryTileIds.meals],
      );
      await harness.pumpDiary(tester);

      expect(shownSlotIds(tester), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.entries,
      ]);
      expect(tileSlot(DiaryTileIds.weight), findsNothing);
      expect(tileSlot(DiaryTileIds.meals), findsNothing);
    });

    testWidgets('D2: with the week mode "Aus" outside edit mode the steps '
        'tile follows the budget card directly', (tester) async {
      final harness = dashboardDay();
      await harness.pumpDiary(tester);
      await chooseModeInDiary(tester, WeekBalanceMode.off);

      expect(find.byKey(WeekCardKeys.card), findsNothing);
      final week = tileSlot(DiaryTileIds.week);
      final weekHeight = week.evaluate().isEmpty
          ? 0.0
          : tester.getSize(week.first).height;
      expect(weekHeight, 0, reason: 'the week tile takes no room');
      final budget = slotRect(tester, DiaryTileIds.budget);
      final steps = slotRect(tester, DiaryTileIds.steps);
      expect(steps.top - budget.bottom, lessThan(24));
    });
  });

  group('D3', () {
    testWidgets('D3: the page header stands above the first tile and no '
        'tile stands above it', (tester) async {
      await dashboardDay().pumpDiary(tester);

      final header = tester.getRect(find.byKey(DiaryDayNavigatorKeys.label));
      for (final id in shownSlotIds(tester)) {
        expect(
          slotRect(tester, id).top,
          greaterThanOrEqualTo(header.bottom - 1),
          reason: '${tileNames[id]} stands below the header',
        );
      }
    });
  });
}
