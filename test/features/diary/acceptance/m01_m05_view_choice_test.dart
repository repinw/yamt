// M1 to M5 of lib/features/diary/CRITERIA.md (#1015 step 2): the view choice
// of "Essensliste", the two views that can be picked, which view a user sees
// first, and the preview in the choice.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../../helpers/look_text_checks.dart' show paragraphOf;
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const _lunchRow = 'lunch-1';

final List<CalorieEntry> _eatenLunch = [
  food(_lunchRow, 'Nudeln', MealType.lunch, kcal: 300, protein: 10),
];

Finder get _listRow => find.byKey(DiaryMealsSectionKeys.entryTile(_lunchRow));

bool _barsShown() =>
    find.byKey(MealBarKeys.block(MealType.lunch.name)).evaluate().isNotEmpty;

void main() {
  group('setup', () {
    testWidgets('M0: the list view of the setup shows "300 / 730 kcal"', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        storedMode: FoodListView.list.id,
      );
      await harness.pumpDiary(tester);

      expect(_listRow, findsOneWidget);
      expect(
        paragraphOf('300 / 730 kcal'),
        findsOneWidget,
        reason: 'the harness gives lunch the target of the criteria',
      );
    });
  });

  group('M1', () {
    testWidgets('M1: Essensliste offers "Ansicht", "Ausblenden", in this '
        'order', (tester) async {
      final harness = await mealDay(eaten: _eatenLunch);
      await harness.pumpDiary(tester);

      await holdTile(tester, DiaryTileIds.entries);

      expect(menuActions(tester), [TileMenuAction.view, TileMenuAction.hide]);
    });

    testWidgets('M1: "Ansicht" shows the four views with a preview and '
        'name each, "Fertig", and no sizes', (tester) async {
      final harness = await mealDay(eaten: _eatenLunch);
      await harness.pumpDiary(tester);

      final sheet = await openViewChoice(tester);

      expect(
        find.descendant(of: sheet, matching: find.text('Fertig')),
        findsOneWidget,
      );
      for (final view in FoodListView.values) {
        final choice = find.descendant(
          of: sheet,
          matching: find.byKey(DiaryDashboardKeys.mode(view.id)),
        );
        expect(choice, findsOneWidget, reason: 'the choice "${view.label}"');
        expect(
          find.descendant(of: choice, matching: find.text(view.label)),
          findsOneWidget,
          reason: 'its name',
        );
        expect(
          find.descendant(
            of: choice,
            matching: find.byKey(FoodListViewKeys.preview(view.id)),
          ),
          findsOneWidget,
          reason: 'a small preview of "${view.label}"',
        );
      }
      for (final size in DiaryTileSize.values) {
        expect(
          find.byKey(DiaryDashboardKeys.size(size.name)),
          findsNothing,
          reason: 'it has one size (D16), so no size choice',
        );
      }
    });
  });

  group('M2', () {
    Future<void> pumpHomeFor(
      WidgetTester tester,
      DiaryAcceptanceHarness harness,
    ) => harness.pumpDiary(tester);

    testWidgets('M2: "Mit Bildern" and "Tabelle" change nothing when '
        'tapped', (tester) async {
      final harness = await mealDay(eaten: _eatenLunch);
      await pumpHomeFor(tester, harness);
      final sheet = await openViewChoice(tester);

      for (final view in [FoodListView.pictures, FoodListView.table]) {
        await tapView(tester, sheet, view.label);

        expect(
          find.descendant(
            of: find.byKey(DiaryDashboardKeys.mode(FoodListView.bars.id)),
            matching: find.byKey(TileEditKeys.viewSelected),
          ),
          findsOneWidget,
          reason: 'still "Balken" after a tap on "${view.label}"',
        );
        expect(
          find.descendant(
            of: find.byKey(DiaryDashboardKeys.mode(view.id)),
            matching: find.byKey(TileEditKeys.viewSelected),
          ),
          findsNothing,
        );
      }
      await tapViewDone(tester, sheet);
      await tapDone(tester);
      expect(_barsShown(), isTrue);
    });

    testWidgets('M2: "Liste" can be picked, and stays after "Fertig" and '
        'after a restart', (tester) async {
      final harness = await mealDay(eaten: _eatenLunch);
      await pumpHomeFor(tester, harness);
      final sheet = await openViewChoice(tester);

      await tapView(tester, sheet, FoodListView.list.label);
      expect(
        find.descendant(
          of: find.byKey(DiaryDashboardKeys.mode(FoodListView.list.id)),
          matching: find.byKey(TileEditKeys.viewSelected),
        ),
        findsOneWidget,
      );
      await tapViewDone(tester, sheet);
      await tapDone(tester);

      expect(_listRow, findsOneWidget, reason: 'after "Fertig"');
      expect(_barsShown(), isFalse);

      await harness.restart(tester);

      expect(_listRow, findsOneWidget, reason: 'after a restart');
      expect(_barsShown(), isFalse);
    });

    testWidgets('M2: "Balken" can be picked again over "Liste"', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        view: FoodListView.list,
      );
      await harness.pumpDiary(tester);
      final sheet = await openViewChoice(tester);

      await tapView(tester, sheet, FoodListView.bars.label);
      await tapViewDone(tester, sheet);
      await tapDone(tester);

      expect(_barsShown(), isTrue);
    });
  });

  group('M3', () {
    testWidgets('M3: a new install shows "Balken"', (tester) async {
      final harness = await mealDay(eaten: _eatenLunch);
      await harness.pumpDiary(tester);

      expect(_barsShown(), isTrue);
      expect(_listRow, findsNothing, reason: 'not the list');
    });

    testWidgets('M3: a layout saved before this step, with the old single '
        'view of "Essensliste", shows "Balken"', (tester) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        storedMode: DiaryTileModes.card,
      );
      await harness.pumpDiary(tester);

      expect(_barsShown(), isTrue);
      expect(_listRow, findsNothing);
    });

    testWidgets('M3: a user who chose "Liste" sees "Liste"', (tester) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        view: FoodListView.list,
      );
      await harness.pumpDiary(tester);

      expect(_listRow, findsOneWidget);
      expect(_barsShown(), isFalse);
    });

    testWidgets('M3: a user who chose "Balken" sees "Balken"', (tester) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      expect(_barsShown(), isTrue);
    });

    testWidgets('M3: choosing a view changes no layout, no stack and no '
        'other tile', (tester) async {
      final harness = await mealDay(eaten: _eatenLunch);
      await harness.pumpDiary(tester);
      final slotsBefore = shownSlotIds(tester);
      final rectsBefore = [
        for (final id in slotsBefore)
          if (id != DiaryTileIds.entries) slotRect(tester, id),
      ];

      final sheet = await openViewChoice(tester);
      await tapView(tester, sheet, FoodListView.list.label);
      await tapViewDone(tester, sheet);
      await tapDone(tester);

      expect(shownSlotIds(tester), slotsBefore);
      expect(find.byKey(TileEditKeys.stackDots), findsNothing);
      expect(find.byKey(TileEditKeys.background), findsWidgets);
      expect(
        [
          for (final id in slotsBefore)
            if (id != DiaryTileIds.entries) slotRect(tester, id),
        ],
        rectsBefore,
        reason: 'the other tiles stay where they are',
      );
    });
  });

  group('M4', () {
    testWidgets('M4: the tile above the views (view "Liste", which has no '
        'card) stands on an opaque background that covers the whole tile', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        storedMode: FoodListView.list.id,
      );
      await harness.pumpDiary(tester);
      await openViewChoice(tester);

      final shown = find.byKey(FoodListViewKeys.shownTile);
      final background = find.byKey(FoodListViewKeys.shownBackground);
      expect(shown, findsOneWidget);
      expect(background, findsOneWidget);
      final color = fillColorOf(tester, background);
      expect(color, isNotNull, reason: 'the background has a fill colour');
      expect(color!.a, 1, reason: 'the fill is fully opaque');
      final tile = tester.getRect(shown);
      expect(
        tester.getRect(background).inflate(0.5).contains(tile.topLeft) &&
            tester.getRect(background).inflate(0.5).contains(tile.bottomRight),
        isTrue,
        reason: 'the background covers the whole tile',
      );
    });
  });

  group('M4 calm card', () {
    testWidgets('M4: with "Balken" chosen the large tile shows one card with '
        'equal room above and below it', (tester) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        storedMode: FoodListView.list.id,
      );
      await harness.pumpDiary(tester);
      final sheet = await openViewChoice(tester);
      await tapView(tester, sheet, FoodListView.bars.label);

      final shown = find.byKey(FoodListViewKeys.shownTile);
      final cards = find.descendant(
        of: shown,
        matching: find.byKey(MealBarKeys.card),
      );
      expect(cards, findsOneWidget, reason: 'one card, not a card in a card');
      final tile = tester.getRect(shown);
      final card = tester.getRect(cards);
      final above = card.top - tile.top;
      final below = tile.bottom - card.bottom;
      expect(
        above,
        closeTo(below, 2),
        reason: 'room above the card $above dp, below it $below dp',
      );
    });

    testWidgets('M4: in edit mode the selection frame of "Essensliste" in '
        '"Balken" follows the card, with the same air above and below', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: _eatenLunch,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.entries);

      final outline = tester.getRect(
        find
            .descendant(
              of: tileSlot(DiaryTileIds.entries),
              matching: find.byKey(TileEditKeys.outline),
            )
            .first,
      );
      final card = tester.getRect(find.byKey(MealBarKeys.card));
      final above = card.top - outline.top;
      final below = outline.bottom - card.bottom;
      expect(
        above,
        closeTo(below, 2),
        reason: 'air above the card $above dp, below it $below dp',
      );
      expect(
        above,
        lessThanOrEqualTo(16),
        reason: 'no extra air above the card inside the frame',
      );
      expect(
        below,
        lessThanOrEqualTo(16),
        reason: 'no extra air below the card inside the frame',
      );
    });
  });

  group('M5', () {
    testWidgets('M5: a long food list does not run over the views and '
        '"Fertig"', (tester) async {
      final entries = [
        for (final (m, meal) in MealType.sectionOrder.indexed)
          for (var i = 0; i < 5; i += 1)
            food('e$m$i', 'Essen $m $i', meal, kcal: 100, hour: 8 + m),
      ];
      final harness = await mealDay(eaten: entries);
      await harness.pumpDiary(tester);
      tester.view.physicalSize = const Size(1000, 1500);
      await settle(tester);

      final sheet = await openViewChoice(tester);

      final shown = tester.getRect(find.byKey(FoodListViewKeys.shownTile));
      final done = find.descendant(of: sheet, matching: find.text('Fertig'));
      expect(done.hitTestable(), findsOneWidget, reason: '"Fertig" taps');
      expect(shown.bottom, lessThanOrEqualTo(tester.getRect(done).top + 0.5));
      for (final view in FoodListView.values) {
        final choice = find.byKey(DiaryDashboardKeys.mode(view.id));
        expect(choice.hitTestable(), findsOneWidget, reason: view.label);
        expect(
          shown.bottom,
          lessThanOrEqualTo(tester.getRect(choice).top + 0.5),
          reason: 'the tile ends above "${view.label}"',
        );
      }
    });
  });
}
