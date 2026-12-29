// M17 to M19 of lib/features/diary/CRITERIA.md (#1015 step 2): opening a meal
// time scrolls it into view, one entry row of free room above the bottom bar,
// and more air above the food list.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_home_shell_top_chrome.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../home/acceptance/bar_geometry.dart' show barTop;
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

/// A small phone, 420 x 800 dp, so that the diary scrolls.
Future<void> _smallPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1050, 2000);
  await settle(tester);
}

ScrollPosition _page(WidgetTester tester) {
  ScrollPosition? longest;
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    final position = state.position;
    if (position.axis == Axis.vertical &&
        (longest == null ||
            position.maxScrollExtent > longest.maxScrollExtent)) {
      longest = position;
    }
  }
  return longest!;
}

Future<void> _jumpTo(WidgetTester tester, double pixels) async {
  final position = _page(tester);
  position.jumpTo(
    pixels.clamp(position.minScrollExtent, position.maxScrollExtent),
  );
  await settle(tester);
}

/// Scrolls so that the top of the block [meal] stands at [y] (as far as the
/// page can scroll).
Future<void> _placeBlockTop(WidgetTester tester, String meal, double y) async {
  final top = tester.getTopLeft(find.byKey(MealBarKeys.block(meal))).dy;
  await _jumpTo(tester, _page(tester).pixels + (top - y));
}

/// The part of the page between what stands fixed at the top and the bottom
/// bar.
({double top, double bottom}) _visible(WidgetTester tester) {
  final chrome = find.byType(DiaryHomeShellTopChrome);
  return (
    top: chrome.evaluate().isEmpty ? 0 : tester.getRect(chrome.first).bottom,
    bottom: barTop(tester),
  );
}

/// The block [meal] from its heading to its last line, while open: the lower
/// of its last entry row and "Mahlzeit kopieren" (M56, M17).
Rect _openBlock(WidgetTester tester, String meal, List<String> ids) {
  final heading = tester.getRect(find.byKey(MealBarKeys.heading(meal)));
  return Rect.fromLTRB(
    heading.left,
    heading.top,
    heading.right,
    openedBottom(tester, meal, ids),
  );
}

Future<DiaryAcceptanceHarness> _pump(
  WidgetTester tester, {
  int lunchEntries = 3,
  int snackEntries = 3,
  FoodListView view = FoodListView.bars,
}) async {
  final harness = await mealDay(
    eaten: [
      for (var i = 0; i < lunchEntries; i += 1)
        food('l$i', 'Mittag $i', MealType.lunch, kcal: 50),
      for (var i = 0; i < snackEntries; i += 1)
        food('s$i', 'Snack $i', MealType.snack, kcal: 20, hour: 22),
    ],
    view: view,
  );
  await harness.pumpHome(tester);
  await _smallPhone(tester);
  return harness;
}

List<String> _ids(String prefix, int count) => [
  for (var i = 0; i < count; i += 1) '$prefix$i',
];

