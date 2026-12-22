// The look criteria of the phone test 2 (2026-12-22) that the wide test font
// hides, so they run in the app's real font (Geist), on phones 360 and 384 dp
// wide: M62 (the switch of the meal page), M65 (the columns E, K, F of eaten
// and planned rows opened in "Balken"), M32 (names of meal times at 200 %)
// and L3 (the macro line at 200 %).
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show germanLinesIn;
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

/// Makes the screen [width] logical pixels wide, as a phone of that width.
Future<void> _phoneWidth(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width * 2.5, 4000);
  await settle(tester);
}

Rect _rect(WidgetTester tester, Key key) =>
    tester.getRect(find.byKey(key).first);

/// The label of a half of the switch: its Text.
Rect _label(WidgetTester tester, Key half) => tester.getRect(
  find.descendant(of: find.byKey(half), matching: find.byType(Text)).first,
);

void main() {
  setUpAll(loadRealFonts);

  group('M62 in the real font', () {
    final eaten = [food('e1', 'Nudeln', MealType.lunch, kcal: 300)];
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 100)];

    Future<void> pumpPage(WidgetTester tester, double width) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(
        tester,
        location: AppRoutes.homeDiaryMealPath('lunch'),
      );
      expect(find.byKey(MealPageKeys.page), findsOneWidget, reason: 'setup');
      await _phoneWidth(tester, width);
    }

    for (final width in [360.0, 384.0]) {
      for (final pick in [
        MealPageKeys.switchEaten,
        MealPageKeys.switchWithPlanned,
      ]) {
        testWidgets('M62: ${width.toInt()} dp, ${pick.value}: the check mark '
            'stands left of its label on one line, both labels on one line '
            'height', (tester) async {
          await pumpPage(tester, width);
          await tester.tap(find.byKey(pick));
          await settle(tester);

          final chosen = find.descendant(
            of: find.byKey(pick),
            matching: find.byKey(MealPageKeys.switchSelected),
          );
          expect(chosen, findsOneWidget, reason: 'the chosen half has a mark');
          final mark = tester.getRect(chosen);
          final label = _label(tester, pick);
          expect(
            mark.right,
            lessThanOrEqualTo(label.left + 0.5),
            reason: 'the check mark $mark is left of the label $label',
          );
          expect(
            (mark.center.dy - label.center.dy).abs(),
            lessThanOrEqualTo(label.height / 2),
            reason: 'the check mark and the label stand on one line',
          );
          final eatenLabel = _label(tester, MealPageKeys.switchEaten);
          final plannedLabel = _label(tester, MealPageKeys.switchWithPlanned);
          expect(
            (eatenLabel.center.dy - plannedLabel.center.dy).abs(),
            lessThanOrEqualTo(1),
            reason:
                'both labels stand at one line height: $eatenLabel, '
                '$plannedLabel',
          );
        });
      }
    }

    testWidgets('M62: 360 dp at 200 %: no letter closer than 4 dp to the '
        'outline, the check mark does not touch it', (tester) async {
      setTextScale(tester, 2);
      await pumpPage(tester, 360);

      for (final pick in [
        MealPageKeys.switchEaten,
        MealPageKeys.switchWithPlanned,
      ]) {
        await tester.tap(find.byKey(pick));
        await settle(tester);
        final control = _rect(tester, MealPageKeys.switchControl);
        for (final half in [
          MealPageKeys.switchEaten,
          MealPageKeys.switchWithPlanned,
        ]) {
          final label = _label(tester, half);
          expect(
            label.top,
            greaterThanOrEqualTo(control.top + 4),
            reason: '$half: no letter within 4 dp of the top outline',
          );
          expect(
            label.bottom,
            lessThanOrEqualTo(control.bottom - 4),
            reason: '$half: no letter within 4 dp of the bottom outline',
          );
          expect(label.left, greaterThanOrEqualTo(control.left + 4));
          expect(label.right, lessThanOrEqualTo(control.right - 4));
        }
        final mark = tester.getRect(
          find
              .descendant(
                of: find.byKey(pick),
                matching: find.byKey(MealPageKeys.switchSelected),
              )
              .first,
        );
        expect(
          mark.top,
          greaterThan(control.top + 1),
          reason: 'the check mark $mark does not touch the outline $control',
        );
        expect(mark.bottom, lessThan(control.bottom - 1));
      }
    });
  });

  group('M65 in the real font', () {
    CalorieEntry planned(int kcal) => food(
      'p1',
      'Skyr',
      MealType.lunch,
      kcal: kcal.toDouble(),
      protein: 16.5,
      carbs: 5.6,
      fat: 0.2,
    );

    for (final width in [360.0, 384.0]) {
      for (final kcal in [5, 60, 600, 1200]) {
        testWidgets('M65: ${width.toInt()} dp, planned "$kcal kcal": E, K '
            'and F of the eaten and the planned row opened in "Balken" stand '
            'at the same x', (tester) async {
          final harness = await mealDay(
            eaten: [
              food(
                'e1',
                'Nudeln',
                MealType.lunch,
                kcal: 300,
                protein: 16.5,
                carbs: 5.6,
                fat: 0.2,
              ),
            ],
            planned: [planned(kcal)],
            view: FoodListView.bars,
          );
          await harness.pumpDiary(tester);
          await _phoneWidth(tester, width);
          await tapImageRow(tester, 'lunch');

          final eatenRow = find.byKey(DiaryMealsSectionKeys.entryTile('e1'));
          final plannedRow = find.byKey(
            DiaryMealsSectionKeys.plannedEntryTile('p1'),
          );
          expect(eatenRow, findsOneWidget, reason: 'setup: the eaten row');
          expect(plannedRow, findsOneWidget, reason: 'setup: the planned row');
          final a = germanLinesIn(tester, eatenRow).single;
          final b = germanLinesIn(tester, plannedRow).single;
          expect(
            b.firstLetter.rect.left,
            closeTo(a.firstLetter.rect.left, 0.5),
            reason: 'E',
          );
          expect(
            b.secondLetter.rect.left,
            closeTo(a.secondLetter.rect.left, 0.5),
            reason: 'K',
          );
          expect(
            b.thirdLetter.rect.left,
            closeTo(a.thirdLetter.rect.left, 0.5),
            reason: 'F',
          );
        });
      }
    }
  });

  group('M32 in the real font', () {
    for (final width in [360.0, 384.0]) {
      testWidgets('M32: ${width.toInt()} dp at 200 %: "Mittagessen" and '
          '"Abendessen" never break inside a word, the macros go under the '
          'name when they do not fit beside it', (tester) async {
        setTextScale(tester, 2);
        final harness = await mealDay(
          eaten: [
            food(
              'e1',
              'Nudeln',
              MealType.lunch,
              kcal: 1100,
              protein: 127,
              carbs: 225,
              fat: 84,
            ),
            food(
              'e2',
              'Suppe',
              MealType.dinner,
              kcal: 500,
              protein: 127,
              carbs: 225,
              fat: 84,
            ),
          ],
          view: FoodListView.bars,
        );
        final errors = <String>[];
        final previous = FlutterError.onError;
        FlutterError.onError = (details) =>
            errors.add(details.exceptionAsString());
        await harness.pumpDiary(tester);
        await _phoneWidth(tester, width);
        FlutterError.onError = previous;

        for (final meal in ['lunch', 'dinner']) {
          final name = find.byKey(MealBarKeys.headingName(meal));
          expect(name, findsOneWidget, reason: meal);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: name, matching: find.byType(RichText)).first,
          );
          final plain = paragraph.text.toPlainText();
          final lines = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: plain.length),
              )
              .map((box) => box.top.round())
              .toSet();
          expect(
            lines.length,
            1,
            reason: '"$plain" stands on one line, no break inside the word',
          );
          final nameRect = tester.getRect(name);
          final macros = _rect(tester, MealBarKeys.macroLine(meal));
          expect(
            macros.left >= nameRect.right - 0.5 ||
                macros.top >= nameRect.bottom - 0.5,
            isTrue,
            reason:
                'the macros $macros stand beside or under the name '
                '$nameRect',
          );
        }
        expect(
          errors.where((e) => e.contains('diary_meal')),
          isEmpty,
          reason: 'the meal block overflows',
        );
      });
    }
  });

  group('L3 in the real font', () {
    /// The height of the letter E of the macro line of [row] as painted,
    /// with every scale between the paragraph and the screen counted.
    double paintedLetterHeight(WidgetTester tester, Finder row) {
      final line = germanLinesIn(tester, row).first;
      final letter = line.firstLetter;
      for (final element
          in find
              .descendant(of: row, matching: find.byType(RichText))
              .evaluate()) {
        final paragraph = element.renderObject;
        if (paragraph is! RenderParagraph) continue;
        if (paragraph.text.toPlainText() != letter.wholeText) continue;
        final scale = paragraph.getTransformTo(null).entry(1, 1);
        return letter.rect.height * scale;
      }
      fail('the paragraph of the macro line was not found');
    }

    testWidgets('L3: at 200 % the macro line of an eaten and of a planned '
        'row is not smaller than at 100 %', (tester) async {
      final heights = <double, List<double>>{};
      for (final scale in [1.0, 2.0]) {
        setTextScale(tester, scale);
        final harness = await mealDay(
          eaten: [
            food(
              'e1',
              'Nudeln',
              MealType.lunch,
              kcal: 1234,
              protein: 127,
              carbs: 225,
              fat: 84,
            ),
          ],
          planned: [
            food(
              'p1',
              'Skyr',
              MealType.lunch,
              kcal: 1234,
              protein: 127,
              carbs: 225,
              fat: 84,
            ),
          ],
          view: FoodListView.list,
        );
        // The budget card overflows at large text; that is no part of this
        // criterion.
        final previous = FlutterError.onError;
        FlutterError.onError = (_) {};
        await harness.pumpDiary(tester);
        await _phoneWidth(tester, 360);
        FlutterError.onError = previous;
        heights[scale] = [
          paintedLetterHeight(
            tester,
            find.byKey(DiaryMealsSectionKeys.entryTile('e1')),
          ),
          paintedLetterHeight(
            tester,
            find.byKey(DiaryMealsSectionKeys.plannedEntryTile('p1')),
          ),
        ];
        await tester.pumpWidget(const SizedBox.shrink());
      }

      for (final (i, row) in ['eaten', 'planned'].indexed) {
        expect(
          heights[2.0]![i],
          greaterThanOrEqualTo(heights[1.0]![i] - 0.3),
          reason:
              'the macro line of the $row row at 200 % '
              '(${heights[2.0]![i]}) is not smaller than at 100 % '
              '(${heights[1.0]![i]})',
        );
      }
    });
  });
}
