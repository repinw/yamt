import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trend_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/progress_tdee_page.dart';
import 'package:yamt/features/progress/presentation/progress_weight_page.dart';
import 'package:yamt/features/progress/presentation/progress_weights_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_view.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_weight_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_smooth_path.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/progress_weighing_harness.dart';
import 'tiles_harness.dart';
import 'trends_examples.dart';

/// Records what a painter draws.
class _Recorder extends Fake implements Canvas {
  final paths = <({Path path, Color color})>[];
  final points = <Offset>[];

  @override
  void drawPath(Path path, Paint paint) =>
      paths.add((path: path, color: paint.color));

  @override
  void drawCircle(Offset center, double radius, Paint paint) =>
      points.add(center);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

ProgressTrendPeriod _whole(ProgressTrends trends) =>
    ProgressTrendPeriod(trends: trends, first: 0, last: trends.days.length - 1);

ProgressChartPainter _painter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byKey(ProgressChartView.chartKey),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.painter)
    .whereType<ProgressChartPainter>()
    .single;

Future<_Recorder> _drawn(WidgetTester tester, List<int> weighedDaysBack) async {
  await pumpTiles(
    tester,
    overrides: [
      trendsOverride(
        trendsOf([
          for (var back = 30; back >= 0; back--)
            trendDay(
              back,
              trendKg: 77 + back / 10,
              weightKg: weighedDaysBack.contains(back)
                  ? 77 + back / 10 + (back.isEven ? .3 : -.3)
                  : null,
            ),
        ]),
      ),
    ],
  );
  await openTile(tester, AppRoutes.homeProgressWeight);
  final recorder = _Recorder();
  _painter(tester).paint(recorder, const Size(379, 280));
  return recorder;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F9: the change, the way left, and the last weigh-ins', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      overrides: [
        trendsOverride(
          trendsOf([
            // 81,84 shows as 81,8 and 77,46 as 77,5: the change is −4,3.
            for (var back = 89; back >= 0; back--)
              trendDay(back, trendKg: 77.46 + (81.84 - 77.46) * back / 89),
          ]),
        ),
      ],
      weighIns: [
        ManualHealthWeightEntry(day: DateTime(2026, 12, 26), weightKg: 78.1),
        ManualHealthWeightEntry(
          day: DateTime(2026, 12, 27),
          weightKg: 77.4,
          recordedAt: DateTime(2026, 12, 27, 7, 30),
        ),
        ManualHealthWeightEntry(day: DateTime(2026, 12, 28), weightKg: 77.9),
        ManualHealthWeightEntry(
          day: DateTime(2026, 12, 29),
          weightKg: 77.2,
          recordedAt: DateTime(2026, 12, 29, 7, 10),
        ),
      ],
    );
    await openTile(tester, AppRoutes.homeProgressWeight);

    final page = find.byType(ProgressWeightPage);
    for (final words in [
      '−4,3 kg',
      '81,8 → 77,5 kg',
      'Trend im Zeitraum',
      'Trend',
      'gewogen',
      'Bis 74 kg',
      // 3,46 kg at 0,3 kg a week are 81 days.
      'noch 3,5 kg, um den 20. März',
      'Heute, 07:10',
      '77,2 kg',
      'Mo., 28. Dez.',
      '77,9 kg',
      'So., 27. Dez., 07:30',
      '77,4 kg',
    ]) {
      expect(wordsIn(page, words), findsOneWidget, reason: words);
    }
    expect(wordsIn(page, '78,1 kg'), findsNothing);

    await tester.ensureVisible(find.byKey(ProgressWeightPage.allKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ProgressWeightPage.allKey));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressWeightsPage), findsOneWidget);
  });

  testWidgets('F9: a gap of 7 days keeps the curve and the line', (
    tester,
  ) async {
    final drawn = await _drawn(tester, [30, 23, 16, 9, 2]);

    expect(drawn.points, hasLength(5));
    // One curve and one trend line.
    expect(drawn.paths, hasLength(2));
  });

  testWidgets('F9: from 8 days on the curve stops and the trend is dashed', (
    tester,
  ) async {
    final drawn = await _drawn(tester, [30, 23, 15, 8, 1]);

    expect(drawn.points, hasLength(5));
    final curve = drawn.paths.first.color;
    expect(drawn.paths.where((path) => path.color == curve), hasLength(2));
    // Two whole pieces and several dashes between them.
    expect(
      drawn.paths.where((path) => path.color != curve).length,
      greaterThan(4),
    );
  });

  test('F9: the curve never leaves the two weigh-ins beside it', () {
    final random = math.Random(5);
    final points = [
      for (var i = 0; i < 40; i++) Offset(i * 10, random.nextDouble() * 100),
    ];
    for (final metric in progressSmoothPath(points).computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 1) {
        final place = metric.getTangentForOffset(at)!.position;
        final left = math.min((place.dx / 10).floor(), points.length - 2);
        final (a, b) = (points[left].dy, points[left + 1].dy);
        expect(
          place.dy,
          inInclusiveRange(math.min(a, b) - .1, math.max(a, b) + .1),
        );
      }
    }
  });

  test('F9: an ignored weigh-in is no point', () async {
    final fakes = ProgressWeighingFakes(
      samples: [
        HealthWeightSample(
          recordedAt: DateTime(2026, 9, 21, 7),
          weightKg: 95,
          sourcePackageName: 'com.scale',
          isIgnored: true,
        ),
        progressScaleSample,
      ],
    );
    addTearDown(fakes.dispose);
    final container = ProviderContainer(overrides: fakes.overrides);
    addTearDown(container.dispose);
    final provider = progressTrendsProvider(ProgressScope.goal);
    container.listen(provider, (_, _) {});
    final trends = await container.read(provider.future);

    double? weight(int day) => trends.days
        .singleWhere((other) => other.day == DateTime(2026, 9, day))
        .weightKg;
    expect(weight(21), isNull);
    expect(weight(23), 81.3);
  });

  testWidgets('F10: the Verbrauch against what was eaten', (tester) async {
    await pumpTiles(
      tester,
      overrides: [
        trendsOverride(
          trendsOf([
            for (var back = 20; back >= 14; back--)
              trendDay(back, eatenKcal: 2100),
            for (var back = 13; back >= 7; back--)
              trendDay(back, eatenKcal: back == 10 ? null : 2400),
            for (var back = 6; back >= 1; back--)
              trendDay(
                back,
                eatenKcal: back == 3 ? 6000 : 2300,
                isPauseDay: back == 3,
              ),
            trendDay(0, eatenKcal: 500),
          ]),
        ),
      ],
    );
    await openTile(tester, AppRoutes.homeProgressTdee);

    final page = find.byType(ProgressTdeePage);
    for (final words in [
      '2.585 kcal',
      'heute',
      'wahrscheinlich 2.380 bis 2.790',
      'Gegessen am Tag',
      // 7 × 2.100, 6 × 2.400, and 5 × 2.300 over 18 days.
      '2.256 kcal',
      'Fett 80 g',
      'Kohlenhydrate 240 g',
      'Eiweiß 160 g',
      'Verbrauch',
      'wahrscheinlich',
      'gegessen am Tag (Wochenschnitt)',
      'Nächster Rückblick',
      '1. Jan.',
      'Warum eine Fläche?',
    ]) {
      expect(
        find.descendant(
          of: page,
          matching: find.text(words, findRichText: true),
        ),
        words == 'Verbrauch' ? findsNWidgets(2) : findsOneWidget,
        reason: words,
      );
    }
    expect(
      _painter(tester).period.eatenWeeks.map((week) => week.kcal.round()),
      [2100, 2400, 2300],
    );
  });

  testWidgets('F10: a waiting Rückblick shows instead of the date', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      overrides: [
        trendsOverride(
          trendsOf([trendDay(1), trendDay(0)], isCheckInOpen: true),
        ),
      ],
    );
    await openTile(tester, AppRoutes.homeProgressTdee);

    expect(find.text('Rückblick wartet im Tagebuch'), findsOneWidget);
    expect(find.text('Nächster Rückblick'), findsNothing);
  });

  test('F10: a period without any entry has no average', () {
    final period = _whole(trendsOf([trendDay(1), trendDay(0, eatenKcal: 900)]));
    expect(period.eatenPerDay, isNull);
    expect(period.eatenWeeks, isEmpty);
  });

  test('F9: the gap begins at 8 days', () {
    expect(progressWeighInGapDays, 8);
  });
}
