// D4, D5, D13 of lib/features/diary/CRITERIA.md (#1061): a long press on any
// tile starts edit mode and selects it; outside edit mode no tap opens a
// settings sheet; in edit mode a tap inside a tile only selects it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

const _stepsMenu = ValueKey<String>('diary-steps-menu');

void _expectNoSettingsSheet() {
  expect(find.byKey(DiaryBudgetCardKeys.menu), findsNothing);
  expect(find.byKey(WeekCardKeys.menu), findsNothing);
  expect(find.byKey(_stepsMenu), findsNothing);
  expect(find.byType(BottomSheet), findsNothing);
}

void main() {
  group('D4', () {
    const rows = [
      DiaryTileIds.budget,
      DiaryTileIds.week,
      DiaryTileIds.steps,
      DiaryTileIds.entries,
      DiaryTileIds.weight,
    ];
    for (final id in rows) {
      testWidgets('D4: holding ${tileNames[id]} starts edit mode and selects '
          'it with its menu open', (tester) async {
        final harness = dashboardDay();
        await saveLayout(
          harness,
          tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
          hidden: const [DiaryTileIds.meals],
        );
        await harness.pumpDiary(tester);
        expect(inEditMode(), isFalse);

        await holdTile(tester, id);

        expect(inEditMode(), isTrue);
        expect(menuOpen(tester), isTrue);
        expect(menuTitled(tester, tileNames[id]!), isTrue);
        _expectNoSettingsSheet();
      });
    }

    testWidgets('D4: holding a stack with "Schritte" in front starts edit '
        'mode and selects the stack with the menu of "Schritte"', (
      tester,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
          place(DiaryTileIds.entries),
        ],
      );
      await harness.pumpDiary(tester);
      expect(dotCount(tester, DiaryTileIds.steps), 2);

      await holdTile(tester, DiaryTileIds.steps);

      expect(inEditMode(), isTrue);
      expect(menuTitled(tester, 'Schritte'), isTrue);
      expect(find.byKey(TileEditKeys.frame), findsOneWidget);
      _expectNoSettingsSheet();
    });
  });

  group('D5', () {
    testWidgets('D5: outside edit mode "Details" opens the budget card', (
      tester,
    ) async {
      await dashboardDay().pumpDiary(tester);

      await toggleDetails(tester);

      expect(inEditMode(), isFalse);
      expect(
        arrowTurn(tester, find.byKey(BudgetCardKeys.detailsArrow)),
        closeTo(1, 0.02),
        reason: 'the details are open',
      );
    });

    testWidgets('D5: outside edit mode "Training" changes the day type', (
      tester,
    ) async {
      await dashboardDay(eatenToday: 0).pumpDiary(tester);
      expect(budgetKcalText(tester), '2.200');

      await tester.tap(
        find.byKey(DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.training)),
      );
      await settle(tester);

      expect(inEditMode(), isFalse);
      expect(budgetKcalText(tester), '2.450');
    });

    testWidgets('D5: outside edit mode a tap on the steps card opens '
        'nothing', (tester) async {
      await dashboardDay().pumpDiary(tester);

      await tester.tap(tileSlot(DiaryTileIds.steps));
      await settle(tester);

      expect(inEditMode(), isFalse);
      _expectNoSettingsSheet();
    });

    testWidgets('D5: outside edit mode a tap on the week strip opens the day', (
      tester,
    ) async {
      await dashboardDay().pumpDiary(tester);

      // The card around the field takes the tap.
      await tester.tap(find.byKey(WeekCardKeys.day(1)), warnIfMissed: false);
      await settle(tester);

      expect(inEditMode(), isFalse);
      _expectNoSettingsSheet();
      expect(dayLabelLines(tester).last, 'Di, 17. Nov.');
    });
  });

  group('D13', () {
    testWidgets('D13: in edit mode a tap on a day of the week strip opens no '
        'day', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);

      await tester.tap(find.byKey(WeekCardKeys.day(1)), warnIfMissed: false);
      await settle(tester);

      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
    });

    testWidgets('D13: in edit mode a tap on "Details" selects the budget '
        'card and does not open it', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);

      await tester.tap(find.byKey(DiaryBudgetCardKeys.detailsChip));
      await settle(tester);

      expect(menuTitled(tester, 'Tagesbudget'), isTrue);
      expect(
        arrowTurn(tester, find.byKey(BudgetCardKeys.detailsArrow)),
        closeTo(0, 0.02),
        reason: 'the card stays closed',
      );
    });

    testWidgets('D13: in edit mode a tap on "Training" selects the budget '
        'card and does not change the day type', (tester) async {
      await dashboardDay(eatenToday: 0).pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);

      await tester.tap(
        find.byKey(DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.training)),
      );
      await settle(tester);

      expect(menuTitled(tester, 'Tagesbudget'), isTrue);
      expect(budgetKcalText(tester), '2.200');
    });
  });
}
