import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_press_scale.dart';

void main() {
  const key = ValueKey('button');

  Widget app({bool reduceMotion = false}) => Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Center(
        child: DiaryBudgetPressScale(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: const SizedBox(key: key, width: 100, height: 100),
          ),
        ),
      ),
    ),
  );

  double scale(WidgetTester tester) =>
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

  testWidgets('gives while pressed and springs back when let go', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(scale(tester), 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(key)),
    );
    await tester.pump();
    expect(scale(tester), AppBudgetCard.pressScale);

    await gesture.up();
    await tester.pump();
    expect(scale(tester), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('does not take the tap from the button', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: DiaryBudgetPressScale(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(key: key, width: 100, height: 100),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(key));

    expect(taps, 1);
  });

  testWidgets('does not shrink when the system asks for less motion', (
    tester,
  ) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(key)),
    );
    await tester.pump();

    expect(scale(tester), 1);
    await gesture.up();
  });
}
