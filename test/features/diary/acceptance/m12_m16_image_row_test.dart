// M12 to M16 of lib/features/diary/CRITERIA.md (#1015 step 2): the image row
// of a meal block, planned entries in it, the two tap areas and the opened
// rows. M15 (the pale image row) is retired (2026-12-22); how the opened
// meal time looks is M56 in m53_m57_calm_bars_test.dart.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BottomSheet;
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../../helpers/kcal_bar_handles.dart';
import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show textsIn;
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const _snack = 'snack';

/// The image boxes of the meal time [meal] (not its frames, "+N" or arrow).
Finder _imagesOf(String meal) => find.descendant(
  of: find.byKey(MealBarKeys.imageRow(meal)),
  matching: find.byWidgetPredicate((widget) {
    final key = widget.key;
    if (key is! ValueKey<String>) return false;
    final value = key.value;
    return value.startsWith('diary-meal-image-') &&
        !value.startsWith('diary-meal-image-row-') &&
        !value.startsWith('diary-meal-image-more-') &&
        !value.startsWith('diary-meal-image-frame-');
  }),
);

Finder get _frames => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> &&
      key.value.startsWith('diary-meal-image-frame-');
});

int _count(Finder finder) => finder.evaluate().length;

Finder _entryRow(String id) => find.byKey(DiaryMealsSectionKeys.entryTile(id));

