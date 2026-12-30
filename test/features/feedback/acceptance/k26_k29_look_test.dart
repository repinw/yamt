import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/feedback/presentation/feedback_reports_page.dart';
import 'package:yamt/features/feedback/presentation/picture_marker_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/features/feedback/presentation/widgets/picture_marker.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('K26: a picture without text says what is missing', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    final missing = find.descendant(
      of: textField,
      matching: find.text('Schreib noch kurz dazu, worum es geht.'),
    );
    expect(missing, findsNothing);

    await app.attach(pictureOf(tagebuchColor));
    expect(missing, findsOneWidget);
    await app.type('   ');
    expect(missing, findsOneWidget);
    await app.type('Scanner geht nicht');
    await app.settle();
    expect(missing, findsNothing);

    await app.type('');
    await app.settle();
    expect(missing, findsOneWidget);
    await app.tap(find.byKey(FeedbackPicturesRow.removeKey(0)));
    expect(missing, findsNothing);
  });

  testWidgets('K27: every state is large, only "Behoben" is accented', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.seed('a', day: 3);
    await app.seed('b', day: 4, status: 'read');
    await app.seed(
      'c',
      day: 5,
      status: 'fixed',
      reply: {'fixed_version': '3.12'},
    );
    app.router.push(AppRoutes.homeFeedback).ignore();
    await app.settle();

    TextStyle style(String id, String text) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(FeedbackReportsPage.reportKey(id)),
            matching: find.text(text),
          ),
        )
        .style!;
    final sent = style('a', 'Gesendet');
    final read = style('b', 'Gelesen');
    final fixed = style('c', 'Behoben in 3.12');
    expect([sent.fontSize, read.fontSize], everyElement(fixed.fontSize));
    final colors = Theme.of(tester.element(find.byType(FeedbackReportsPage)))
        .colorScheme;
    expect([sent.color, read.color], everyElement(colors.onSurface));
    expect(fixed.color, colors.primary);
  });

  testWidgets('K28, K29: a crossed-out eye, and "Fertig" over the width', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    final sendWidth = tester.getSize(sendButton).width;
    await app.attach(pictureOf(tagebuchColor));
    await app.tap(find.byKey(FeedbackPicturesRow.previewKey(0)));

    final tools = find.byKey(PictureMarkerPage.toolsKey);
    final icons = {
      for (final segment
          in tester.widget<SegmentedButton<PictureMarkTool>>(tools).segments)
        segment.value: (segment.icon! as Icon).icon,
    };
    expect(icons[PictureMarkTool.redact], Icons.visibility_off_rounded);
    expect(find.byIcon(Icons.rectangle_rounded), findsNothing);
    final done = tester.getRect(find.byKey(PictureMarkerPage.doneKey));
    expect(done.width, sendWidth);
    expect(done.top, greaterThanOrEqualTo(tester.getRect(tools).bottom));
  });
}
