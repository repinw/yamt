// M25 to M27 of lib/features/diary/CRITERIA.md (#1015 step 2): the view
// "Balken" in edit mode (dimmed like the other tiles; outline and frame lie on
// the box of its card, see also D34 and D38 in their own files), "Zurücksetzen"
// brings back "Balken", and the hint about open plans stays in the food list.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_overdue_plans_hint.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';
import 'tile_edit_pixels.dart';

double? _ratio(ScreenShot open, ScreenShot closed, Rect rect, Rect menu) {
  final a = open.meanLuminanceOutside(rect, menu);
  final b = closed.meanLuminanceOutside(rect, menu);
  if (a == null || b == null || b < 0.002) {
    return null;
  }
  return a / b;
}

Rect? _keyedRect(WidgetTester tester, Finder finder) =>
    finder.evaluate().isEmpty ? null : tester.getRect(finder.first);

void main() {
  group('M25', () {
    testWidgets('M25: with the menu of another tile open, the view "Balken" '
        'is dimmed like "Schritte": bands, headings, bars, numbers, images', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: [
          food('b1', 'Müsli', MealType.breakfast, kcal: 150, protein: 5),
          food('l1', 'Nudeln', MealType.lunch, kcal: 500, carbs: 80),
          food('d1', 'Suppe', MealType.dinner, kcal: 200, hour: 19),
        ],
        planned: [food('p1', 'Skyr', MealType.dinner, kcal: 100, hour: 19)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.week);
      expect(
        menuTitled(tester, 'Wochenzielbalance'),
        isTrue,
        reason: 'menu is open',
      );
      final menu = menuRect(tester).inflate(4);
      final entries = slotRect(tester, DiaryTileIds.entries);
      final open = await takeScreenShot(tester);

      final steps = slotRect(tester, DiaryTileIds.steps);
      await tester.tap(find.byKey(TileEditKeys.menuClose));
      await settle(tester);
      expect(menuOpen(tester), isFalse, reason: 'the menu is closed');
      final closed = await takeScreenShot(tester);

      final reference = _ratio(open, closed, steps, menu)!;
      expect(reference, lessThanOrEqualTo(0.45), reason: 'Schritte is dimmed');
      var measured = 0;
      void expectSame(String what, Rect? rect) {
        if (rect == null) return;
        final ratio = _ratio(open, closed, rect, menu);
        if (ratio == null) return;
        measured += 1;
        expect(
          (ratio - reference).abs(),
          lessThanOrEqualTo(0.08),
          reason:
              '$what is dimmed like Schritte (ratio $ratio, reference '
              '$reference)',
        );
      }

      final third = entries.height / 3;
      for (var i = 0; i < 3; i += 1) {
        expectSame(
          'Essensliste band $i',
          Rect.fromLTWH(
            entries.left,
            entries.top + i * third,
            entries.width,
            third,
          ),
        );
      }
      for (final meal in ['breakfast', 'lunch', 'dinner']) {
        expectSame(
          'heading of $meal',
          _keyedRect(tester, find.byKey(MealBarKeys.heading(meal))),
        );
        expectSame(
          'bar of $meal',
          _keyedRect(tester, find.byKey(MealBarKeys.bar(meal))),
        );
        expectSame(
          'image row of $meal',
          _keyedRect(tester, find.byKey(MealBarKeys.imageRow(meal))),
        );
      }
      expect(measured, greaterThan(3), reason: 'something was measured');
    });

    testWidgets('M25: in edit mode the outline and the frame of '
        '"Essensliste" in "Balken" lie on the box of its card (M53) and '
        'cover no macro line, bar number, image or arrow', (tester) async {
      final harness = await mealDay(
        eaten: [
          food('l1', 'Nudeln', MealType.lunch, kcal: 500, carbs: 80),
          food('d1', 'Suppe', MealType.dinner, kcal: 900, hour: 19),
        ],
        planned: [food('p1', 'Skyr', MealType.dinner, kcal: 100, hour: 19)],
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
      final inner = outline.deflate(1.5);
      final frame = tester.getRect(frameIn(DiaryTileIds.entries).first);

      final parts = <String, Rect>{};
      for (final meal in ['lunch', 'dinner']) {
        for (final (name, key) in [
          ('macro line', MealBarKeys.macroLine(meal)),
          ('bar number', MealBarKeys.barNumber(meal)),
          ('row arrow', MealBarKeys.rowArrow(meal)),
          ('heading arrow', MealBarKeys.headingArrow(meal)),
        ]) {
          final rect = _keyedRect(tester, find.byKey(key));
          if (rect != null) parts['$name of $meal'] = rect;
        }
      }
      for (final id in ['l1', 'd1', 'p1']) {
        final rect = _keyedRect(tester, find.byKey(MealBarKeys.image(id)));
        if (rect != null) parts['image $id'] = rect;
      }
      expect(parts.length, greaterThan(8), reason: 'the setup shows them');
      final card = tester.getRect(find.byKey(MealBarKeys.card));
      expect(
        outline.left,
        closeTo(card.left, 2),
        reason: 'the outline $outline lies on the left of the card $card',
      );
      expect(
        outline.right,
        closeTo(card.right, 2),
        reason: 'the outline $outline lies on the right of the card $card',
      );
      for (final MapEntry(key: name, value: rect) in parts.entries) {
        expect(
          rect.left,
          greaterThanOrEqualTo(inner.left),
          reason: '$name $rect is covered by the left of the outline $outline',
        );
        expect(
          rect.right,
          lessThanOrEqualTo(inner.right),
          reason: '$name $rect is covered by the right of the outline $outline',
        );
        expect(frame.contains(rect.topLeft), isTrue);
      }
    });
  });

  group('M26', () {
    testWidgets('M26: "Zurücksetzen" shows "Essensliste" in "Balken" again', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: [food('l1', 'Nudeln', MealType.lunch, kcal: 300)],
        view: FoodListView.list,
      );
      await harness.pumpDiary(tester);
      expect(
        find.byKey(DiaryMealsSectionKeys.entryTile('l1')),
        findsOneWidget,
        reason: 'setup: the list',
      );
      await holdTile(tester, DiaryTileIds.budget);

      await tapReset(tester);
      await confirmReset(tester);

      expect(inEditMode(), isTrue);
      expect(find.byKey(MealBarKeys.block('lunch')), findsOneWidget);
      expect(find.byKey(DiaryMealsSectionKeys.entryTile('l1')), findsNothing);
    });
  });

  group('M27', () {
    Future<double> hintOffset(WidgetTester tester, FoodListView view) async {
      final harness = await mealDay(
        eaten: [food('l1', 'Nudeln', MealType.lunch, kcal: 300)],
        planned: [food('old', 'Skyr', MealType.lunch, dayOffset: 1)],
        view: view,
      );
      await harness.pumpDiary(tester);
      final hint = find.byType(DiaryOverduePlansHint);
      expect(hint, findsOneWidget, reason: 'the hint shows in $view');
      final offset =
          tester.getRect(hint).top - slotRect(tester, DiaryTileIds.entries).top;
      await tester.pumpWidget(const SizedBox.shrink());
      return offset;
    }

    testWidgets('M27: the hint about open plans shows in "Balken" at the '
        'place it has in "Liste"', (tester) async {
      final inList = await hintOffset(tester, FoodListView.list);
      final inBars = await hintOffset(tester, FoodListView.bars);

      expect(inBars, closeTo(inList, 1));
    });
  });
}
