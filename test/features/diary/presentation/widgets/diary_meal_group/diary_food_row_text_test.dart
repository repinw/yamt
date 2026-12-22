// DiaryFoodRowText: the kcal stand beside the name while the name keeps at
// least AppSizes.foodRowNameMinWidth (scaled with the text); where it would
// keep less, kcal and amount stand under the name, right-aligned, and
// nothing overflows.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row_text.dart';

Future<void> _pump(WidgetTester tester, double width, {double scale = 1}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: app!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: const DiaryFoodRowText(
                details: Text('Skyr', key: Key('name')),
                kcalText: '190 kcal',
                amount: '150 g',
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  const name = Key('name');

  /// The width at which the name keeps exactly its minimum next to the
  /// figures.
  Future<double> edgeWidth(WidgetTester tester, double scale) async {
    await _pump(tester, 2000, scale: scale);
    final figures = tester.getRect(find.text('190 kcal')).width;
    return figures + AppSpacing.md + AppSizes.foodRowNameMinWidth * scale;
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('kcal and amount stand beside the name while the name keeps '
        'its minimum (scale $scale)', (tester) async {
      final edge = await edgeWidth(tester, scale);

      await _pump(tester, edge + 6, scale: scale);

      final nameRect = tester.getRect(find.byKey(name));
      final kcal = tester.getRect(find.text('190 kcal'));
      expect(kcal.left, greaterThanOrEqualTo(nameRect.right - 0.5));
      expect(
        kcal.top,
        lessThan(nameRect.bottom),
        reason: 'beside the name, in line with its first line',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('kcal and amount stand under the name, right-aligned, when '
        'the name would keep less (scale $scale)', (tester) async {
      final edge = await edgeWidth(tester, scale);

      await _pump(tester, edge - 6, scale: scale);

      final nameRect = tester.getRect(find.byKey(name));
      final kcal = tester.getRect(find.text('190 kcal'));
      final amount = tester.getRect(find.text('150 g'));
      expect(
        kcal.top,
        greaterThanOrEqualTo(nameRect.bottom - 0.5),
        reason: 'the kcal stand under the name',
      );
      expect(amount.top, greaterThanOrEqualTo(kcal.bottom - 0.5));
      expect(
        kcal.right,
        closeTo(edge - 6, 0.5),
        reason: 'right-aligned at the row edge',
      );
      expect(amount.right, closeTo(edge - 6, 0.5));
      expect(tester.takeException(), isNull);
    });
  }
}
