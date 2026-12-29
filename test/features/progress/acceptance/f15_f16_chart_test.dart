import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/progress/presentation/models/progress_chart_window.dart';
import 'package:yamt/features/progress/presentation/progress_tdee_page.dart';
import 'package:yamt/features/progress/presentation/progress_weight_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_view.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'tiles_harness.dart';
import 'trends_examples.dart';

const String _weight = AppRoutes.homeProgressWeight;
const String _tdee = AppRoutes.homeProgressTdee;
final Finder _chart = find.byKey(ProgressChartView.chartKey);
final Finder _weightPage = find.byType(ProgressWeightPage);
final Finder _tdeePage = find.byType(ProgressTdeePage);

ProgressChartPainter _painter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: _chart, matching: find.byType(CustomPaint)),
    )
    .map((paint) => paint.painter)
    .whereType<ProgressChartPainter>()
    .single;

/// Where the day at [index] lies on the screen.
Offset _place(WidgetTester tester, int index) {
  final box = tester.getRect(_chart);
  final painter = _painter(tester);
  for (var dx = 0.0; dx < box.width; dx++) {
    if (painter.dayAt(dx, box.width) == index) {
      return box.topLeft + Offset(dx + 1, box.height / 2);
    }
  }
  fail('no place for $index');
}

