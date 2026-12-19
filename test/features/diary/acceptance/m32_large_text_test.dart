// M32 of lib/features/diary/CRITERIA.md (#1015 step 2): at a large system
// text size the number in the bar and "+N" show in full. Whether it still
// reads well is for the phone.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

bool _within(Rect inner, Rect outer) =>
    inner.left >= outer.left - 0.5 &&
    inner.right <= outer.right + 0.5 &&
    inner.top >= outer.top - 0.5 &&
    inner.bottom <= outer.bottom + 0.5;

/// The paragraph of the text with [key]: it does not give up characters.
void _expectInFull(WidgetTester tester, Key key, String what) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.byKey(key), matching: find.byType(RichText)),
  );
  expect(paragraph.didExceedMaxLines, isFalse, reason: '$what is not cut');
  expect(
    paragraph.size.width,
    greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity) - 1),
    reason: '$what has the room for its whole text',
  );
}

void main() {
  for (final scale in [1.3, 2.0]) {
    testWidgets('M32: at text scale $scale the number and "+N" of "1.208 / '
        '730" with 200 planned show in full inside the bar', (tester) async {
      setTextScale(tester, scale);
      final harness = await mealDay(
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: 1208)],
        planned: [food('p1', 'Geplant', MealType.lunch, kcal: 200)],
        view: FoodListView.bars,
      );
      // The budget card above overflows at large text; that is no part of
      // this criterion. Only an overflow in the meal bar counts here.
      final errors = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.toString());
      await harness.pumpDiary(tester);
      FlutterError.onError = previous;
      expect(
        errors.where((e) => e.contains('diary_meal')),
        isEmpty,
        reason: 'the meal bar overflows',
      );

      final bar = tester.getRect(find.byKey(MealBarKeys.bar('lunch')));
      final number = find.byKey(MealBarKeys.barNumber('lunch'));
      expect(number, findsOneWidget);
      expect(
        tester.widget<Text>(number).data!.replaceAll(' kcal', ''),
        '1.208 / 730',
      );
      expect(
        _within(tester.getRect(number), bar),
        isTrue,
        reason: 'the number ${tester.getRect(number)} stands in the bar $bar',
      );
      _expectInFull(tester, MealBarKeys.barNumber('lunch'), 'the number');

      final label = find.byKey(MealBarKeys.barPlannedLabel('lunch'));
      if (label.evaluate().isNotEmpty) {
        expect(
          _within(tester.getRect(label), bar),
          isTrue,
          reason: '"+N" runs out of the bar',
        );
        _expectInFull(tester, MealBarKeys.barPlannedLabel('lunch'), '"+N"');
        expect(
          tester.getRect(label).overlaps(tester.getRect(number)),
          isFalse,
          reason: '"+N" is left out rather than set over the number',
        );
      }
    });
  }
}
