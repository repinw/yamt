// Days of another year, photos close together, and a goal without a weigh-in
// of its own (F2, F9, F13).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/progress_before_after_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_weight_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_progress_photo_repository.dart';
import 'tiles_harness.dart';

FakeProgressPhotoRepository _photos(DateTime first, DateTime last) =>
    FakeProgressPhotoRepository(
      photos: [
        for (final (id, day, kg) in [('a', first, 80.0), ('b', last, 79.7)])
          ProgressPhoto(
            id: id,
            day: day,
            pose: ProgressPhotoPose.front,
            weightKg: kg,
          ),
      ],
    );

Future<void> _pickAll(WidgetTester tester) async {
  await tester.tap(find.byKey(ProgressScopeSwitch.chipKey(ProgressScope.all)));
  await tester.pumpAndSettle();
}

Future<void> _pickEarlier(WidgetTester tester) async {
  await tester.tap(find.byKey(ProgressScopeSwitch.goalMenuKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ProgressScopeSwitch.goalEntryKey(2)));
  await tester.pumpAndSettle();
}

/// How many pieces the trend line on the page "Gewicht" has: one when solid,
/// more when dashed.
int _trendPieces(WidgetTester tester) {
  final chart = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint && widget.painter is ProgressWeightPainter,
  );
  final accent = FoodLabelColors.of(tester.element(chart)).accent;
  var pieces = 0;
  expect(
    tester.renderObject(chart),
    paints..everything((method, arguments) {
      if (method != #drawPath) return true;
      final paint = arguments[1] as Paint;
      final isTrend =
          paint.color.toARGB32() == accent.toARGB32() &&
          paint.strokeWidth == AppProgress.wayStroke;
      final path = arguments[0] as Path;
      if (isTrend && path.computeMetrics().isNotEmpty) pieces++;
      return true;
    }),
  );
  return pieces;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F2: photos and the comparison name the year of another year', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      settings: tilesSettings(earlierYear: 2025),
      entries: [...tilesEntries(), tilesEntry(DateTime(2025, 4, 3), 2100)],
      photos: _photos(DateTime(2025, 9, 5), DateTime(2026, 9, 20)),
    );
    await _pickAll(tester);

    await openTile(tester, AppRoutes.homeProgressBeforeAfter);
    expect(find.text('5. Sept. 2025'), findsOneWidget);
    expect(find.text('20. Sept.'), findsOneWidget);
    await goBack(tester);

    await openTile(tester, AppRoutes.homeProgressTraining);
    expect(find.textContaining('seit 3. Apr. 2025:'), findsOneWidget);
  });

  testWidgets('F2: an earlier goal of another year names it on its tiles and '
      'charts', (tester) async {
    await pumpTiles(
      tester,
      settings: tilesSettings(earlierYear: 2025),
      weighIns: [
        for (var i = 0; i <= 38; i++)
          ManualHealthWeightEntry(day: DateTime(2025, 8, 3 + i), weightKg: 83),
        ...tilesWeighIns(),
      ],
    );
    await _pickEarlier(tester);

    final weight = tileOf(AppRoutes.homeProgressWeight);
    expect(wordsIn(weight, '3. Aug. 2025'), findsOneWidget);
    expect(wordsIn(weight, '10. Sept. 2025'), findsOneWidget);
    expect(
      wordsIn(tileOf(AppRoutes.homeProgressTdee), 'am 10. Sept. 2025'),
      findsOneWidget,
    );

    await openTile(tester, AppRoutes.homeProgressWeight);
    expect(find.text('3. Aug. 2025 – 10. Sept. 2025'), findsOneWidget);
    expect(find.textContaining('10. Sept. 2025'), findsNWidgets(2));
  });

  testWidgets('F13: photos of a few days ago are not of this week', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      photos: _photos(DateTime(2026, 9, 12), DateTime(2026, 9, 15)),
    );

    expect(
      wordsIn(
        tileOf(AppRoutes.homeProgressBeforeAfter),
        '−0,3 kg, weniger als 1 Woche',
      ),
      findsOneWidget,
    );
    await openTile(tester, AppRoutes.homeProgressBeforeAfter);
    expect(
      wordsIn(find.byType(ProgressBeforeAfterPage), 'in weniger als 1 Woche'),
      findsOneWidget,
    );
  });

  for (final (page, radiusColor, hasBar) in [
    (
      AppRoutes.homeProgressWeight,
      (FoodLabelColors colors) => colors.accent,
      false,
    ),
    (AppRoutes.homeProgressTdee, (FoodLabelColors colors) => colors.ink, true),
  ]) {
    testWidgets('F9, F10: the first day of a goal is a point on $page', (
      tester,
    ) async {
      await pumpTiles(
        tester,
        settings: tilesSettings(start: DateTime(2026, 12, 29)),
        weighIns: [
          for (var day = 1; day <= 28; day++)
            ManualHealthWeightEntry(day: DateTime(2026, 12, day), weightKg: 78),
        ],
      );
      await openTile(tester, page);

      final chart = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is ProgressChartPainter,
      );
      final color = radiusColor(FoodLabelColors.of(tester.element(chart)));
      var points = 0;
      var bars = 0;
      expect(
        tester.renderObject(chart),
        paints..everything((method, arguments) {
          if (method == #drawCircle &&
              arguments[1] == AppProgress.singleDayRadius &&
              (arguments[2] as Paint).color.toARGB32() == color.toARGB32()) {
            points++;
          }
          if (method == #drawRect && (arguments[0] as Rect).height > 0) bars++;
          return true;
        }),
      );
      expect(points, 1);
      expect(bars, hasBar ? 1 : 0);
    });
  }

  for (final (name, lastDay, isDashed) in [
    ('10 days ago is dashed', 19, true),
    ('5 days ago is solid', 24, false),
  ]) {
    testWidgets('F9: the trend of a goal without a weigh-in, the last one '
        '$name', (tester) async {
      await pumpTiles(
        tester,
        settings: tilesSettings(start: DateTime(2026, 12, 26)),
        weighIns: [
          for (var day = 1; day <= lastDay; day++)
            ManualHealthWeightEntry(day: DateTime(2026, 12, day), weightKg: 78),
        ],
      );
      await openTile(tester, AppRoutes.homeProgressWeight);

      expect(_trendPieces(tester), isDashed ? greaterThan(1) : 1);
    });
  }
}
