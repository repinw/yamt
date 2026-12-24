// K63 (Look): the light part of "Schritt | Zutaten" lies whole inside the
// frame of the switch, and each half stays as high as a finger needs.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_view_switch.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  void expectWholeInside(WidgetTester tester, Key half) {
    final frame = tester.getRect(
      find
          .ancestor(
            of: find.byKey(half),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Material &&
                  widget.shape is RoundedRectangleBorder &&
                  (widget.shape! as RoundedRectangleBorder).side !=
                      BorderSide.none,
            ),
          )
          .first,
    );
    final ink = FoodLabelColors.of(tester.element(find.byKey(half))).ink;
    final light = find.byWidgetPredicate(
      (widget) => widget is Material && widget.color == ink,
    );
    final fill = tester.getRect(
      find.descendant(of: find.byKey(half), matching: light),
    );
    expect(fill.top, greaterThan(frame.top));
    expect(fill.bottom, lessThan(frame.bottom));
    expect(fill.left, greaterThan(frame.left));
    expect(fill.right, lessThan(frame.right));
    expect(
      tester.getSize(find.byKey(half)).height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
  }

  testWidgets('K63: the light part lies whole inside the frame, on "Schritt" '
      'and on "Zutaten"', (tester) async {
    await openLook(tester, harness, at: 1);

    expectWholeInside(tester, KochmodusViewSwitch.stepKey);
    await tapText(tester, harness, 'Zutaten');
    expectWholeInside(tester, KochmodusViewSwitch.ingredientsKey);
  });
}
