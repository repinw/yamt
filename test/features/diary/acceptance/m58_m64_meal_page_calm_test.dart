// M58 to M64 of lib/features/diary/CRITERIA.md (#1015 step 2, second round,
// 2026-12-22): the calmer meal page. One baseline for the kcal line, "Alle
// essen" at the right edge of the content, a soft fade above "Hinzufügen",
// the day under the title on another day, the switch labels centred and
// whole at large text, the switch and table only where they say something,
// and the copy icon only with something to copy.
//
// Phone only, in part: how soft the fade looks (M60: only that it fades, not
// how high) and whether the page reads calm.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show textRight;
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';
import 'tile_edit_pixels.dart';

Future<DiaryAcceptanceHarness> _pumpPage(
  WidgetTester tester, {
  List<CalorieEntry> eaten = const [],
  List<CalorieEntry> planned = const [],
  String meal = 'lunch',
  String shares = '20,50,20,10',
}) async {
  final harness = await mealDay(
    eaten: eaten,
    planned: planned,
    view: FoodListView.bars,
    shares: shares,
  );
  await harness.pumpHome(tester, location: AppRoutes.homeDiaryMealPath(meal));
  expect(find.byKey(MealPageKeys.page), findsOneWidget, reason: 'setup');
  return harness;
}

Rect _rect(WidgetTester tester, Key key) =>
    tester.getRect(find.byKey(key).first);

RenderParagraph _paragraph(WidgetTester tester, Key key) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(RichText),
        matchRoot: true,
      ),
    );

/// The y of the text baseline of the paragraph with [key] on the screen.
double _baseline(WidgetTester tester, Key key) {
  final paragraph = _paragraph(tester, key);
  final distance = paragraph.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  return paragraph.localToGlobal(Offset(0, distance)).dy;
}

Rect _textRect(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text.first);
  return paragraph.localToGlobal(Offset.zero) & paragraph.size;
}

