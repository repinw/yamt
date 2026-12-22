// The geometry of "Essensliste" in "Balken" (review of #1015 step 2, M4 and
// M25 of lib/features/diary/CRITERIA.md): the card is the tile. Dragging it
// in edit mode leaves a cell as high as the tile and lifts a copy from where
// the card stood, and the view choice paints no second box around the card.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Card, Material, MaterialType;
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

/// Whether [widget] paints a box (a fill, a border or a shape) of its own.
bool _paintsBox(Widget widget) {
  if (widget is ColoredBox) return true;
  if (widget is DecoratedBox) {
    final decoration = widget.decoration;
    return decoration is! BoxDecoration ||
        decoration.color != null ||
        decoration.border != null ||
        decoration.gradient != null;
  }
  if (widget is Card) return true;
  if (widget is Material) return widget.type != MaterialType.transparency;
  return false;
}

void main() {
  group('M25 drag of "Essensliste" in "Balken"', () {
    Future<({Rect card, Rect weight, Rect tile, TestGesture gesture})> lift(
      WidgetTester tester,
    ) async {
      final harness = await mealDay(
        eaten: [
          food('l1', 'Nudeln', MealType.lunch, kcal: 500, carbs: 80),
          food('d1', 'Suppe', MealType.dinner, kcal: 300, hour: 19),
        ],
      );
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.entries, mode: FoodListView.bars.id),
          place(DiaryTileIds.weight),
        ],
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      expect(inEditMode(), isTrue, reason: 'setup: edit mode');
      final card = tester.getRect(find.byKey(MealBarKeys.card));
      final weight = slotRect(tester, DiaryTileIds.weight);
      final tile = slotRect(tester, DiaryTileIds.entries);
      final gesture = await tester.startGesture(card.center);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 100));
      return (card: card, weight: weight, tile: tile, gesture: gesture);
    }

    testWidgets('M25: lifting the card in edit mode leaves a cell as high as '
        'the tile was: no tile below moves', (tester) async {
      final start = await lift(tester);

      final after = slotRect(tester, DiaryTileIds.weight);
      expect(
        after.top,
        closeTo(start.weight.top, 0.5),
        reason:
            'the tile below moved by ${after.top - start.weight.top} dp when '
            'the drag started; the cell left is not as high as the tile was '
            '(${start.tile.height} dp)',
      );

      await start.gesture.up();
      await settle(tester);
    });

    testWidgets('M25: the lifted copy of the card starts where the card '
        'stood', (tester) async {
      final start = await lift(tester);

      final copy = find.byKey(MealBarKeys.card);
      expect(copy, findsOneWidget, reason: 'the lifted copy shows the card');
      expect(
        tester.getRect(copy).center.dy,
        closeTo(start.card.center.dy, 3),
        reason: 'the lifted copy starts where the card stood',
      );
      expect(tester.getRect(copy).center.dx, closeTo(start.card.center.dx, 3));

      await start.gesture.up();
      await settle(tester);
    });
  });

  group('M4 preview of "Balken"', () {
    testWidgets('M4: around the card of the preview stands no second painted '
        'box', (tester) async {
      final harness = await mealDay(
        eaten: [food('l1', 'Nudeln', MealType.lunch, kcal: 300)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      final sheet = await openViewChoice(tester);
      await tapView(tester, sheet, FoodListView.bars.label);

      final card = find.descendant(
        of: find.byKey(FoodListViewKeys.shownTile),
        matching: find.byKey(MealBarKeys.card),
      );
      expect(card, findsOneWidget, reason: 'setup: the card in the preview');
      final boxes = find.ancestor(
        of: card,
        matching: find.byWidgetPredicate(_paintsBox),
      );
      expect(
        boxes.evaluate().map((e) => e.widget.runtimeType).toList(),
        isEmpty,
        reason: 'a box that the card sits in: the card is the tile',
      );
      expect(find.byKey(FoodListViewKeys.shownBackground), findsNothing);
    });
  });
}
