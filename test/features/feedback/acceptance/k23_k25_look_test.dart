import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/feedback/presentation/picture_marker_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_thanks.dart';

import 'acceptance_harness.dart';

final Finder _preview = find.byKey(FeedbackPicturesRow.previewKey(0));
final Finder _remove = find.byKey(FeedbackPicturesRow.removeKey(0));
final Finder _cross = find.descendant(
  of: _remove,
  matching: find.byIcon(Icons.close_rounded),
);

/// The filled spot behind the x.
BoxDecoration _spot(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .ancestor(of: _cross, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('K23: the x sits in the top right corner on a round spot, '
        '${brightness.name}', (tester) async {
      final app = await FeedbackHarness.pump(tester, brightness: brightness);
      await app.openByShaking();
      await app.attach(pictureOf(tagebuchColor));

      final picture = tester.getRect(_preview);
      final cross = tester.getRect(_cross);
      expect(picture.expandToInclude(cross), picture, reason: 'inside');
      expect(cross.left, greaterThan(picture.center.dx));
      expect(picture.right - cross.right, lessThan(cross.width / 2));
      expect(cross.top - picture.top, lessThan(cross.height / 2));

      final spot = _spot(tester);
      expect(spot.shape, BoxShape.circle);
      expect(spot.border, isNotNull, reason: 'edge on a light picture');
      final colors = Theme.of(tester.element(_cross)).colorScheme;
      expect(spot.color, isNot(colors.surface), reason: 'differs from a page');
    });
  }

  testWidgets('K24: the large picture has an edge', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.attach(pictureOf(tagebuchColor));
    await app.tap(_preview);

    final edges = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byKey(PictureMarkerPage.canvasKey),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as BoxDecoration).border);
    expect(edges.single, isNotNull);
  });

  testWidgets('K25: while sending, every x is grey', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.type('x');
    await app.attach(pictureOf(tagebuchColor));
    bool works(Finder x) => tester.widget<IconButton>(x).onPressed != null;
    final close = find.byKey(AppSheet.closeKey);
    expect([works(close), works(_remove)], [true, true]);
    final spot = _spot(tester).color;

    final upload = Completer<void>();
    app.storage.uploadGates.add(upload.future);
    await app.tap(sendButton);
    expect([works(close), works(_remove)], [false, false]);
    expect(_spot(tester).color, isNot(spot));

    upload.complete();
    await app.waitFor(find.byType(FeedbackThanks));
    expect(works(close), isTrue);
  });
}