void main() {
  group('M58', () {
    testWidgets('M58: 549 eaten, target 788, 473 planned: "549", "/ 788 '
        'kcal" and "+473 geplant" stand on one text baseline', (tester) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 549)],
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 473)],
        // 54 % of 1.460 kcal is 788.
        shares: '10,54,26,10',
      );

      expect(
        tester
            .widget<Text>(find.byKey(MealPageKeys.kcalTarget))
            .data!
            .replaceAll('\u00A0', ' '),
        '/ 788 kcal',
        reason: 'setup',
      );
      final number = _baseline(tester, MealPageKeys.kcalNumber);
      final target = _baseline(tester, MealPageKeys.kcalTarget);
      final plan = _baseline(tester, MealPageKeys.kcalPlanned);
      expect(target, closeTo(number, 1), reason: 'target vs number');
      expect(plan, closeTo(number, 1), reason: '"+473 geplant" vs number');
    });
  });

  group('M59', () {
    final planned = [
      food('p1', 'Skyr', MealType.lunch, kcal: 100),
      food('p2', 'Quark', MealType.lunch, kcal: 100),
    ];
    final eaten = [food('e1', 'Nudeln', MealType.lunch, kcal: 300)];

    testWidgets('M59: on the meal page "Alle essen" ends where the switch '
        'ends', (tester) async {
      await _pumpPage(tester, eaten: eaten, planned: planned);

      final text = _textRect(
        tester,
        find.descendant(
          of: find.byKey(MealPageKeys.eatAll),
          matching: find.text('Alle essen'),
        ),
      );
      final edge = _rect(tester, MealPageKeys.switchControl).right;
      expect(
        text.right,
        closeTo(edge, 2),
        reason: 'the text ends at $edge, not short of it',
      );
    });

    testWidgets('M59: opened in "Balken" "Alle essen" ends where the '
        'amount of the eaten row ends', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');

      final text = _textRect(
        tester,
        find.descendant(
          of: find.byKey(
            DiaryMealsSectionKeys.planAcceptAllButton(MealType.lunch),
          ),
          matching: find.text('Alle essen'),
        ),
      );
      // The kcal left the right end for the bar under the picture (K152).
      final amount = textRight(
        tester,
        find.byKey(DiaryMealsSectionKeys.entryTile('e1')),
      );
      expect(
        text.right,
        closeTo(amount, 2),
        reason: 'the amount ends at $amount',
      );
    });
  });

  group('M60', () {
    testWidgets(
      'M60: rows that pass behind "Hinzufügen" fade out above it: '
      'the same text is clearly paler close above the button than higher up',
      (tester) async {
        await _pumpPage(
          tester,
          eaten: [
            for (var i = 0; i < 120; i += 1)
              food(
                'e$i',
                'Essen $i',
                MealType.lunch,
                kcal: 10,
                hour: 6 + i % 14,
              ),
          ],
        );
        final scrollable = find
            .descendant(
              of: find.byKey(MealPageKeys.page),
              matching: find.byType(Scrollable),
            )
            .first;
        final buttonTop = _rect(tester, MealPageKeys.addButton).top;
        // Scrolled in, a row can be moved both ways: to 2 dp above the
        // button and to 120 dp above it. Pick the row nearest the middle.
        tester.state<ScrollableState>(scrollable).position.jumpTo(600);
        await settle(tester);
        int? middle;
        var nearest = double.infinity;
        for (var i = 0; i < 120; i += 1) {
          final tile = find.byKey(DiaryMealsSectionKeys.entryTile('e$i'));
          if (tile.evaluate().isEmpty) continue;
          final bottom = tester.getRect(tile.first).bottom;
          final off = (bottom - (buttonTop - 60)).abs();
          if (off < nearest) {
            nearest = off;
            middle = i;
          }
        }
        expect(middle, isNotNull, reason: 'setup: a row behind the button');

        // The darkest pixel of the text line of the middle row when it stands
        // [gap] dp above the button.
        Future<double> contrastAt(double gap) async {
          final text = find
              .descendant(
                of: find.byKey(DiaryMealsSectionKeys.entryTile('e$middle')),
                matching: find.textContaining('Essen $middle'),
              )
              .first;
          for (var i = 0; i < 4; i += 1) {
            final delta = tester.getRect(text).bottom - (buttonTop - gap);
            final position = tester.state<ScrollableState>(scrollable).position;
            position.jumpTo(position.pixels + delta);
            await settle(tester);
          }
          final rect = tester.getRect(text);
          expect(
            rect.bottom,
            closeTo(buttonTop - gap, 4),
            reason: 'setup: the row stands $gap dp above the button',
          );
          final shot = await takeScreenShot(tester);
          final background = shot.luminanceAt(rect.right + 6, rect.center.dy);
          var best = 0.0;
          for (var y = rect.top + 1; y < rect.bottom - 1; y += 1) {
            for (var x = rect.left + 1; x < rect.right - 1; x += 1) {
              final d = (shot.luminanceAt(x, y) - background).abs();
              if (d > best) best = d;
            }
          }
          return best;
        }

        final low = await contrastAt(2);
        final high = await contrastAt(120);
        expect(high, greaterThan(0.2), reason: 'setup: the text is visible');
        expect(
          low,
          lessThan(high * 0.7),
          reason: 'close above the button the text is faded, not cut hard',
        );
      },
    );
  });

  group('M61', () {
    final inTitle = find.byKey(MealPageKeys.title);

    bool showsDate() => find
        .byWidgetPredicate(
          (w) =>
              w is Text &&
              RegExp(r'^[A-Z][a-z], \d{1,2}\. \S+\.$').hasMatch(w.data ?? ''),
        )
        .evaluate()
        .isNotEmpty;

    testWidgets('M61: today: nothing stands under the title', (tester) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
      );

      expect(find.text('Mittagessen'), findsWidgets);
      expect(showsDate(), isFalse, reason: 'no date on today');
    });

    for (final (name, tap, date) in [
      ('yesterday', DiaryDayNavigatorKeys.previous, 'Mi, 18. Nov.'),
      ('tomorrow', DiaryDayNavigatorKeys.next, 'Fr, 20. Nov.'),
    ]) {
      testWidgets('M61: $name the title "Mittagessen" has the date "$date" '
          'under it', (tester) async {
        final harness = await mealDay(
          eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
          view: FoodListView.bars,
        );
        await harness.pumpHome(tester);
        await tester.tap(find.byKey(tap));
        await settle(tester);
        await tester.tap(mealPageTarget('lunch'));
        await settle(tester);
        expect(find.byKey(MealPageKeys.page), findsOneWidget, reason: 'setup');

        final text = find.descendant(
          of: find.byKey(MealPageKeys.page),
          matching: find.text(date),
        );
        expect(text, findsOneWidget);
        expect(
          tester.getRect(text).top,
          greaterThanOrEqualTo(tester.getRect(inTitle).bottom - 2),
          reason: 'the date stands under the title',
        );
      });
    }
  });

  group('M62', () {
    final eaten = [food('e1', 'Nudeln', MealType.lunch, kcal: 300)];
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 100)];

    Rect union(Rect a, Rect b) => a.expandToInclude(b);

    for (final pick in [
      MealPageKeys.switchEaten,
      MealPageKeys.switchWithPlanned,
    ]) {
      testWidgets(
        'M62: with ${pick == MealPageKeys.switchEaten ? 'eaten' : 'planned'} '
        'half '
        'chosen, the content of each half stands centred in it',
        (tester) async {
          await _pumpPage(tester, eaten: eaten, planned: planned);
          await tester.tap(find.byKey(pick));
          await settle(tester);

          for (final half in [
            MealPageKeys.switchEaten,
            MealPageKeys.switchWithPlanned,
          ]) {
            final box = _rect(tester, half);
            final label = tester.getRect(
              find
                  .descendant(of: find.byKey(half), matching: find.byType(Text))
                  .first,
            );
            var content = label;
            final mark = find.descendant(
              of: find.byKey(half),
              matching: find.byKey(MealPageKeys.switchSelected),
            );
            if (mark.evaluate().isNotEmpty) {
              content = union(content, tester.getRect(mark.first));
            }
            expect(
              content.center.dx,
              closeTo(box.center.dx, 1.5),
              reason: '$half: content $content in the half $box',
            );
          }
        },
      );
    }

    testWidgets('M62: at text size 200 % on a phone 360 dp wide both labels '
        'are whole: nothing cut, no "…", the switch grows with them', (
      tester,
    ) async {
      setTextScale(tester, 2);
      await _pumpPage(tester, eaten: eaten, planned: planned);
      tester.view.physicalSize = const Size(360 * 2.5, 4000);
      await settle(tester);

      final control = _rect(tester, MealPageKeys.switchControl);
      expect(control.height, greaterThanOrEqualTo(48));
      for (final half in [
        MealPageKeys.switchEaten,
        MealPageKeys.switchWithPlanned,
      ]) {
        final paragraph = find.descendant(
          of: find.byKey(half),
          matching: find.byType(RichText),
        );
        expect(paragraph, findsWidgets);
        expectShownInFull(tester, paragraph.first);
        expectNotClipped(tester, paragraph.first, '$half at 200 %');
        final label = tester.getRect(
          find
              .descendant(of: find.byKey(half), matching: find.byType(Text))
              .first,
        );
        final box = _rect(tester, half);
        expect(label.left, greaterThanOrEqualTo(box.left + 4));
        expect(label.right, lessThanOrEqualTo(box.right - 4));
        expect(
          label.top,
          greaterThanOrEqualTo(box.top + 4),
          reason: 'no letter cut at the top',
        );
        expect(
          label.bottom,
          lessThanOrEqualTo(box.bottom - 4),
          reason: 'no letter cut at the bottom',
        );
        expect(box.top, greaterThanOrEqualTo(control.top - 0.5));
        expect(box.bottom, lessThanOrEqualTo(control.bottom + 0.5));
      }
      expect(find.textContaining('…'), findsNothing);
      expect(find.textContaining('...'), findsNothing);
    });
  });

  group('M63', () {
    final eaten = [food('e1', 'Nudeln', MealType.lunch, kcal: 300)];
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 100)];

    testWidgets('M63: eaten and planned entries: the switch shows, the table '
        'shows', (tester) async {
      await _pumpPage(tester, eaten: eaten, planned: planned);

      expect(find.byKey(MealPageKeys.switchControl), findsOneWidget);
      expect(find.byType(EatLabelTable), findsOneWidget);
    });

    testWidgets('M63: only eaten entries: no switch, the table shows what '
        'was eaten', (tester) async {
      await _pumpPage(tester, eaten: eaten);

      expect(find.byKey(MealPageKeys.switchControl), findsNothing);
      expect(find.byKey(MealPageKeys.switchEaten), findsNothing);
      expect(find.byKey(MealPageKeys.switchWithPlanned), findsNothing);
      expect(find.byType(EatLabelTable), findsOneWidget);
    });

    testWidgets('M63: only planned entries: the switch shows and starts on '
        '"Mit Geplantem", whatever "Nach Plan" says', (tester) async {
      final harness = await mealDay(planned: planned, view: FoodListView.bars);
      await harness.pumpHome(tester);
      await turnAfterPlanOff(tester);
      await tester.tap(mealPageTarget('lunch'));
      await settle(tester);

      expect(find.byKey(MealPageKeys.switchControl), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(MealPageKeys.switchWithPlanned),
          matching: find.byKey(MealPageKeys.switchSelected),
        ),
        findsOneWidget,
        reason: 'starts on "Mit Geplantem"',
      );
      expect(find.byType(EatLabelTable), findsOneWidget);
    });

    testWidgets('M63: nothing eaten, nothing planned: neither switch nor '
        'table', (tester) async {
      await _pumpPage(tester);

      expect(find.byKey(MealPageKeys.switchControl), findsNothing);
      expect(find.byType(EatLabelTable), findsNothing);
    });

    testWidgets('M63: the head of the table carries no second text '
        '"Mit Geplantem" or "Gegessen"', (tester) async {
      await _pumpPage(tester, eaten: eaten, planned: planned);

      for (final word in ['Mit Geplantem', 'Gegessen']) {
        expect(
          find.descendant(
            of: find.byType(EatLabelTable),
            matching: find.text(word),
          ),
          findsNothing,
          reason: 'the switch above the table says "$word"',
        );
      }
    });
  });

  group('M64', () {
    final copy = DiaryMealsSectionKeys.mealCopyButton(MealType.lunch);

    testWidgets('M64: one eaten entry: the copy icon shows', (tester) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
      );

      expect(find.byKey(copy), findsOneWidget);
    });

    testWidgets('M64: only a planned entry: the copy icon shows', (
      tester,
    ) async {
      await _pumpPage(
        tester,
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 100)],
      );

      expect(find.byKey(copy), findsOneWidget);
    });

    testWidgets('M64: nothing eaten, nothing planned: no copy icon', (
      tester,
    ) async {
      await _pumpPage(tester);

      expect(find.byKey(copy), findsNothing);
    });
  });
}
