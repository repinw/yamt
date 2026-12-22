// M69 (look): the grey surface behind a planned drawn icon in "Balken" is a
// rounded square that follows the dashed frame, not a circle.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_dashed_frame_painter.dart';

import '../../../helpers/item_icon_finders.dart';
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  testWidgets('M69: the surface behind a planned drawn icon is a rounded '
      'square, no rounder than the dashed frame', (tester) async {
    final harness = await mealDay(
      planned: [
        entryWithIcon(
          food('p1', 'Tomate', MealType.dinner, kcal: 100, hour: 19),
          'tomate',
        ),
      ],
      view: FoodListView.bars,
    );
    await harness.pumpHome(tester);

    final frame = find.byKey(MealBarKeys.imageFrame('p1'));
    expect(iconIn(frame, 'tomate'), findsOneWidget, reason: 'setup: drawn');
    final surface = find.descendant(
      of: frame,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color != null,
      ),
    );
    expect(surface, findsOneWidget, reason: 'setup: the grey surface');
    final decoration =
        tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.rectangle);
    final corner = (decoration.borderRadius! as BorderRadius).topLeft.x;
    final frameCorner =
        (tester.widget<CustomPaint>(frame).painter! as DiaryDashedFramePainter)
            .radius;
    expect(corner, greaterThan(0), reason: 'Rounded corners.');
    expect(
      corner,
      lessThan(tester.getSize(surface).shortestSide / 2),
      reason: 'Half the side or more is a circle.',
    );
    expect(corner, lessThanOrEqualTo(frameCorner), reason: 'As the frame.');
  });
}