void main() {
  group('M12', () {
    testWidgets('M12: 30 entries: as many images as fit, then "+N" for the '
        'rest, none cut off', (tester) async {
      final entries = [
        for (var i = 0; i < 30; i += 1)
          food('s$i', 'Essen $i', MealType.snack, kcal: 5, hour: 22),
      ];
      final harness = await mealDay(eaten: entries, view: FoodListView.bars);
      await harness.pumpDiary(tester);

      final shown = _count(_imagesOf(_snack));
      final more = find.byKey(MealBarKeys.imageMore(_snack));
      expect(more, findsOneWidget);
      final hidden = int.parse(
        tester.widget<Text>(more).data!.replaceAll(RegExp('[^0-9]'), ''),
      );
      expect(shown, greaterThan(0));
      expect(shown + hidden, 30, reason: 'every row is an image or in "+N"');
      final row = tester.getRect(find.byKey(MealBarKeys.imageRow(_snack)));
      final arrow = tester.getRect(find.byKey(MealBarKeys.rowArrow(_snack)));
      final moreRect = tester.getRect(more);
      expect(moreRect.right, lessThanOrEqualTo(arrow.left + 0.5));
      Rect? last;
      for (var i = 0; i < _count(_imagesOf(_snack)); i += 1) {
        final rect = tester.getRect(_imagesOf(_snack).at(i));
        expect(rect.left, greaterThanOrEqualTo(row.left - 0.5));
        expect(rect.right, lessThanOrEqualTo(moreRect.left + 0.5));
        if (last == null || rect.right > last.right) last = rect;
      }
      final free = moreRect.left - last!.right;
      expect(
        free,
        lessThan(last.width * 2),
        reason: 'one more image would not fit before "+N"',
      );
    });

    testWidgets('M12: 3 entries: all 3 images and no "+N"', (tester) async {
      final entries = [
        for (var i = 0; i < 3; i += 1)
          food('s$i', 'Essen $i', MealType.snack, kcal: 5, hour: 22),
      ];
      final harness = await mealDay(eaten: entries, view: FoodListView.bars);
      await harness.pumpDiary(tester);

      expect(_count(_imagesOf(_snack)), 3);
      expect(find.byKey(MealBarKeys.imageMore(_snack)), findsNothing);
    });

    testWidgets('M12: a merged row is one image and counts once in "+N"', (
      tester,
    ) async {
      final entries = [
        for (var i = 0; i < 40; i += 1)
          food('s$i', 'Essen $i', MealType.snack, kcal: 5, hour: 22),
        food('twin', 'Essen 0', MealType.snack, kcal: 5, hour: 22),
      ];
      final harness = await mealDay(eaten: entries, view: FoodListView.bars);
      await harness.pumpDiary(tester);

      final shown = _count(_imagesOf(_snack));
      expect(find.byKey(MealBarKeys.imageMore(_snack)), findsOneWidget);
      final hidden = int.parse(
        tester
            .widget<Text>(find.byKey(MealBarKeys.imageMore(_snack)))
            .data!
            .replaceAll(RegExp('[^0-9]'), ''),
      );
      expect(shown + hidden, 40, reason: '41 entries, 40 rows');
    });
  });

  group('M13', () {
    final eaten = [
      food('a1', 'Putenbrust', MealType.dinner, kcal: 200, hour: 19),
    ];
    final planned = [food('p1', 'Skyr', MealType.dinner, kcal: 100, hour: 19)];

    for (final afterPlanOn in [true, false]) {
      testWidgets('M13: Putenbrust and the planned Skyr both show; only '
          'Skyr has a dashed frame ("Nach Plan" ${afterPlanOn ? 'on' : 'off'}'
          ')', (tester) async {
        final harness = await mealDay(
          eaten: eaten,
          planned: planned,
          view: FoodListView.bars,
        );
        await harness.pumpDiary(tester);
        if (!afterPlanOn) await turnAfterPlanOff(tester);

        expect(find.byKey(MealBarKeys.image('a1')), findsOneWidget);
        expect(find.byKey(MealBarKeys.image('p1')), findsOneWidget);
        expect(find.byKey(MealBarKeys.imageFrame('p1')), findsOneWidget);
        expect(find.byKey(MealBarKeys.imageFrame('a1')), findsNothing);
      });
    }

    testWidgets('M13: ticking off Skyr keeps its image, without the '
        'dashed frame', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'dinner');

      await tester.tap(
        find.byKey(DiaryMealsSectionKeys.planAcceptButton('p1')),
      );
      await settle(tester);
      await closeOpened(tester, 'dinner');

      expect(_imagesOf('dinner'), findsWidgets);
      expect(_count(_frames), 0);
    });
  });

  group('M14', () {
    final lunch = [
      food('l1', 'Nudeln', MealType.lunch, kcal: 100),
      food('l2', 'Reis', MealType.lunch, kcal: 100),
      food('l3', 'Soße', MealType.lunch, kcal: 100),
    ];

    for (final part in ['heading', 'bar']) {
      testWidgets('M14: a tap on the $part opens the meal page of '
          '"Mittagessen"', (tester) async {
        final harness = await mealDay(eaten: lunch, view: FoodListView.bars);
        await harness.pumpHome(tester);

        await tester.tap(
          find.byKey(
            part == 'heading'
                ? MealBarKeys.heading('lunch')
                : MealBarKeys.bar('lunch'),
          ),
        );
        await settle(tester);

        expect(find.byKey(MealPageKeys.page), findsOneWidget);
      });
    }

    testWidgets('M14: a tap on the image row opens the 3 entries in place of '
        'the image row; the line "Gegessen" closes it again (M56)', (
      tester,
    ) async {
      final harness = await mealDay(eaten: lunch, view: FoodListView.bars);
      await harness.pumpHome(tester);
      expect(_entryRow('l1'), findsNothing);
      expect(
        keyedArrowPointsDown(tester, MealBarKeys.rowArrow('lunch')),
        isTrue,
      );

      await tapImageRow(tester, 'lunch');

      expect(find.byKey(MealPageKeys.page), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      for (final id in ['l1', 'l2', 'l3']) {
        expect(_entryRow(id), findsOneWidget, reason: 'the entry $id');
      }
      expect(
        find.byKey(MealBarKeys.imageRow('lunch')),
        findsNothing,
        reason: 'the rows replace the image row',
      );
      expect(find.byKey(MealBarKeys.rowArrow('lunch')), findsNothing);
      expect(find.byKey(MealBarKeys.upArrow('lunch')), findsOneWidget);
      expect(
        keyedArrowPointsDown(tester, MealBarKeys.upArrow('lunch')),
        isFalse,
        reason: 'the arrow of the first line points up',
      );
      expect(arrowPointsRightOf(tester, 'lunch'), isTrue);

      await closeOpened(tester, 'lunch');

      expect(_entryRow('l1'), findsNothing);
      expect(find.byKey(MealBarKeys.imageRow('lunch')), findsOneWidget);
      expect(
        keyedArrowPointsDown(tester, MealBarKeys.rowArrow('lunch')),
        isTrue,
      );
      expect(find.byKey(MealBarKeys.upArrow('lunch')), findsNothing);
    });

    testWidgets('M14: several meal times can be open at once', (tester) async {
      final harness = await mealDay(
        eaten: [
          ...lunch,
          food('d1', 'Suppe', MealType.dinner, kcal: 100, hour: 19),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      await tapImageRow(tester, 'lunch');
      await tapImageRow(tester, 'dinner');

      expect(_entryRow('l1'), findsOneWidget);
      expect(_entryRow('d1'), findsOneWidget);
    });

    for (final (part, key) in [
      ('heading', MealBarKeys.heading('lunch')),
      ('bar', MealBarKeys.bar('lunch')),
      ('image row', MealBarKeys.imageRow('lunch')),
    ]) {
      testWidgets('M14: in edit mode a tap on the $part only selects the '
          'tile', (tester) async {
        final harness = await mealDay(eaten: lunch, view: FoodListView.bars);
        await harness.pumpHome(tester);
        await holdTile(tester, DiaryTileIds.week);

        await tester.ensureVisible(find.byKey(key));
        await settle(tester);
        await tester.tap(find.byKey(key));
        await settle(tester);

        expect(find.byKey(MealPageKeys.page), findsNothing);
        expect(
          _entryRow('l1'),
          findsNothing,
          reason: 'nothing opened in place',
        );
        expect(
          menuTitled(tester, 'Essensliste'),
          isTrue,
          reason: 'the tile is selected and its menu opens (D12)',
        );
      });
    }
  });

  group('M16', () {
    final eaten = [
      food(
        'a1',
        'Putenbrust',
        MealType.dinner,
        kcal: 200,
        protein: 30,
        hour: 19,
      ),
      food(
        'm1',
        'Haferflocken',
        MealType.dinner,
        kcal: 100,
        carbs: 20,
        hour: 19,
      ),
      food(
        'm2',
        'Haferflocken',
        MealType.dinner,
        kcal: 100,
        carbs: 20,
        hour: 19,
      ),
    ];
    final planned = [
      food('p1', 'Skyr', MealType.dinner, kcal: 100, protein: 10, hour: 19),
      food('p2', 'Quark', MealType.dinner, kcal: 100, protein: 12, hour: 19),
    ];

    Future<Map<String, List<String>>> rowTexts(
      WidgetTester tester,
      FoodListView view,
    ) async {
      final harness = await mealDay(eaten: eaten, planned: planned, view: view);
      await harness.pumpDiary(tester);
      if (view == FoodListView.bars) await tapImageRow(tester, 'dinner');
      Finder row(String id) => id.startsWith('p')
          ? find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id))
          : _entryRow(id);
      final result = {
        for (final id in ['a1', 'm1', 'p1'])
          id: [for (final (text, _) in textsIn(tester, row(id).first)) text],
      };
      await tester.pumpWidget(const SizedBox.shrink());
      return result;
    }

    testWidgets('M16: the opened rows read like the rows of "Liste"', (
      tester,
    ) async {
      final inList = await rowTexts(tester, FoodListView.list);
      final inBars = await rowTexts(tester, FoodListView.bars);

      expect(inList['m1'], contains('2'), reason: 'the setup: a merged row');
      expect(inBars, inList);
    });

    testWidgets('M16: a tap on a merged row opens its entries as in '
        '"Liste"', (tester) async {
      Future<int> rowsAfterTap(FoodListView view) async {
        final harness = await mealDay(
          eaten: eaten,
          planned: planned,
          view: view,
        );
        await harness.pumpDiary(tester);
        if (view == FoodListView.bars) await tapImageRow(tester, 'dinner');
        await tester.tap(_entryRow('m1').first);
        await settle(tester);
        final count = _count(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'diary-meal-entry-',
                ),
          ),
        );
        await tester.pumpWidget(const SizedBox.shrink());
        return count;
      }

      final inList = await rowsAfterTap(FoodListView.list);
      final inBars = await rowsAfterTap(FoodListView.bars);

      expect(inList, greaterThan(2), reason: 'the setup: the row opened');
      expect(inBars, inList);
    });

    testWidgets('M16: copying the meal time and eating all its plans are '
        'reachable on the opened meal time, with words (M56)', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'dinner');

      for (final (key, words) in [
        (
          DiaryMealsSectionKeys.mealCopyButton(MealType.dinner),
          'Mahlzeit kopieren',
        ),
        (
          DiaryMealsSectionKeys.planAcceptAllButton(MealType.dinner),
          'Alle essen',
        ),
      ]) {
        expect(find.byKey(key).hitTestable(), findsOneWidget, reason: '$key');
        expect(
          find.descendant(of: find.byKey(key), matching: find.text(words)),
          findsOneWidget,
          reason: 'the words "$words", not an icon alone',
        );
      }
    });
  });

  testWidgets('K155: the images under the bar of a meal time have no kcal '
      'bar, eaten and planned', (tester) async {
    final harness = await mealDay(
      eaten: [food('a1', 'Putenbrust', MealType.dinner, kcal: 200, hour: 19)],
      planned: [food('p1', 'Skyr', MealType.dinner, kcal: 100, hour: 19)],
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);

    expect(_imagesOf('dinner'), findsWidgets);
    expect(
      kcalBarsIn(find.byKey(MealBarKeys.imageRow('dinner'))),
      findsNothing,
    );
  });
}

/// Whether the arrow after the name of [meal] points right.
bool arrowPointsRightOf(WidgetTester tester, String meal) =>
    tester
        .renderObject(find.byKey(MealBarKeys.headingArrow(meal)).first)
        .getTransformTo(null)
        .entry(0, 0) >
    0;
