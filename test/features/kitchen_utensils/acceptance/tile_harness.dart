// Shared helpers of the acceptance tests of the page "Utensilien" (U15 to
// U20). They find the parts of a tile by text and by the network image, never
// by the class of the tile, so that they hold for any build of the tile.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

import 'acceptance_harness.dart';

/// Seeds a utensil [name] of [grams] with a photo (when [withPhoto]); the
/// photo lies under the folder of [id].
Future<void> seedTile(
  WidgetTester tester,
  Setup setup, {
  required String id,
  required String name,
  required int grams,
  bool withPhoto = true,
}) async {
  final path = withPhoto ? setup.seedPhoto(redJpeg(), id: id) : null;
  await tester.runAsync(
    () => setup.seedUtensil(id: id, name: name, grams: grams, imagePath: path),
  );
}

/// The rectangle of the photo of the utensil [id] on the page.
Rect photoRect(WidgetTester tester, String id) {
  final image = find.byWidgetPredicate(
    (widget) =>
        widget is AppCachedNetworkImage &&
        widget.imageUrl.contains('/$id/images/'),
  );
  expect(image, findsOneWidget, reason: 'the photo of "$id" shows once');
  return tester.getRect(image);
}

/// The text of a weight such as "1.586 g": the number, a space, and "g".
Finder weightText(String number) => find.byWidgetPredicate((widget) {
  if (widget is! Text) return false;
  final data = widget.data;
  return data != null &&
      RegExp('^${RegExp.escape(number)}\\sg\$').hasMatch(data);
});

/// How many lines the text [finder] takes.
int linesOf(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  return {for (final box in boxes) box.top.round()}.length;
}

/// Whether the text [finder] is cut off ("…").
bool isCutOff(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  return paragraph.didExceedMaxLines;
}

/// The icons of the cabinet, which the tile and the sheet must not show.
Finder cabinetIcon() => find.byWidgetPredicate(
  (widget) =>
      widget is Icon &&
      (widget.icon == Icons.kitchen ||
          widget.icon == Icons.kitchen_rounded ||
          widget.icon == Icons.kitchen_outlined),
);

/// Any menu button "⋮".
Finder menuButton() => find.byWidgetPredicate(
  (widget) =>
      widget is PopupMenuButton ||
      (widget is Icon &&
          (widget.icon == Icons.more_vert ||
              widget.icon == Icons.more_vert_rounded)),
);