void main() {
  // The test font would wrap the macros of a row.
  setUpAll(loadRealFonts);

  group('M17', () {
    testWidgets('M17: a meal time that already fits does not scroll the '
        'diary', (tester) async {
      // One entry only, so that the open meal time is short enough to have
      // the room of M49 below it when it stands at the top.
      await _pump(tester, lunchEntries: 1);
      final visible = _visible(tester);
      await _placeBlockTop(tester, 'lunch', visible.top + 10);
      final before = _page(tester).pixels;

      await tapImageRow(tester, 'lunch');

      final block = _openBlock(tester, 'lunch', _ids('l', 1));
      expect(block.top, greaterThanOrEqualTo(visible.top));
      expect(block.bottom, lessThanOrEqualTo(visible.bottom), reason: 'setup');
      expect(_page(tester).pixels, closeTo(before, 0.5));
    });

    testWidgets('M17: a meal time partly outside scrolls until the whole '
        'meal time is in the visible part', (tester) async {
      await _pump(tester);
      final visible = _visible(tester);
      await _placeBlockTop(tester, 'lunch', visible.bottom - 110);

      await tapImageRow(tester, 'lunch');

      final block = _openBlock(tester, 'lunch', _ids('l', 3));
      expect(block.height, lessThan(visible.bottom - visible.top));
      expect(block.top, greaterThanOrEqualTo(visible.top - 0.5));
      expect(block.bottom, lessThanOrEqualTo(visible.bottom + 0.5));
    });

    testWidgets('M17: a meal time taller than the visible part scrolls '
        'until its heading stands at the top', (tester) async {
      await _pump(tester, lunchEntries: 25);
      final visible = _visible(tester);
      await _placeBlockTop(tester, 'lunch', visible.top + 150);

      await tapImageRow(tester, 'lunch');

      final block = _openBlock(tester, 'lunch', _ids('l', 25));
      expect(block.height, greaterThan(visible.bottom - visible.top));
      expect(block.top, inInclusiveRange(visible.top - 0.5, visible.top + 16));
    });

    testWidgets('M17: the last meal time, with the diary already at its '
        'end, shows its entries above the bottom bar', (tester) async {
      await _pump(tester);
      await _jumpTo(tester, 100000);

      await tapImageRow(tester, 'snack');

      final visible = _visible(tester);
      final block = _openBlock(tester, 'snack', _ids('s', 3));
      expect(block.bottom, lessThanOrEqualTo(visible.bottom + 0.5));
      expect(block.top, greaterThanOrEqualTo(visible.top - 0.5));
    });

    testWidgets('M17: the scroll is soft: it is still under way after '
        '100 ms and has ended after a second', (tester) async {
      await _pump(tester);
      final visible = _visible(tester);
      await _placeBlockTop(tester, 'lunch', visible.bottom - 110);
      final before = _page(tester).pixels;

      await tester.tap(find.byKey(MealBarKeys.imageRow('lunch')));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 100));
      final during = _page(tester).pixels;
      await settle(tester);
      final after = _page(tester).pixels;

      expect(after, isNot(closeTo(before, 0.5)), reason: 'it scrolled');
      expect(during, isNot(closeTo(after, 0.5)), reason: 'not a jump');
    });
  });

  group('M18', () {
    Future<double> gapBelowLast(
      WidgetTester tester,
      FoodListView view, {
      bool open = false,
    }) async {
      await _pump(tester, view: view);
      if (open) await tapImageRow(tester, 'snack');
      await _jumpTo(tester, 100000);
      final lastRow = find.byKey(DiaryMealsSectionKeys.entryTile('s2'));
      // Opened, the last line is "Mahlzeit kopieren" (M56).
      final bottom = open
          ? openedBottom(tester, 'snack', ['s0', 's1', 's2'])
          : view == FoodListView.list
          ? tester.getRect(lastRow).bottom
          : tester.getRect(find.byKey(MealBarKeys.imageRow('snack'))).bottom;
      return barTop(tester) - bottom;
    }

    testWidgets('M18: open or closed, the last meal time keeps the room of '
        'the list plus one entry row above the bottom bar', (tester) async {
      final list = await gapBelowLast(tester, FoodListView.list);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester);
      await tapImageRow(tester, 'snack');
      final rowHeight = tester
          .getRect(find.byKey(DiaryMealsSectionKeys.entryTile('s2')))
          .height;
      await tester.pumpWidget(const SizedBox.shrink());

      final open = await gapBelowLast(tester, FoodListView.bars, open: true);
      await tester.pumpWidget(const SizedBox.shrink());
      final closed = await gapBelowLast(tester, FoodListView.bars);

      expect(open, greaterThanOrEqualTo(list + rowHeight - 1), reason: 'open');
      expect(
        closed,
        greaterThanOrEqualTo(list + rowHeight - 1),
        reason: 'closed',
      );
    });
  });

  group('M19', () {
    testWidgets('M19: more air between "Schritte" and the card of the meal '
        'times than between "Tagesbudget" and "Schritte"', (tester) async {
      final harness = await mealDay(
        eaten: [food('l1', 'Nudeln', MealType.lunch)],
      );
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps),
          place(DiaryTileIds.entries, mode: FoodListView.bars.id),
        ],
        hidden: const [DiaryTileIds.week],
      );
      await harness.pumpDiary(tester);

      final budget = slotRect(tester, DiaryTileIds.budget);
      final steps = slotRect(tester, DiaryTileIds.steps);
      final card = tester.getRect(find.byKey(MealBarKeys.card));
      expect(
        card.top - steps.bottom,
        greaterThan(steps.top - budget.bottom + 1),
      );
    });
  });
}
