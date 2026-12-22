// M53 to M57 of lib/features/diary/CRITERIA.md (#1015 step 2, second round,
// 2026-12-22): the view "Balken" as one calm card (mock E). One card for all
// meal times with thin lines between them, an empty meal time as one line,
// images side by side in the order of the rows, the opened meal time with
// "Gegessen", "Geplant" and "Mahlzeit kopieren" in place of the image row,
// and no dashed frame around opened planned rows.
//
// Measured: rectangles, order from top to bottom and from left to right,
// words, tap results. Colours, radius and padding of the card are for the
// phone, except that they match the budget card in structure (a card box).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_copy_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_overdue_plans_hint.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

Rect _rect(WidgetTester tester, Key key) =>
    tester.getRect(find.byKey(key).first);

Finder _in(Key outer, Finder inner) =>
    find.descendant(of: find.byKey(outer), matching: inner);

void main() {
  group('M53', () {
    final eaten = [
      food('l1', 'Nudeln', MealType.lunch, kcal: 300),
      food('d1', 'Brot', MealType.dinner, kcal: 200, hour: 19),
    ];

    testWidgets('M53: all meal times stand inside one card; no card per meal '
        'time', (tester) async {
      final harness = await mealDay(eaten: eaten, view: FoodListView.bars);
      await harness.pumpDiary(tester);

      expect(find.byKey(MealBarKeys.card), findsOneWidget);
      final card = _rect(tester, MealBarKeys.card);
      for (final meal in ['breakfast', 'lunch', 'dinner', 'snack']) {
        final block = find.byKey(MealBarKeys.block(meal));
        if (block.evaluate().isEmpty) continue;
        final rect = tester.getRect(block);
        expect(
          card.contains(rect.topLeft) && card.contains(rect.bottomRight),
          isTrue,
          reason: 'the block of $meal $rect stands inside the card $card',
        );
        expect(
          find.descendant(
            of: find.byKey(MealBarKeys.block(meal)),
            matching: find.byKey(MealBarKeys.card),
          ),
          findsNothing,
          reason: 'no card per meal time',
        );
      }
      expect(blockOrder(tester), [
        'breakfast',
        'lunch',
        'dinner',
        'snack',
      ], reason: 'all four meal times are in the card, empty ones too (M54)');
    });

    testWidgets('M53: a thin line between each meal time and the next; none '
        'above the first, none below the last', (tester) async {
      final harness = await mealDay(eaten: eaten, view: FoodListView.bars);
      await harness.pumpDiary(tester);

      final meals = blockOrder(tester);
      expect(meals.length, greaterThanOrEqualTo(2), reason: 'setup');
      for (var i = 0; i < meals.length; i += 1) {
        final line = find.byKey(MealBarKeys.divider(meals[i]));
        if (i == meals.length - 1) {
          expect(line, findsNothing, reason: 'none below the last meal time');
          continue;
        }
        expect(line, findsOneWidget, reason: 'a line below ${meals[i]}');
        final rect = tester.getRect(line);
        final above = _rect(tester, MealBarKeys.block(meals[i]));
        final below = _rect(tester, MealBarKeys.block(meals[i + 1]));
        expect(rect.height, lessThanOrEqualTo(2), reason: 'a thin line');
        expect(
          rect.center.dy,
          inInclusiveRange(above.bottom - 1, below.top + 1),
          reason: 'the line stands between ${meals[i]} and ${meals[i + 1]}',
        );
      }
      final first = _rect(tester, MealBarKeys.block(meals.first));
      for (final meal in meals) {
        final line = find.byKey(MealBarKeys.divider(meal));
        if (line.evaluate().isEmpty) continue;
        expect(
          tester.getRect(line).center.dy,
          greaterThan(first.top + 1),
          reason: 'none above the first meal time',
        );
      }
    });

    testWidgets('M53: the hint about open plans stands above the card, not '
        'inside it', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: [food('o1', 'Skyr', MealType.lunch, kcal: 90, dayOffset: 1)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      final hint = find.byType(DiaryOverduePlansHint);
      expect(hint, findsOneWidget, reason: 'setup: the hint shows');
      expect(
        find.descendant(
          of: find.byKey(MealBarKeys.card),
          matching: find.byType(DiaryOverduePlansHint),
        ),
        findsNothing,
      );
      expect(
        tester.getRect(hint).bottom,
        lessThanOrEqualTo(_rect(tester, MealBarKeys.card).top + 0.5),
        reason: 'the hint stands above the card',
      );
    });
  });

  group('M54', () {
    Future<DiaryAcceptanceHarness> day(
      WidgetTester tester, {
      List<CalorieEntry> eaten = const [],
      bool pause = false,
      String shares = '20,50,20,10',
      List<CalorieEntry> planned = const [],
    }) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
        pauseToday: pause,
        shares: shares,
      );
      await harness.pumpHome(tester);
      return harness;
    }

    final lunch = [food('l1', 'Nudeln', MealType.lunch, kcal: 300)];

    testWidgets('M54: an empty "Frühstück" with a target is one line: name, '
        'arrow pointing right, "0 / target" on the right', (tester) async {
      // The day goal of the harness is 1.460 kcal; 20 % is 292 (the 677 of
      // the criterion's example needs another goal; the rule is the same).
      await day(tester, eaten: lunch);

      final line = find.byKey(MealBarKeys.emptyLine('breakfast'));
      expect(line, findsOneWidget);
      final rect = tester.getRect(line);
      expect(rect.height, greaterThanOrEqualTo(48), reason: 'at least 48 dp');
      expect(
        _in(MealBarKeys.emptyLine('breakfast'), find.text('Frühstück')),
        findsOneWidget,
      );
      final name = _rect(tester, MealBarKeys.headingName('breakfast'));
      final arrow = _rect(tester, MealBarKeys.headingArrow('breakfast'));
      final number = _rect(tester, MealBarKeys.barNumber('breakfast'));
      expect(arrow.left, greaterThanOrEqualTo(name.right - 2));
      expect(number.left, greaterThan(arrow.right));
      expect(number.right, closeTo(rect.right, 24), reason: 'on the right');
      expect(
        tester
            .widget<Text>(find.byKey(MealBarKeys.barNumber('breakfast')))
            .data!
            .replaceAll(' kcal', '')
            .replaceAll('\u00A0', ' '),
        '0 / 292',
      );
      expect(find.byKey(MealBarKeys.bar('breakfast')), findsNothing);
      expect(find.byKey(MealBarKeys.imageRow('breakfast')), findsNothing);
      expect(find.byKey(MealBarKeys.rowArrow('breakfast')), findsNothing);
    });

    testWidgets('M54: at normal text size the empty line is exactly 48 dp '
        'high between its two dividers; name, arrow and number stand '
        'vertically centred in it', (tester) async {
      await day(
        tester,
        eaten: [
          food('b1', 'Brot', MealType.breakfast, kcal: 100, hour: 8),
          food('d1', 'Suppe', MealType.dinner, kcal: 200, hour: 19),
        ],
      );

      final line = _rect(tester, MealBarKeys.emptyLine('lunch'));
      final above = _rect(tester, MealBarKeys.divider('breakfast'));
      final below = _rect(tester, MealBarKeys.divider('lunch'));
      expect(
        below.top - above.bottom,
        closeTo(48, 0.5),
        reason: 'the room between the dividers $above and $below',
      );
      expect(line.height, closeTo(48, 0.5), reason: 'the line $line');
      for (final (what, key) in [
        ('the name', MealBarKeys.headingName('lunch')),
        ('the arrow', MealBarKeys.headingArrow('lunch')),
        ('the number', MealBarKeys.barNumber('lunch')),
      ]) {
        final rect = _rect(tester, key);
        expect(
          rect.center.dy,
          closeTo((above.bottom + below.top) / 2, 1),
          reason: '$what $rect stands in the middle between the dividers',
        );
      }
    });

    testWidgets('M54: on a pause day (no target) the line says "0", no '
        '"/ …"', (tester) async {
      await day(tester, pause: true);

      final line = find.byKey(MealBarKeys.emptyLine('breakfast'));
      expect(line, findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(MealBarKeys.barNumber('breakfast')))
            .data!
            .replaceAll(' kcal', ''),
        '0',
      );
      expect(find.byKey(MealBarKeys.bar('breakfast')), findsNothing);
    });

    testWidgets('M54: a tap anywhere on the line opens the meal page', (
      tester,
    ) async {
      for (final at in [0.05, 0.5, 0.95]) {
        await day(tester, eaten: lunch);
        final rect = tester.getRect(
          find.byKey(MealBarKeys.emptyLine('breakfast')),
        );
        await tester.tapAt(Offset(rect.left + rect.width * at, rect.center.dy));
        await settle(tester);

        expect(
          find.byKey(MealPageKeys.page),
          findsOneWidget,
          reason: 'a tap at ${(at * 100).round()} % of the line',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('M54: a meal time with 2 planned entries or with 1 eaten '
        'entry is not empty: heading, bar and image row', (tester) async {
      await day(
        tester,
        eaten: [food('b1', 'Ei', MealType.dinner, kcal: 100, hour: 19)],
        planned: [
          food('p1', 'Skyr', MealType.lunch, kcal: 90),
          food('p2', 'Quark', MealType.lunch, kcal: 90),
        ],
      );

      for (final meal in ['lunch', 'dinner']) {
        expect(find.byKey(MealBarKeys.emptyLine(meal)), findsNothing);
        expect(find.byKey(MealBarKeys.heading(meal)), findsOneWidget);
        expect(find.byKey(MealBarKeys.bar(meal)), findsOneWidget);
        expect(find.byKey(MealBarKeys.imageRow(meal)), findsOneWidget);
      }
      expect(find.byKey(MealBarKeys.emptyLine('breakfast')), findsOneWidget);
    });
  });

  group('M55', () {
    testWidgets('M55: "P" for "Pfanni Kartoffeln", then the picture of '
        '"Frische Eier", then that of "Sonnenblumenöl": left to right, whole, '
        'none covering another, in the order of the opened rows', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: [
          food('k1', 'Pfanni Kartoffeln', MealType.lunch, hour: 8),
          food(
            'k2',
            'Frische Eier',
            MealType.lunch,
            hour: 9,
            imageAssetId: 'eier',
          ),
          food(
            'k3',
            'Sonnenblumenöl',
            MealType.lunch,
            hour: 10,
            imageAssetId: 'oel',
          ),
        ],
        view: FoodListView.bars,
      );
      givePictures(harness, ['eier', 'oel']);
      await harness.pumpDiary(tester);

      final ids = ['k1', 'k2', 'k3'];
      final boxes = [
        for (final id in ids) _rect(tester, MealBarKeys.image(id)),
      ];
      for (var i = 0; i < 3; i += 1) {
        expect(boxes[i].width, greaterThan(8), reason: 'image ${ids[i]} whole');
        expect(boxes[i].height, greaterThan(8));
        if (i > 0) {
          expect(
            boxes[i].left,
            greaterThanOrEqualTo(boxes[i - 1].right - 0.5),
            reason: 'image ${ids[i]} stands right of ${ids[i - 1]}, no cover',
          );
        }
      }
      expect(
        _in(MealBarKeys.image('k1'), find.text('P')),
        findsOneWidget,
        reason: 'the letter "P" stands in place of the missing picture',
      );
      expect(
        find.byKey(MealBarKeys.imagePicture('k2')),
        findsOneWidget,
        reason: 'the picture of "Frische Eier"',
      );
      expect(
        find.byKey(MealBarKeys.imagePicture('k3')),
        findsOneWidget,
        reason: 'the picture of "Sonnenblumenöl"',
      );

      await tapImageRow(tester, 'lunch');
      final ys = [
        for (final id in ids)
          tester
              .getRect(find.byKey(DiaryMealsSectionKeys.entryTile(id)).first)
              .top,
      ];
      expect(ys[0], lessThan(ys[1]));
      expect(ys[1], lessThan(ys[2]), reason: 'rows in the order of the images');
    });
  });

  group('M56', () {
    final eaten = [
      for (var i = 1; i <= 3; i += 1)
        food('e$i', 'Gegessen $i', MealType.lunch, kcal: 100, hour: 7 + i),
    ];
    final planned = [
      for (var i = 1; i <= 3; i += 1)
        food('p$i', 'Geplant $i', MealType.lunch, kcal: 100, hour: 12 + i),
    ];

    Finder row(String id) => find.byKey(DiaryMealsSectionKeys.entryTile(id));
    Finder planRow(String id) =>
        find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));

    testWidgets('M56: tap the image row: it is gone; "Gegessen" with the up '
        'arrow, 3 eaten rows, "Geplant" with "Alle essen", 3 planned rows, '
        '"Mahlzeit kopieren" follow from top to bottom', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');

      expect(find.byKey(MealBarKeys.imageRow('lunch')), findsNothing);
      expect(find.byKey(MealPageKeys.page), findsNothing);
      final eatenLine = MealBarKeys.openedEaten('lunch');
      final plannedLine = MealBarKeys.openedPlanned('lunch');
      expect(_in(eatenLine, find.text('Gegessen')), findsOneWidget);
      expect(
        _in(eatenLine, find.byKey(MealBarKeys.upArrow('lunch'))),
        findsOneWidget,
      );
      expect(_in(plannedLine, find.text('Geplant')), findsOneWidget);
      final all = DiaryMealsSectionKeys.planAcceptAllButton(MealType.lunch);
      final copy = DiaryMealsSectionKeys.mealCopyButton(MealType.lunch);
      expect(_in(plannedLine, find.byKey(all)), findsOneWidget);
      expect(_in(all, find.text('Alle essen')), findsOneWidget);
      expect(_in(copy, find.text('Mahlzeit kopieren')), findsOneWidget);

      final tops = <double>[
        _rect(tester, eatenLine).top,
        for (final id in ['e1', 'e2', 'e3']) tester.getRect(row(id).first).top,
        _rect(tester, plannedLine).top,
        for (final id in ['p1', 'p2', 'p3'])
          tester.getRect(planRow(id).first).top,
        _rect(tester, copy).top,
      ];
      for (var i = 1; i < tops.length; i += 1) {
        expect(
          tops[i],
          greaterThan(tops[i - 1]),
          reason: 'line $i stands below line ${i - 1}: $tops',
        );
      }
      final line = _rect(tester, plannedLine);
      expect(
        _rect(tester, all).center.dx,
        greaterThan(line.center.dx),
        reason: '"Alle essen" stands at the right end of its line',
      );
      expect(
        _rect(tester, MealBarKeys.upArrow('lunch')).center.dx,
        greaterThan(_rect(tester, eatenLine).center.dx),
        reason: 'the up arrow stands at the right end of "Gegessen"',
      );
      expect(harness.plans.plans.length, 3);
    });

    testWidgets('M56: a tap on the line "Gegessen" hides the rows and the '
        'image row is back', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');
      expect(row('e1'), findsOneWidget, reason: 'setup');

      await closeOpened(tester, 'lunch');

      expect(row('e1'), findsNothing);
      expect(find.byKey(MealBarKeys.imageRow('lunch')), findsOneWidget);
      expect(find.byKey(MealBarKeys.openedEaten('lunch')), findsNothing);
    });

    testWidgets('M56: only planned entries: the first line is "Geplant" '
        'with "Alle essen" and the up arrow; a tap outside "Alle essen" '
        'closes it', (tester) async {
      final harness = await mealDay(planned: planned, view: FoodListView.bars);
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');

      final line = MealBarKeys.openedPlanned('lunch');
      expect(find.byKey(MealBarKeys.openedEaten('lunch')), findsNothing);
      expect(_in(line, find.text('Geplant')), findsOneWidget);
      expect(
        _in(
          line,
          find.byKey(DiaryMealsSectionKeys.planAcceptAllButton(MealType.lunch)),
        ),
        findsOneWidget,
      );
      expect(
        _in(line, find.byKey(MealBarKeys.upArrow('lunch'))),
        findsOneWidget,
      );

      await closeOpened(tester, 'lunch');

      expect(planRow('p1'), findsNothing);
      expect(find.byKey(MealBarKeys.imageRow('lunch')), findsOneWidget);
      expect(harness.plans.plans.length, 3, reason: 'nothing was eaten');
    });

    testWidgets('M56: only eaten entries: "Gegessen", the rows, "Mahlzeit '
        'kopieren"; no "Geplant", no "Alle essen"', (tester) async {
      final harness = await mealDay(eaten: eaten, view: FoodListView.bars);
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');

      final block = MealBarKeys.block('lunch');
      expect(
        _in(MealBarKeys.openedEaten('lunch'), find.text('Gegessen')),
        findsOneWidget,
      );
      expect(find.byKey(MealBarKeys.openedPlanned('lunch')), findsNothing);
      expect(_in(block, find.text('Geplant')), findsNothing);
      expect(_in(block, find.text('Alle essen')), findsNothing);
      expect(
        find.byKey(DiaryMealsSectionKeys.planAcceptAllButton(MealType.lunch)),
        findsNothing,
      );
      expect(row('e3'), findsOneWidget);
      expect(
        _in(MealBarKeys.block('lunch'), find.text('Mahlzeit kopieren')),
        findsOneWidget,
        reason: 'the copy line shows where it shows in "Liste" today',
      );
    });

    testWidgets('M56: "Alle essen" acts only on its button: a tap on the '
        'line elsewhere eats nothing; the button eats all plans', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');
      final line = _rect(tester, MealBarKeys.openedPlanned('lunch'));

      await tester.tapAt(Offset(line.left + 16, line.center.dy));
      await settle(tester);

      expect(harness.plans.plans.length, 3, reason: 'the line eats nothing');

      await tester.tap(
        find.byKey(DiaryMealsSectionKeys.planAcceptAllButton(MealType.lunch)),
      );
      await settle(tester);

      expect(
        planRow('p1'),
        findsNothing,
        reason: 'the button ate the plans: no planned row is left',
      );
    });

    testWidgets('M56: "Mahlzeit kopieren" does what the copy icon of "Liste" '
        'does', (tester) async {
      Future<bool> sheetAfterCopy(FoodListView view) async {
        final harness = await mealDay(
          eaten: eaten,
          planned: planned,
          view: view,
        );
        await harness.pumpDiary(tester);
        if (view == FoodListView.bars) await tapImageRow(tester, 'lunch');
        final copy = find.byKey(
          DiaryMealsSectionKeys.mealCopyButton(MealType.lunch),
        );
        await tester.ensureVisible(copy);
        await settle(tester);
        await tester.tap(copy);
        await settle(tester);
        final shown = find
            .byKey(DiaryMealCopySheet.confirmKey)
            .evaluate()
            .isNotEmpty;
        await tester.pumpWidget(const SizedBox.shrink());
        return shown;
      }

      expect(await sheetAfterCopy(FoodListView.list), isTrue, reason: 'setup');
      expect(await sheetAfterCopy(FoodListView.bars), isTrue);
    });
  });

  group('M56 with reduced motion', () {
    testWidgets('M56: with "Bewegung reduzieren" opening and closing a meal '
        'time throws nothing and shows the rows at once', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const _ReducedMotion();
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final harness = await mealDay(
        eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 90)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tester.ensureVisible(find.byKey(MealBarKeys.imageRow('lunch')));
      await settle(tester);

      await tester.tap(find.byKey(MealBarKeys.imageRow('lunch')));
      await tester.pump();

      expect(tester.takeException(), isNull, reason: 'opening throws');
      expect(
        find.byKey(MealBarKeys.openedEaten('lunch')),
        findsOneWidget,
        reason: 'the rows show in the first frame',
      );
      expect(find.byKey(MealBarKeys.imageRow('lunch')), findsNothing);

      await tester.tap(find.byKey(MealBarKeys.openedEaten('lunch')));
      await tester.pump();

      expect(tester.takeException(), isNull, reason: 'closing throws');
      expect(
        find.byKey(MealBarKeys.imageRow('lunch')),
        findsOneWidget,
        reason: 'the image row shows in the first frame',
      );
      expect(find.byKey(MealBarKeys.openedEaten('lunch')), findsNothing);
    });
  });

  group('M57', () {
    final planned = [
      food('p1', 'Speisequark Magerstufe', MealType.lunch, kcal: 90),
    ];
    final eaten = [food('e1', 'Nudeln', MealType.lunch, kcal: 300)];

    testWidgets('M57: opened in "Balken" the planned row has no dashed '
        'frame, stays pale with its check button under "Geplant"; the frames '
        'of the image row stay', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      expect(
        find.byKey(MealBarKeys.imageFrame('p1')),
        findsOneWidget,
        reason: 'setup: the frame of the image row',
      );
      await tapImageRow(tester, 'lunch');

      expect(
        find.byKey(DiaryMealsSectionKeys.planFrame('p1')),
        findsNothing,
        reason: 'no dashed frame around the opened planned row',
      );
      expect(
        find.byKey(DiaryMealsSectionKeys.plannedEntryTile('p1')),
        findsOneWidget,
      );
      expect(
        find.byKey(DiaryMealsSectionKeys.planAcceptButton('p1')),
        findsOneWidget,
        reason: 'with its check button',
      );
      final row = _rect(tester, DiaryMealsSectionKeys.plannedEntryTile('p1'));
      expect(
        row.top,
        greaterThan(
          _rect(tester, MealBarKeys.openedPlanned('lunch')).bottom - 1,
        ),
        reason: 'under "Geplant"',
      );

      await closeOpened(tester, 'lunch');
      expect(
        find.byKey(MealBarKeys.imageFrame('p1')),
        findsOneWidget,
        reason: 'the frame of the planned image stays',
      );
    });

    testWidgets('M57: the room under "Geplant" and between planned rows '
        'equals the eaten side, more only where two 48 dp tap areas would '
        'overlap', (tester) async {
      final harness = await mealDay(
        eaten: [
          food('e1', 'Nudeln', MealType.lunch, kcal: 300),
          food('e2', 'Reis', MealType.lunch, kcal: 200),
        ],
        planned: [
          food('p1', 'Speisequark', MealType.lunch, kcal: 90),
          food('p2', 'Joghurt', MealType.lunch, kcal: 80),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tapImageRow(tester, 'lunch');

      final eatenHeader = _rect(tester, MealBarKeys.openedEaten('lunch'));
      final plannedHeader = _rect(tester, MealBarKeys.openedPlanned('lunch'));
      final e1 = _rect(tester, DiaryMealsSectionKeys.entryTile('e1'));
      final e2 = _rect(tester, DiaryMealsSectionKeys.entryTile('e2'));
      final p1 = _rect(tester, DiaryMealsSectionKeys.plannedEntryTile('p1'));
      final p2 = _rect(tester, DiaryMealsSectionKeys.plannedEntryTile('p2'));
      final tap1 = _rect(tester, DiaryMealsSectionKeys.planAcceptButton('p1'));
      final tap2 = _rect(tester, DiaryMealsSectionKeys.planAcceptButton('p2'));

      final eatenFirst = e1.top - eatenHeader.bottom;
      final plannedFirst = p1.top - plannedHeader.bottom;
      expect(
        plannedFirst <= eatenFirst + 1 || tap1.top - plannedHeader.bottom <= 1,
        isTrue,
        reason:
            'under "Geplant" stand $plannedFirst dp, under "Gegessen" '
            '$eatenFirst dp',
      );
      expect(
        tap1.top,
        greaterThanOrEqualTo(plannedHeader.bottom - 0.5),
        reason: 'the tap area does not reach into the line "Geplant"',
      );
      final eatenBetween = e2.top - e1.bottom;
      final plannedBetween = p2.top - p1.bottom;
      expect(
        tap2.top,
        greaterThanOrEqualTo(tap1.bottom - 0.5),
        reason: 'two tap areas do not overlap',
      );
      expect(
        plannedBetween <= eatenBetween + 1 || tap2.top - tap1.bottom <= 1,
        isTrue,
        reason:
            'between planned rows stand $plannedBetween dp, between eaten '
            'rows $eatenBetween dp, tap areas $tap1 and $tap2',
      );
    });

    testWidgets('M57: in "Liste" the planned row keeps its dashed frame', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.list,
      );
      await harness.pumpDiary(tester);

      expect(find.byKey(DiaryMealsSectionKeys.planFrame('p1')), findsOneWidget);
    });
  });
}

class _ReducedMotion extends FakeAccessibilityFeatures {
  const new();

  @override
  bool get disableAnimations => true;
}
