import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_way_painter.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'tiles_harness.dart';
import 'trends_examples.dart';

final Finder _tile = tileOf(AppRoutes.homeProgressWeight);

ProgressWayPainter _way(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: _tile, matching: find.byType(CustomPaint)),
    )
    .map((paint) => paint.painter)
    .whereType<ProgressWayPainter>()
    .single;

Future<void> _pump(
  WidgetTester tester,
  double? kg,
  double? pace, {
  CalorieCalculatorProfile? profile = tilesProfile,
}) => pumpTiles(
  tester,
  overrides: [
    trendsOverride(
      trendsOf(
        [
          for (var back = 109; back >= 0; back--)
            trendDay(
              back,
              trendKg: kg == null ? null : kg + (82.6 - kg) * back / 109,
            ),
        ],
        pace: pace,
        profile: profile,
      ),
    ),
    weekOverride(weekExample()),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F5: the way runs from the goal start to the goal', (
    tester,
  ) async {
    await _pump(tester, 77.5, -0.7);

    expect(find.textContaining('77,5', findRichText: true), findsWidgets);
    expect(wordsIn(_tile, '−0,7 kg pro Woche'), findsOneWidget);
    expect(wordsIn(_tile, 'noch 3,5 kg bis 74'), findsOneWidget);
    expect(wordsIn(_tile, '11. Sept.'), findsOneWidget);
    expect(wordsIn(_tile, 'um den 2. Feb.'), findsOneWidget);
    final way = _way(tester);
    expect(way.startLabel, '82,6');
    expect(way.todayLabel, 'heute');
    expect(way.goalLabel, '74 kg');
    expect((way.aheadKg, way.reachesGoal), (74, true));
  });

  testWidgets('F5: without movement the goal is a line without a date', (
    tester,
  ) async {
    await _pump(tester, 77.5, 0);

    final way = _way(tester);
    expect((way.aheadKg, way.goalLineKg), (null, 74));
    expect(way.goalLabel, 'Ziel 74 kg');
    expect(find.textContaining('um den'), findsNothing);
  });

  testWidgets('F5: more than a year away has a direction, no date', (
    tester,
  ) async {
    await _pump(tester, 84, -0.1);

    final way = _way(tester);
    expect(way.reachesGoal, isFalse);
    expect(way.aheadKg, allOf(lessThan(84), greaterThan(74)));
    expect(wordsIn(_tile, 'noch 10,0 kg bis 74'), findsOneWidget);
    expect(find.textContaining('um den'), findsNothing);
  });

  testWidgets('F5: too few days show the way left, no pace', (tester) async {
    await _pump(tester, 77.5, null);

    expect(_way(tester).aheadKg, isNull);
    expect(wordsIn(_tile, 'noch 3,5 kg bis 74'), findsOneWidget);
    expect(find.textContaining('pro Woche'), findsNothing);
  });

  for (final (name, kg, pace, profile, text) in [
    ('a reached goal', 73.9, 0.0, tilesProfile, 'Ziel erreicht'),
    (
      'keeping the weight',
      77.5,
      0.1,
      tilesProfile.copyWith(goalMode: CalorieGoalMode.maintain),
      'Gewicht halten',
    ),
  ]) {
    testWidgets('F5: $name says „$text“', (tester) async {
      await _pump(tester, kg, pace, profile: profile);

      expect(wordsIn(_tile, text), findsOneWidget);
      expect(_way(tester).aheadKg, isNull);
    });
  }

  testWidgets('F5: no weigh-in gives a hint', (tester) async {
    await _pump(tester, null, null);

    expect(
      wordsIn(_tile, 'Trag dein Gewicht ein, dann zeichnen wir deinen Weg.'),
      findsOneWidget,
    );
  });

  testWidgets('F6: away from the goal the pace is orange and the calorie '
      'goal leads back', (tester) async {
    await _pump(tester, 79, 0.2);

    final over = FoodLabelColors.of(tester.element(_tile)).over;
    final pace = wordsIn(_tile, '+0,2 kg pro Woche');
    expect(firstColor(tester, pace), over);
    expect(wordsIn(_tile, 'Zum Ziel: 2.260 kcal am Tag'), findsOneWidget);
    expect(
      wordsIn(tileOf(AppRoutes.homeProgressWeek), 'am Tag, Ziel 2.260'),
      findsOneWidget,
    );
    final way = _way(tester);
    expect(way.aheadColor, over);
    expect(way.aheadKg, greaterThan(79));
    expect((way.goalLineKg, way.spreadKg), (74, 0));
    expect(find.textContaining('um den'), findsNothing);
  });

  for (final (width, days, word) in [
    (250.0, 0, 'ziemlich sicher'),
    (300.0, 0, 'wird sicherer'),
    (351.0, 0, 'noch unsicher'),
    (200.0, 7, 'unsicher: 7 Tage nicht gewogen'),
  ]) {
    testWidgets('F8: the tile says „$word“', (tester) async {
      await pumpTiles(
        tester,
        overrides: [
          trendsOverride(
            trendsOf([
              trendDay(1, halfWidthKcal: width),
              trendDay(0, halfWidthKcal: width),
            ], daysWithoutWeighIn: days),
          ),
        ],
      );

      final tile = tileOf(AppRoutes.homeProgressTdee);
      expect(wordsIn(tile, word), findsOneWidget);
      expect(wordsIn(tile, '2.585 kcal'), findsOneWidget);
    });
  }

  testWidgets('F8: before the first goal a hint stands in the tile', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      overrides: [
        trendsOverride(
          trendsOf([trendDay(0, tdeeKcal: null, halfWidthKcal: null)]),
        ),
      ],
    );

    expect(
      wordsIn(
        tileOf(AppRoutes.homeProgressTdee),
        'Der Wert beginnt mit deinem ersten Ziel.',
      ),
      findsOneWidget,
    );
  });
}
