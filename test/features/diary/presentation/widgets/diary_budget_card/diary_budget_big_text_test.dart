import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_big_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

void main() {
  Future<double> fontSizeIn(
    WidgetTester tester,
    String text,
    double width,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: DiaryBudgetBigText(
              text,
              size: 64,
              color: const Color(0xFF000000),
            ),
          ),
        ),
      ),
    );
    final widget = tester.widget<Text>(
      find.byKey(DiaryBudgetCardKeys.kcalValue),
    );
    expect(tester.takeException(), isNull);
    return widget.style!.fontSize!;
  }

  testWidgets('keeps the full size when the text fits', (tester) async {
    expect(await fontSizeIn(tester, '900', 400), 64);
  });

  testWidgets('shrinks to fit a narrow column and stays on one line', (
    tester,
  ) async {
    final size = await fontSizeIn(tester, '+12.500', 120);

    expect(size, lessThan(64));
    final rect = tester.getRect(find.byKey(DiaryBudgetCardKeys.kcalValue));
    expect(rect.width, lessThanOrEqualTo(120.5));
    expect(rect.height, lessThan(size * 1.6));
  });

  testWidgets('a longer text shrinks more than a shorter one', (tester) async {
    final short = await fontSizeIn(tester, '+1.250', 100);
    final long = await fontSizeIn(tester, '+12.500', 100);

    expect(long, lessThan(short));
  });
}