/// 28 days; the last seven are the cases.
Future<void> _pumpCases(WidgetTester tester, String path) async {
  await pumpTiles(
    tester,
    overrides: [
      trendsOverride(
        trendsOf([
          for (var back = 27; back >= 0; back--)
            trendDay(
              back,
              trendKg: 78.9,
              weightKg: back == 5 ? 79 : null,
              eatenKcal: switch (back) {
                0 => 1480,
                3 => null,
                5 => 2452,
                _ => 2200,
              },
            ),
        ]),
      ),
    ],
  );
  await openTile(tester, path);
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

bool _isEnabled(WidgetTester tester, Key key) =>
    tester.widget<IconButton>(find.byKey(key)).onPressed != null;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F15: „Gewicht“ reads a weigh-in and a day without one', (
    tester,
  ) async {
    await _pumpCases(tester, _weight);
    final before = tester.getRect(_chart);

    await tester.tapAt(_place(tester, 22));
    await tester.pumpAndSettle();
    expect(wordsIn(_weightPage, '79,0 kg'), findsWidgets);
    expect(wordsIn(_weightPage, 'Do., 24. Dez.'), findsOneWidget);
    expect(wordsIn(_weightPage, 'Trend 78,9 kg'), findsOneWidget);
    expect(_painter(tester).picked, 22);
    expect(tester.getRect(_chart), before);

    await tester.tapAt(_place(tester, 24));
    await tester.pumpAndSettle();
    expect(wordsIn(_weightPage, '78,9 kg'), findsOneWidget);
    expect(wordsIn(_weightPage, 'Trend, nicht gewogen'), findsOneWidget);
    expect(tester.getRect(_chart), before);
  });

  testWidgets('F15: „Verbrauch“ reads a day, an empty day, and today', (
    tester,
  ) async {
    await _pumpCases(tester, _tdee);
    final before = tester.getRect(_chart);

    await tester.tapAt(_place(tester, 22));
    await tester.pumpAndSettle();
    for (final words in [
      '2.585 kcal',
      'Do., 24. Dez.',
      'wahrscheinlich 2.380 bis 2.790',
      'Gegessen',
      '2.452 kcal',
      'Fett 80 g',
      'Kohlenhydrate 240 g',
      'Eiweiß 160 g',
    ]) {
      expect(wordsIn(_tdeePage, words), findsOneWidget, reason: words);
    }
    expect(tester.getRect(_chart), before);

    await tester.tapAt(_place(tester, 24));
    await tester.pumpAndSettle();
    expect(wordsIn(_tdeePage, 'nichts eingetragen'), findsOneWidget);
    expect(tester.getRect(_chart), before);

    await tester.tapAt(_place(tester, 27));
    await tester.pumpAndSettle();
    expect(wordsIn(_tdeePage, 'heute'), findsOneWidget);
    expect(wordsIn(_tdeePage, 'Gegessen bis jetzt'), findsOneWidget);
    expect(wordsIn(_tdeePage, '1.480 kcal'), findsOneWidget);
  });

  testWidgets('F15: sliding sideways picks the days under the finger', (
    tester,
  ) async {
    await _pumpCases(tester, _weight);
    final from = _place(tester, 10);
    final to = _place(tester, 20);

    final finger = await tester.startGesture(from);
    await finger.moveTo(Offset((from.dx + to.dx) / 2, from.dy));
    await finger.moveTo(to);
    await tester.pump();
    expect(_painter(tester).picked, 20);
    await finger.up();
    await tester.pumpAndSettle();
    expect(_painter(tester).picked, 20);
  });

  testWidgets('F15: a swipe up scrolls the page and picks nothing', (
    tester,
  ) async {
    await pumpTiles(tester, size: const Size(360, 640));
    await openTile(tester, _weight);
    final before = tester.getRect(_chart).top;

    await tester.drag(_chart, const Offset(0, -120));
    await tester.pumpAndSettle();

    expect(tester.getRect(_chart).top, lessThan(before - 50));
    expect(_painter(tester).picked, isNull);
  });

  testWidgets('F16: chips and arrows change the period', (tester) async {
    await pumpTiles(tester);
    await openTile(tester, _weight);
    int days() {
      final period = _painter(tester).period;
      return period.last - period.first + 1;
    }

    expect(days(), 90);
    expect(find.text('1. Okt. – 29. Dez.'), findsOneWidget);
    expect(_isEnabled(tester, ProgressChartPeriod.onKey), isFalse);

    await tester.tapAt(tester.getCenter(_chart));
    await tester.pumpAndSettle();
    expect(_painter(tester).picked, isNotNull);

    await _tap(
      tester,
      ProgressChartPeriod.rangeKey(ProgressChartRange.fourWeeks),
    );
    expect(days(), 28);
    expect(_painter(tester).picked, isNull);
    expect(find.text('2. Dez. – 29. Dez.'), findsOneWidget);

    await _tap(tester, ProgressChartPeriod.backKey);
    expect(find.text('4. Nov. – 1. Dez.'), findsOneWidget);
    expect(_isEnabled(tester, ProgressChartPeriod.onKey), isTrue);
    await _tap(tester, ProgressChartPeriod.onKey);
    expect(find.text('2. Dez. – 29. Dez.'), findsOneWidget);

    await _tap(tester, ProgressChartPeriod.rangeKey(ProgressChartRange.all));
    expect(days(), 110);
    expect(find.text('11. Sept. – 29. Dez.'), findsOneWidget);
    expect(_isEnabled(tester, ProgressChartPeriod.backKey), isFalse);
    expect(_isEnabled(tester, ProgressChartPeriod.onKey), isFalse);
  });

  testWidgets('F16: a goal shorter than the period shows all its days', (
    tester,
  ) async {
    await _pumpCases(tester, _tdee);

    final period = _painter(tester).period;
    expect((period.first, period.last), (0, 27));
    expect(_isEnabled(tester, ProgressChartPeriod.backKey), isFalse);
  });

  testWidgets('F16: the period of an earlier goal ends with its last day', (
    tester,
  ) async {
    await pumpTiles(tester);
    await tester.tap(find.byKey(ProgressScopeSwitch.goalMenuKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ProgressScopeSwitch.goalEntryKey(2)));
    await tester.pumpAndSettle();
    await openTile(tester, _tdee);

    expect(find.text('3. Aug. – 10. Sept.'), findsOneWidget);
  });

  test('F16: an arrow never leaves the days there are', () {
    const window = ProgressChartWindow(
      count: 100,
      range: ProgressChartRange.fourWeeks,
    );
    final back = window.earlier.earlier.earlier;
    expect((back.first, back.last, back.hasEarlier), (0, 27, false));
    expect((back.later.first, back.later.last), (28, 55));
    expect(window.later.last, 99);
  });
}
