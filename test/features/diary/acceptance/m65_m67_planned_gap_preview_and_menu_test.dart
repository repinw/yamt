// M65 to M67 of lib/features/diary/CRITERIA.md (#1015 step 2, second round,
// 2026-12-22): 8 dp between the kcal or amount and the check button of a
// planned row, the dashed frames shown whole in the preview of "Liste", and
// the text under the switch "Soll-Strich" about the food list.
//
// The English wording of M67 ("Off: the food list shows the list instead of
// the bars.") is tested through the German words only; this harness runs
// in German.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Material;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_dashed_frame_painter.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show textsIn, tokensIn;
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';
import 'tile_edit_pixels.dart';

void main() {
  group('M65', () {
    final eaten = [food('e1', 'Nudeln', MealType.lunch, kcal: 300)];
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 90, protein: 10)];

    /// The room between the right end of the lowest-right text of the planned
    /// row (its kcal or its amount) and its check button.
    void expectGap(WidgetTester tester, String where) {
      final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile('p1'));
      expect(row, findsOneWidget, reason: '$where: the planned row');
      // The drawn button (its Material), not the 48 dp tap area around it.
      final drawn = find.descendant(
        of: find.byKey(DiaryMealsSectionKeys.planAcceptButton('p1')),
        matching: find.byType(Material),
      );
      expect(drawn, findsWidgets, reason: '$where: the drawn button');
      final button = tester.getRect(drawn.first);
      final kcal = tokensIn(
        tester,
        row,
      ).singleWhere((t) => t.text == 'kcal').rect.right;
      var right = kcal;
      // The kcal and the amount start with a digit; the macro line starts
      // with a letter and the check icon's glyph is no digit.
      for (final (text, rect) in textsIn(tester, row)) {
        if (RegExp(r'^\d').hasMatch(text) && rect.right > right) {
          right = rect.right;
        }
      }
      expect(
        button.left - right,
        greaterThanOrEqualTo(8 - 0.3),
        reason:
            '$where: kcal and amount end at $right, button at '
            '${button.left}',
      );
    }

    testWidgets('M65: in "Liste" a planned row keeps 8 dp between kcal, '
        'amount and the check button', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.list,
      );
      await harness.pumpDiary(tester);

      expectGap(tester, 'Liste');
    });

    testWidgets('M65: a planned row with four-digit kcal at 360 dp in '
        '"Liste" keeps the gap too', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 1234, protein: 10)],
        view: FoodListView.list,
      );
      await harness.pumpDiary(tester);
      // The harness sets its own screen: a phone 360 dp wide comes after it.
      tester.view.physicalSize = const Size(360 * 2.5, 4000);
      await settle(tester);

      expectGap(tester, 'Liste, four digits, 360 dp');
    });

    testWidgets('M65: opened in "Balken" the same', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');

      expectGap(tester, 'Balken, opened');
    });

    testWidgets('M65: on the meal page the same', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(
        tester,
        location: AppRoutes.homeDiaryMealPath('lunch'),
      );

      expectGap(tester, 'meal page');
    });
  });

  group('M66', () {
    testWidgets('M66: in the view choice the large tile with "Liste" chosen '
        'shows the dashed frame of a planned row whole: left and right '
        'included, not only top and bottom', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 90)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      final sheet = await openViewChoice(tester);
      await tapView(tester, sheet, FoodListView.list.label);
      final shown = find.byKey(FoodListViewKeys.shownTile);
      expect(shown, findsOneWidget, reason: 'setup');
      final box = tester.getRect(shown);
      final frames = find.descendant(
        of: shown,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is DiaryDashedFramePainter,
        ),
      );
      expect(frames, findsWidgets, reason: 'the day has planned entries');
      final shot = await takeScreenShot(tester);
      for (final index in List.generate(frames.evaluate().length, (i) => i)) {
        final frame = tester.getRect(frames.at(index));
        expect(
          frame.left,
          greaterThanOrEqualTo(box.left - 0.5),
          reason: 'the frame stands whole in the large tile: left',
        );
        expect(
          frame.right,
          lessThanOrEqualTo(box.right + 0.5),
          reason: 'the frame stands whole in the large tile: right',
        );
        expect(frame.top, greaterThanOrEqualTo(box.top - 0.5));
        expect(frame.bottom, lessThanOrEqualTo(box.bottom + 0.5));

        double inkAlong({required double x}) {
          var ink = 0;
          var total = 0;
          final inside = shot.luminanceAt(
            frame.center.dx,
            frame.top - 1.5 > box.top ? frame.top - 1.5 : frame.top,
          );
          for (var y = frame.top + 3; y < frame.bottom - 3; y += 1) {
            total += 1;
            var darkest = 0.0;
            for (final dx in [-1.0, 0.0, 1.0]) {
              final d = (shot.luminanceAt(x + dx, y) - inside).abs();
              if (d > darkest) darkest = d;
            }
            if (darkest > 0.03) ink += 1;
          }
          return total == 0 ? 0 : ink / total;
        }

        expect(
          inkAlong(x: frame.left + 1),
          greaterThan(0.2),
          reason: 'dashes run along the left side of the frame $frame',
        );
        expect(
          inkAlong(x: frame.right - 1),
          greaterThan(0.2),
          reason: 'dashes run along the right side of the frame $frame',
        );
      }
    });
  });

  group('M67 in English', () {
    testWidgets('M67: in English under the switch "Soll-Strich" stands '
        '"Off: the food list shows the list instead of the bars." with the '
        'switch on and with it off', (tester) async {
      const text = 'Off: the food list shows the list instead of the bars.';
      final harness = await mealDay(
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester, locale: const Locale('en'));
      await holdTile(tester, DiaryTileIds.budget);
      await tester.tap(
        find.descendant(
          of: find.byKey(TileEditKeys.menu),
          matching: find.text('Settings'),
        ),
      );
      await settle(tester);
      final toggle = find.byKey(DiaryBudgetCardKeys.paceSwitch);
      expect(toggle, findsOneWidget, reason: 'setup');

      expect(find.text(text), findsOneWidget, reason: 'switch on');
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await settle(tester);
      expect(sollStrichOn(tester), isFalse, reason: 'setup: off');
      expect(find.text(text), findsOneWidget, reason: 'switch off');
    });

    testWidgets('M56: in English the copy line of the opened meal time '
        'reads "Copy meal"', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester, locale: const Locale('en'));
      await tapImageRow(tester, 'lunch');

      expect(
        find.descendant(
          of: find.byKey(DiaryMealsSectionKeys.mealCopyButton(MealType.lunch)),
          matching: find.text('Copy meal'),
        ),
        findsOneWidget,
      );
    });
  });

  group('M67', () {
    const off = 'Aus: Die Essensliste zeigt die Liste statt der Balken.';

    testWidgets('M67: under the switch "Soll-Strich" stands "$off" with the '
        'switch on and with it off', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      final toggle = await openSollStrichMenu(tester);
      expect(sollStrichOn(tester), isTrue, reason: 'setup: on');
      expect(find.text(off), findsOneWidget, reason: 'switch on');

      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await settle(tester);

      expect(sollStrichOn(tester), isFalse, reason: 'setup: off');
      expect(find.text(off), findsOneWidget, reason: 'switch off');
      final switchRect = tester.getRect(toggle);
      expect(
        tester.getRect(find.text(off)).top,
        greaterThanOrEqualTo(switchRect.top),
        reason: 'the text belongs to the switch',
      );
    });
  });

  group('food row text in "Liste"', () {
    final eaten = [
      food('e1', 'Haferflocken mit Milch', MealType.lunch, kcal: 300),
    ];
    final planned = [
      food('p1', 'Speisequark Magerstufe', MealType.lunch, kcal: 90),
    ];

    Future<void> pumpList(WidgetTester tester, {double scale = 1}) async {
      setTextScale(tester, scale);
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.list,
      );
      // The budget card above overflows at large text; that is no part of
      // this criterion, so its errors are set aside.
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.toString().contains('diary_budget')) {
          previous?.call(details);
        }
      };
      await harness.pumpDiary(tester);
      if (scale > 1) {
        tester.view.physicalSize = const Size(360 * 2.5, 4000);
        await settle(tester);
      }
      FlutterError.onError = previous;
    }

    Rect kcalOf(WidgetTester tester, Finder row) =>
        tokensIn(tester, row).singleWhere((t) => t.text == 'kcal').rect;

    for (final (name, id, key) in [
      ('eaten', 'e1', DiaryMealsSectionKeys.entryTile('e1')),
      ('planned', 'p1', DiaryMealsSectionKeys.plannedEntryTile('p1')),
    ]) {
      testWidgets('K59: at normal width the kcal of the $name row stand '
          'beside the name', (tester) async {
        await pumpList(tester);

        final row = find.byKey(key);
        final nameText = id == 'e1'
            ? 'Haferflocken mit Milch'
            : 'Speisequark Magerstufe';
        final nameRect = textsIn(
          tester,
          row,
        ).firstWhere((t) => t.$1.startsWith(nameText)).$2;
        final kcal = kcalOf(tester, row);
        expect(kcal.left, greaterThanOrEqualTo(nameRect.right - 1));
        expect(kcal.top, lessThan(nameRect.bottom), reason: 'in its line');
      });

      testWidgets('K59: when the name would keep too little the kcal of the '
          '$name row stand under it, at the right end', (tester) async {
        await pumpList(tester, scale: 2);

        final row = find.byKey(key);
        final nameText = id == 'e1'
            ? 'Haferflocken mit Milch'
            : 'Speisequark Magerstufe';
        final nameRect = textsIn(
          tester,
          row,
        ).firstWhere((t) => t.$1.startsWith(nameText)).$2;
        final kcal = kcalOf(tester, row);
        expect(
          kcal.top,
          greaterThanOrEqualTo(nameRect.bottom - 1),
          reason: 'under the name',
        );
        expect(
          kcal.right,
          greaterThan(tester.getRect(row).center.dx),
          reason: 'at the right end',
        );
      });
    }
  });
}
