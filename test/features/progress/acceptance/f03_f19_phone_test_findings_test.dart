// What the phone test of 2026-12-29 found on the start page and the charts.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_frame.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_view.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_way_painter.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_progress_photo_repository.dart';
import '../../../helpers/non_linear_text_scaler.dart';
import 'tiles_harness.dart';

/// The words in the graph of the tile "Gewicht" and the heights of its level
/// lines.
({List<Rect> words, Set<double> levels}) _painted(WidgetTester tester) {
  final words = <Rect>[];
  final levels = <double>{};
  final paint = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is ProgressWayPainter,
  );
  expect(
    tester.renderObject(paint),
    paints..everything((method, arguments) {
      if (method == #drawParagraph) {
        final paragraph = arguments[0] as ui.Paragraph;
        words.add(
          (arguments[1] as Offset) &
              Size(paragraph.longestLine, paragraph.height),
        );
      } else if (method == #drawLine) {
        final from = arguments[0] as Offset;
        if (from.dy == (arguments[1] as Offset).dy) levels.add(from.dy);
      }
      return true;
    }),
  );
  return (words: words, levels: levels);
}

void main() {
  setUpAll(loadAppFonts);

  for (final (name, scaler) in [
    ('normal text', TextScaler.noScaling),
    ('twice the size', const TextScaler.linear(2)),
    ('the largest text of Android', const NonLinearTextScaler()),
  ]) {
    for (final (way, fromKg, kgPerWeek, bend) in [
      ('to the goal', 82.6, -0.33, 0.0),
      ('away from the goal', 80.4, -0.16, 0.4),
      ('away close to the goal', 76.0, -0.16, 0.6),
    ]) {
      testWidgets('F19: no word lies on another at $name, $way', (
        tester,
      ) async {
        await pumpTiles(
          tester,
          textScaler: scaler,
          weighIns: tilesWeighIns(
            fromKg: fromKg,
            kgPerWeek: kgPerWeek,
            bend: bend,
          ),
        );

        final (:words, :levels) = _painted(tester);
        expect(words, hasLength(3));
        for (final (index, word) in words.indexed) {
          for (final other in words.skip(index + 1)) {
            expect(word.overlaps(other), isFalse, reason: '$word $other');
          }
          for (final level in levels) {
            expect(
              word.top < level && level < word.bottom,
              isFalse,
              reason: '$word on $level',
            );
          }
        }
      });
    }
  }

  testWidgets('F3: one photo per pose shows the one from the front', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      photos: FakeProgressPhotoRepository(
        photos: [
          for (final pose in ProgressPhotoPose.values)
            ProgressPhoto(
              id: pose.name,
              day: DateTime(2026, 12, 27),
              pose: pose,
              weightKg: 77.5,
            ),
        ],
      ),
    );

    final photo = tester.widget<ProgressPhotoFrame>(
      find.descendant(
        of: tileOf(AppRoutes.homeProgressBeforeAfter),
        matching: find.byType(ProgressPhotoFrame),
      ),
    );
    expect(photo.photoId, 'front');
  });

  testWidgets('F2: the arrow of a picked "Frühere" has the color of its word', (
    tester,
  ) async {
    await pumpTiles(tester);
    final chip = find.byKey(ProgressScopeSwitch.goalMenuKey);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ProgressScopeSwitch.goalEntryKey(2)));
    await tester.pumpAndSettle();

    Color? color(Finder paragraph) => firstColor(tester, paragraph);
    final word = find.descendant(
      of: chip,
      matching: find.text('Frühere', findRichText: true),
    );
    final arrow = find.descendant(
      of: find.descendant(
        of: chip,
        matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
      ),
      matching: find.byType(RichText),
    );
    expect(color(arrow), color(word.last));
  });

  testWidgets('F15: the point lies on the weight that stands above', (
    tester,
  ) async {
    await pumpTiles(tester);
    await openTile(tester, AppRoutes.homeProgressWeight);
    final painter = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byKey(ProgressChartView.chartKey),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.painter)
        .whereType<ProgressChartPainter>()
        .single;

    final days = painter.period.trends.days;
    final weighed = days.lastWhere((day) => day.weightKg != null);
    final other = days.lastWhere((day) => day.weightKg == null);
    expect(painter.pointValue(weighed), weighed.weightKg);
    expect(painter.pointValue(other), other.trendKg);
  });
}
