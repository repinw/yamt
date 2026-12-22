// M32 of lib/features/diary/CRITERIA.md (#1015 step 2): at a large system
// text size the number in the bar and "+N" show in full. Whether it still
// reads well is for the phone.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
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
  for (final (scale, eatenKcal, shown) in [
    (1.3, 1208.0, '1.208 / 730'),
    (2.0, 1208.0, '1.208 / 730'),
    (1.3, 300.0, '300 / 730'),
    (2.0, 300.0, '300 / 730'),
  ]) {
    testWidgets('M32: at text scale $scale the number and "+N" of "$shown" '
        'with 200 planned show in full inside the bar', (tester) async {
      setTextScale(tester, scale);
      final harness = await mealDay(
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: eatenKcal)],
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
      expect(tester.widget<Text>(number).data!.replaceAll(' kcal', ''), shown);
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
        final plan = rectOf(tester, MealBarKeys.barPlanned('lunch'));
        expect(plan, isNotNull, reason: '"+N" needs the plan-colour part');
        expect(
          _within(tester.getRect(label), plan!),
          isTrue,
          reason: '"+N" stands wholly in the plan-colour part up to the target',
        );
        expect(
          tester.getRect(label).overlaps(tester.getRect(number)),
          isFalse,
          reason: '"+N" is left out rather than set over the number',
        );
      }
    });
  }

  testWidgets('M32: on the meal page at text scale 2.0 and 360 dp the kcal '
      'line and the switch show without overflow or cut text', (tester) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Essen', MealType.lunch, kcal: 1208)],
      planned: [food('p1', 'Geplant', MealType.lunch, kcal: 500)],
      view: FoodListView.bars,
      shares: '0,100,0,0',
    );
    await harness.pumpHome(
      tester,
      location: AppRoutes.homeDiaryMealPath('lunch'),
    );
    final errors = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exceptionAsString());
    tester.view.physicalSize = const Size(900, 4000);
    setTextScale(tester, 2);
    await settle(tester);
    FlutterError.onError = previous;

    expect(
      errors.where((e) => e.contains('overflowed')),
      isEmpty,
      reason: 'a RenderFlex overflows on the meal page',
    );
    final page = tester.getRect(find.byKey(MealPageKeys.page));
    for (final (key, what) in [
      (MealPageKeys.kcalNumber, 'the number'),
      (MealPageKeys.kcalTarget, '"/ target kcal"'),
      (MealPageKeys.kcalPlanned, '"+N geplant"'),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: what);
      _expectInFull(tester, key, what);
      final rect = tester.getRect(find.byKey(key));
      expect(rect.left, greaterThanOrEqualTo(page.left - 0.5), reason: what);
      expect(rect.right, lessThanOrEqualTo(page.right + 0.5), reason: what);
    }
    final control = tester.getRect(find.byKey(MealPageKeys.switchControl));
    expect(
      control.height,
      greaterThanOrEqualTo(47.5),
      reason: 'a 48 dp target',
    );
    expect(control.right, lessThanOrEqualTo(page.right + 0.5));
    expect(control.left, greaterThanOrEqualTo(page.left - 0.5));
  });
}
