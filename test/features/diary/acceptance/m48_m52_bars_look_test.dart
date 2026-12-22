// M48 to M52 of lib/features/diary/CRITERIA.md (#1015 step 2): the look of the
// view "Balken" that the phone prototype had and the user accepted: planned
// images in the dashed frame, the air after unfolding, the shape of the bar's
// parts, the bold meal name, the bold chosen view.
//
// Not tested here (phone only): how pale a planned image is, the size of the
// round end and of the gap, whether the weights look alike.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_home_shell_top_chrome.dart';

import '../../home/acceptance/bar_geometry.dart' show barTop;
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

Rect _rect(WidgetTester tester, Key key) =>
    tester.getRect(find.byKey(key).first);

Color _rgb(Color color) => Color.fromARGB(
  255,
  (color.r * 255).round(),
  (color.g * 255).round(),
  (color.b * 255).round(),
);

void main() {
  group('M48', () {
    final planned = [
      food(
        'p1',
        'Skyr',
        MealType.dinner,
        kcal: 100,
        hour: 19,
        imageAssetId: 'skyr-picture',
      ),
      food('p2', 'Quark', MealType.dinner, kcal: 100, hour: 19),
    ];

    Future<void> pump(WidgetTester tester) async {
      final harness = await mealDay(planned: planned, view: FoodListView.bars);
      givePictures(harness, ['skyr-picture']);
      await harness.pumpHome(tester);
    }

    testWidgets('M48: the picture of a planned food stands smaller inside '
        'its dashed frame and is slightly pale', (tester) async {
      await pump(tester);

      final frame = _rect(tester, MealBarKeys.imageFrame('p1'));
      final picture = _rect(tester, MealBarKeys.imagePicture('p1'));
      expect(frame.width, closeTo(32, 1.5));
      expect(picture.width, closeTo(24, 1.5));
      expect(picture.height, closeTo(24, 1.5));
      expect(picture.center.dx, closeTo(frame.center.dx, 1.5));
      expect(picture.center.dy, closeTo(frame.center.dy, 1.5));
      final pale = [
        for (final element
            in find
                .ancestor(
                  of: find.byKey(MealBarKeys.imagePicture('p1')),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is Opacity ||
                        widget is FadeTransition ||
                        widget is AnimatedOpacity,
                  ),
                )
                .evaluate())
          switch (element.widget) {
            final Opacity w => w.opacity,
            final AnimatedOpacity w => w.opacity,
            final FadeTransition w => w.opacity.value,
            _ => 1.0,
          },
      ];
      expect(
        pale.any((opacity) => opacity < 1),
        isTrue,
        reason:
            'an Opacity, AnimatedOpacity or FadeTransition below 1 '
            'around the picture',
      );
    });

    testWidgets('M48: a planned food without a picture shows its first '
        'letter in the plan colour, no grey placeholder', (tester) async {
      await pump(tester);

      final letter = find.byKey(MealBarKeys.imageLetter('p2'));
      expect(letter, findsOneWidget);
      expect(
        find.descendant(of: letter, matching: find.text('Q')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(MealBarKeys.imageFrame('p2')),
          matching: find.byKey(MealBarKeys.imageLetter('p2')),
        ),
        findsOneWidget,
        reason: 'the letter stands inside the dashed frame',
      );
      expect(find.byKey(MealBarKeys.imagePicture('p2')), findsNothing);
      final planColour = fillColorOf(
        tester,
        find.byKey(MealBarKeys.barPlanned('dinner')),
      );
      final paragraph = tester.widget<RichText>(
        find.descendant(
          of: letter,
          matching: find.byType(RichText),
          matchRoot: true,
        ),
      );
      expect(planColour, isNotNull, reason: 'setup: the planned part');
      expect(_rgb(paragraph.text.style!.color!), _rgb(planColour!));
    });
  });

  group('M48 letter and failed pictures', () {
    Future<void> pumpPlan(
      WidgetTester tester,
      CalorieEntry plan, {
      Iterable<String> pictures = const [],
    }) async {
      final harness = await mealDay(planned: [plan], view: FoodListView.bars);
      givePictures(harness, pictures);
      await harness.pumpHome(tester);
    }

    String letterOf(WidgetTester tester, String id) {
      final letter = find.byKey(MealBarKeys.imageLetter(id));
      expect(letter, findsOneWidget, reason: 'a letter for $id');
      return tester
          .widget<Text>(
            find.descendant(
              of: letter,
              matching: find.byType(Text),
              matchRoot: true,
            ),
          )
          .data!;
    }

    void expectNoGreyPlaceholder(WidgetTester tester, String id) {
      expect(
        find.descendant(
          of: find.byKey(MealBarKeys.imageFrame(id)),
          matching: find.byType(AppImagePlaceholder),
        ),
        findsNothing,
        reason: 'no grey placeholder in the frame of a plan',
      );
    }

    testWidgets('M48: the letter is the capital first letter ("skyr" → "S")', (
      tester,
    ) async {
      await pumpPlan(
        tester,
        food('p1', 'skyr', MealType.dinner, kcal: 100, hour: 19),
      );

      expect(letterOf(tester, 'p1'), 'S');
    });

    testWidgets('M48: a name that starts with a space gives the letter the '
        'app gives it ("  quark" → "Q")', (tester) async {
      await pumpPlan(
        tester,
        food('p1', '  quark', MealType.dinner, kcal: 100, hour: 19),
      );

      expect(letterOf(tester, 'p1'), initialOf('  quark'));
      expect(letterOf(tester, 'p1'), 'Q');
    });

    testWidgets('M48: a picture that is stored on another phone (an asset id '
        'without bytes here) shows the letter, not a grey placeholder', (
      tester,
    ) async {
      await pumpPlan(
        tester,
        food(
          'p1',
          'skyr',
          MealType.dinner,
          kcal: 100,
          hour: 19,
          imageAssetId: 'only-on-another-phone',
        ),
      );

      expect(letterOf(tester, 'p1'), 'S');
      expectNoGreyPlaceholder(tester, 'p1');
    });

    testWidgets('M48: a picture that fails to load shows the letter, not '
        'a grey placeholder', (tester) async {
      await pumpPlan(
        tester,
        food(
          'p1',
          'skyr',
          MealType.dinner,
          kcal: 100,
          hour: 19,
          // A real download cannot run in a widget test: the cache manager
          // needs the sqflite plugin and starts a timer. An address that
          // cannot load takes the same way through the error builder.
          imageUrl: ' ',
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);

      expect(letterOf(tester, 'p1'), 'S');
      expect(find.byKey(MealBarKeys.imagePicture('p1')), findsNothing);
      expectNoGreyPlaceholder(tester, 'p1');
    });
  });

  group('M49', () {
    /// A small phone, 420 x 800 dp, so that the diary scrolls.
    Future<void> pumpSmall(
      WidgetTester tester, {
      int lunchEntries = 3,
      int snackEntries = 3,
    }) async {
      final harness = await mealDay(
        eaten: [
          for (var i = 0; i < lunchEntries; i += 1)
            food('l$i', 'Mittag $i', MealType.lunch, kcal: 50),
          for (var i = 0; i < snackEntries; i += 1)
            food('s$i', 'Snack $i', MealType.snack, kcal: 20, hour: 22),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      tester.view.physicalSize = const Size(1050, 2000);
      await settle(tester);
    }

    ScrollPosition page(WidgetTester tester) {
      ScrollPosition? longest;
      for (final state in tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      )) {
        final position = state.position;
        if (position.axis == Axis.vertical &&
            (longest == null ||
                position.maxScrollExtent > longest.maxScrollExtent)) {
          longest = position;
        }
      }
      return longest!;
    }

    Future<void> jumpTo(WidgetTester tester, double pixels) async {
      final position = page(tester);
      position.jumpTo(
        pixels.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
      await settle(tester);
    }

    Future<void> placeBlockTop(
      WidgetTester tester,
      String meal,
      double y,
    ) async {
      final top = tester.getTopLeft(find.byKey(MealBarKeys.block(meal))).dy;
      await jumpTo(tester, page(tester).pixels + (top - y));
    }

    double visibleTop(WidgetTester tester) {
      final chrome = find.byType(DiaryHomeShellTopChrome);
      return chrome.evaluate().isEmpty
          ? 0
          : tester.getRect(chrome.first).bottom;
    }

    /// The last line of the opened meal time: the lower of its last entry
    /// row and "Mahlzeit kopieren" (M56).
    double lastRowBottom(WidgetTester tester, String prefix, int count) {
      final meal = prefix == 'l' ? 'lunch' : 'snack';
      return openedBottom(tester, meal, [
        for (var i = 0; i < count; i += 1) '$prefix$i',
      ]);
    }

    testWidgets('M49: an open meal time that is not the last one keeps the '
        'room of M18 below its last row after the scroll', (tester) async {
      await pumpSmall(tester);
      await jumpTo(tester, 100000);
      await tapImageRow(tester, 'snack');
      final room = barTop(tester) - lastRowBottom(tester, 's', 3);
      await tester.pumpWidget(const SizedBox.shrink());

      await pumpSmall(tester);
      await placeBlockTop(tester, 'lunch', barTop(tester) - 110);
      await tapImageRow(tester, 'lunch');

      final gap = barTop(tester) - lastRowBottom(tester, 'l', 3);
      expect(room, greaterThan(0), reason: 'setup: the room of M18');
      expect(
        gap,
        greaterThanOrEqualTo(room - 1),
        reason: 'not flush on the bar, also for a meal time that is not last',
      );
    });

    testWidgets('M49: an open meal time taller than the visible part scrolls '
        'until its heading stands about 12 dp below the top', (tester) async {
      await pumpSmall(tester, lunchEntries: 25);
      final top = visibleTop(tester);
      await placeBlockTop(tester, 'lunch', top + 150);

      await tapImageRow(tester, 'lunch');

      final heading = _rect(tester, MealBarKeys.heading('lunch')).top;
      expect(heading, closeTo(top + 12, 4), reason: 'a little air at the top');
    });
  });

  group('M50', () {
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 200)];

    Future<void> pump(
      WidgetTester tester, {
      required double eaten,
      List<CalorieEntry> plans = const [],
    }) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: eaten)],
        planned: plans,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
    }

    bool roundedRight(WidgetTester tester, Key key) {
      final scope = find.byKey(key);
      for (final element
          in find
              .descendant(
                of: scope,
                matching: find.byWidgetPredicate(
                  (widget) => widget is DecoratedBox || widget is ClipRRect,
                ),
                matchRoot: true,
              )
              .evaluate()) {
        final widget = element.widget;
        BorderRadiusGeometry? radius;
        if (widget is DecoratedBox) {
          final decoration = widget.decoration;
          if (decoration is BoxDecoration) radius = decoration.borderRadius;
        } else if (widget is ClipRRect) {
          radius = widget.borderRadius;
        }
        final resolved = radius?.resolve(TextDirection.ltr);
        if (resolved != null &&
            resolved.topRight.x > 0 &&
            resolved.bottomRight.x > 0) {
          return true;
        }
      }
      return false;
    }

    testWidgets('M50: 300 of 730 eaten: the eaten part ends round on its '
        'right', (tester) async {
      await pump(tester, eaten: 300);

      expect(
        roundedRight(tester, MealBarKeys.barEaten('lunch')),
        isTrue,
        reason: 'a rounded right end',
      );
    });

    testWidgets('M50: 5 of 730 eaten: still a small pill, not a hairline', (
      tester,
    ) async {
      await pump(tester, eaten: 5);

      final bar = _rect(tester, MealBarKeys.bar('lunch'));
      final eaten = _rect(tester, MealBarKeys.barEaten('lunch'));
      expect(
        eaten.width,
        greaterThanOrEqualTo(bar.height - 0.5),
        reason: 'at least as wide as the bar is high',
      );
    });

    testWidgets('M50: 300 eaten, 200 planned: a thin gap between the eaten '
        'and the planned part', (tester) async {
      await pump(tester, eaten: 300, plans: planned);

      final eaten = _rect(tester, MealBarKeys.barEaten('lunch'));
      final plan = _rect(tester, MealBarKeys.barPlanned('lunch'));
      expect(plan.left - eaten.right, greaterThanOrEqualTo(1));
      expect(plan.left - eaten.right, lessThanOrEqualTo(8), reason: 'thin');
    });

    testWidgets('M50: 900 of 730 eaten: a thin gap between the eaten and '
        'the "drüber" part', (tester) async {
      await pump(tester, eaten: 900);

      final eaten = _rect(tester, MealBarKeys.barEaten('lunch'));
      final over = _rect(tester, MealBarKeys.barOver('lunch'));
      expect(over.left - eaten.right, greaterThanOrEqualTo(1));
      expect(over.left - eaten.right, lessThanOrEqualTo(8), reason: 'thin');
    });

    testWidgets('M50: 400 eaten, 700 planned (target 730): a thin gap '
        'between green and plan colour and between plan colour and orange', (
      tester,
    ) async {
      await pump(
        tester,
        eaten: 400,
        plans: [food('p1', 'Skyr', MealType.lunch, kcal: 700)],
      );

      final eaten = _rect(tester, MealBarKeys.barEaten('lunch'));
      final plan = _rect(tester, MealBarKeys.barPlanned('lunch'));
      final over = _rect(tester, MealBarKeys.barOver('lunch'));
      for (final gap in [plan.left - eaten.right, over.left - plan.right]) {
        expect(gap, greaterThanOrEqualTo(1));
        expect(gap, lessThanOrEqualTo(8), reason: 'thin');
      }
    });

    testWidgets('M50: 900 eaten, 200 planned (target 730): green, then one '
        'orange part for the eaten and planned kcal above the target, a gap '
        'only between green and orange', (tester) async {
      await pump(
        tester,
        eaten: 900,
        plans: [food('p1', 'Skyr', MealType.lunch, kcal: 200)],
      );

      final eaten = _rect(tester, MealBarKeys.barEaten('lunch'));
      final over = _rect(tester, MealBarKeys.barOver('lunch'));
      final bar = _rect(tester, MealBarKeys.bar('lunch'));
      expect(over.left - eaten.right, greaterThanOrEqualTo(1));
      expect(over.left - eaten.right, lessThanOrEqualTo(8), reason: 'thin');
      expect(
        find.byKey(MealBarKeys.barPlanned('lunch')).evaluate().isEmpty ||
            _rect(tester, MealBarKeys.barPlanned('lunch')).width < 0.5,
        isTrue,
        reason: 'no plan-colour part: the plans are all above the target',
      );
      expect(
        over.right,
        closeTo(bar.right, 1.5),
        reason:
            'the orange part runs to the end of the bar, without an '
            'inner gap',
      );
      expect(over.width / bar.width, closeTo(370 / 1100, 0.02));
    });
  });

  group('M51', () {
    testWidgets('M51: the meal name is heavier than the macro line beside '
        'it', (tester) async {
      final harness = await mealDay(
        eaten: [
          food('e1', 'Putenbrust', MealType.lunch, kcal: 300, protein: 30),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      final name = weightOf(
        tester,
        find.byKey(MealBarKeys.headingName('lunch')),
      );
      final macros = weightOf(
        tester,
        find.byKey(MealBarKeys.macroLine('lunch')),
      );
      expect(
        (name ?? FontWeight.w400).value,
        greaterThan((macros ?? FontWeight.w400).value),
      );
      expect(
        find.descendant(
          of: find.byKey(MealBarKeys.headingName('lunch')),
          matching: find.text('Mittagessen'),
        ),
        findsOneWidget,
      );
    });
  });

  group('M52', () {
    testWidgets('M52: in the view choice only the chosen view has a bold '
        'name', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      await openViewChoice(tester);

      for (final view in FoodListView.values) {
        final name = find.descendant(
          of: find.byKey(DiaryDashboardKeys.mode(view.id)),
          matching: find.text(view.label),
        );
        expect(name, findsOneWidget, reason: view.label);
        expect(
          isBold(weightOf(tester, name)),
          view == FoodListView.bars,
          reason: '${view.label} is bold only when it is chosen',
        );
      }
    });
  });
}
