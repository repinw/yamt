import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/feedback/presentation/picture_marker_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_sheet_fields.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_thanks.dart';
import 'package:yamt/features/feedback/presentation/widgets/picture_marker.dart';

import 'acceptance_harness.dart';

Finder _preview(int index) => find.byKey(FeedbackPicturesRow.previewKey(index));
Finder _remove(int index) => find.byKey(FeedbackPicturesRow.removeKey(index));

Uint8List _shown(WidgetTester tester, int index) {
  final image = tester.widget<Image>(
    find.descendant(of: _preview(index), matching: find.byType(Image)),
  );
  return (image.image as MemoryImage).bytes;
}

/// The share of pixels of [bytes] that are about [color].
double _shareOf(Uint8List bytes, Color color) {
  final picture = img.decodeImage(bytes)!;
  final hits = picture
      .where(
        (pixel) =>
            (pixel.r - color.r * 255).abs() < 30 &&
            (pixel.g - color.g * 255).abs() < 30 &&
            (pixel.b - color.b * 255).abs() < 30,
      )
      .length;
  return hits / (picture.width * picture.height);
}

void main() {
  testWidgets('K6: the sheet starts empty and without a picture', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();

    expect(
      find.text('Was ist passiert oder was wünschst du dir?'),
      findsOneWidget,
    );
    expect(find.text('Diese Seite'), findsOneWidget);
    expect(find.text('Aus Galerie'), findsOneWidget);
    expect(find.text('Senden'), findsOneWidget);
    expect(find.byKey(FeedbackSheetFields.contextKey), findsOneWidget);
    expect(_preview(0), findsNothing);
    expect(find.byType(TextField), findsOneWidget, reason: 'no e-mail field');
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.bySubtype<SegmentedButton<Object?>>(), findsNothing);
  });

  testWidgets('K7: "Senden" needs text', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    expect(isOn(tester, sendButton), isFalse);
    await app.type('   ');
    expect(isOn(tester, sendButton), isFalse);
    await app.type('');
    await app.attach(pictureOf(tagebuchColor));
    expect(_preview(0), findsOneWidget);
    expect(isOn(tester, sendButton), isFalse);
    await app.type('Scanner geht nicht');
    expect(isOn(tester, sendButton), isTrue);
    await app.type('👍🏽' * 600);
    expect(
      tester.widget<TextField>(textField).controller!.text,
      '👍🏽' * 500,
      reason: 'an emoji of 4 units is not cut in half',
    );
    expect(isOn(tester, sendButton), isTrue);
    await app.type('a' * 2001);
    expect(
      tester.widget<TextField>(textField).controller!.text,
      hasLength(2000),
    );
    expect(isOn(tester, sendButton), isTrue);

    // Typing into the middle of a full text takes nothing from its end.
    final full = '${'a' * 1999}z';
    await app.type(full);
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: '${'a' * 5}b${full.substring(5)}',
        selection: const TextSelection.collapsed(offset: 6),
      ),
    );
    await app.settle();
    final field = tester.widget<TextField>(textField).controller!;
    expect(field.text, full);
    expect(field.selection, const TextSelection.collapsed(offset: 5));
  });

  testWidgets('K8: after shaking, "Diese Seite" shows Vorrat without the '
      'question', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.tap(attachPage);

    expect(_shareOf(_shown(tester, 0), vorratColor), greaterThan(0.7));
    expect(isOn(tester, attachPage), isFalse, reason: 'only once');
    expect(isOn(tester, attachGallery), isTrue);
  });

  testWidgets('K8: from the menu, "Diese Seite" shows Tagebuch without the '
      'menu', (tester) async {
    final app = await FeedbackHarness.pump(
      tester,
      location: AppRoutes.homeDiary,
    );
    await app.openFromMenu();
    await app.tap(attachPage);

    expect(_shareOf(_shown(tester, 0), tagebuchColor), greaterThan(0.7));
  });

  testWidgets('K9: a gallery picture is attached; none and a broken one '
      'change nothing', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.type('Scanner geht nicht');
    await app.tap(attachGallery);
    expect(_preview(0), findsNothing);
    expect(find.byKey(AppSheet.errorKey), findsNothing);

    await app.attach(pictureOf(tagebuchColor));
    expect(_preview(0), findsOneWidget);

    await app.attach(Uint8List.fromList([1, 2, 3]));
    expect(find.byKey(AppSheet.errorKey), findsOneWidget);
    expect(_preview(0), findsOneWidget);
    expect(_preview(1), findsNothing);
    expect(find.text('Scanner geht nicht'), findsOneWidget);
  });

  testWidgets('K9: sending waits for a picked picture', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.type('Scanner geht nicht');
    final picked = Completer<Uint8List?>();
    app.pickPicture = () => picked.future;
    await app.tap(attachGallery);
    expect(isOn(tester, sendButton), isFalse);
    expect(isOn(tester, attachGallery), isFalse);
    expect(isOn(tester, attachPage), isFalse);

    picked.complete(pictureOf(tagebuchColor));
    await app.settle();
    expect(_preview(0), findsOneWidget);
    expect(isOn(tester, sendButton), isTrue);
    expect(isOn(tester, attachGallery), isTrue);
  });

  testWidgets('K10: up to three pictures, each can go again', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.tap(attachPage);
    final second = pictureOf(tagebuchColor);
    final third = pictureOf(Colors.yellow);
    await app.attach(second);
    await app.attach(third);

    expect(
      tester.getTopLeft(_preview(0)).dy,
      tester.getTopLeft(_preview(2)).dy,
    );
    expect(isOn(tester, attachPage), isFalse);
    expect(isOn(tester, attachGallery), isFalse);

    await app.tap(_remove(1));
    expect(_preview(2), findsNothing);
    expect(_shown(tester, 1), third);
    expect(isOn(tester, attachGallery), isTrue);

    await app.tap(_remove(0));
    expect(isOn(tester, attachPage), isTrue);
  });

  testWidgets('K11: marks and blacks out; back changes nothing', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    final original = pictureOf(vorratColor);
    await app.attach(original);

    Future<void> blackOut() async {
      await app.tap(_preview(0));
      for (final word in ['Markieren', 'Schwärzen', 'Fertig']) {
        expect(find.text(word), findsOneWidget);
      }
      final undo = find.byKey(PictureMarkerPage.undoKey);
      expect(find.byTooltip('Rückgängig'), findsOneWidget);
      final canvas = find.byKey(PictureMarkerPage.canvasKey);
      await tester.dragFrom(tester.getCenter(canvas), const Offset(40, 40));
      await tester.pump();
      expect(tester.widget<IconButton>(undo).onPressed, isNotNull);
      await app.tap(undo);
      expect(tester.widget<IconButton>(undo).onPressed, isNull);

      await app.tap(find.text('Schwärzen'));
      await tester.dragFrom(
        tester.getCenter(canvas) - const Offset(100, 100),
        const Offset(200, 200),
      );
      await tester.pump();
    }

    await blackOut();
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.byType(PictureMarkerPage), findsNothing);
    expect(_shown(tester, 0), original);

    await blackOut();
    await app.tap(find.byKey(PictureMarkerPage.doneKey));
    expect(find.byType(PictureMarkerPage), findsNothing);
    expect(sheet, findsOneWidget);
    expect(_shareOf(_shown(tester, 0), Colors.black), greaterThan(0.05));
    expect(_shareOf(_shown(tester, 0), vorratColor), greaterThan(0.3));

    // K12: the sent file is the blacked out one, and the only one.
    await app.type('x');
    await app.tap(sendButton);
    await app.waitFor(find.byType(FeedbackThanks));
    final sent = app.storage.contents.values.single;
    expect(app.storage.uploads, hasLength(1));
    expect(_shareOf(sent, Colors.black), greaterThan(0.05));
  });

  testWidgets('K11: a failed "Fertig" keeps the marks', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.attach(pictureOf(vorratColor));
    await app.tap(_preview(0));
    final canvas = find.byKey(PictureMarkerPage.canvasKey);
    await tester.dragFrom(tester.getCenter(canvas), const Offset(40, 40));
    await tester.pump();
    // A bar without a place cannot be burned in.
    final controller = tester.widget<PictureMarker>(canvas).controller
      ..tool = PictureMarkTool.redact
      ..start(const Offset(double.nan, 0))
      ..end();
    await tester.tap(find.byKey(PictureMarkerPage.doneKey));
    await app.settle();
    expect(canvas, findsNothing);

    controller.undo();
    await app.tap(find.text('Erneut versuchen'));
    expect(tester.widget<PictureMarker>(canvas).controller, same(controller));
    expect(controller.canUndo, isTrue, reason: 'the line is still there');
    await app.tap(find.byKey(PictureMarkerPage.doneKey));
    expect(find.byType(PictureMarkerPage), findsNothing);
    expect(_shown(tester, 0), isNot(pictureOf(vorratColor)));
  });

  testWidgets('K13: names what goes along and sends exactly that', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(
      tester,
      location: AppRoutes.homeDiary,
    );
    await app.openByShaking();
    expect(
      find.text('Mit dabei: Version 3.12.0 · Android · Tagebuch · Deutsch'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Text und Bild können wir lesen. Dein Tagebuch bleibt verschlüsselt '
        'und geht nicht mit.',
      ),
      findsOneWidget,
    );
    await app.type(' Scanner geht nicht ');
    await app.tap(sendButton);
    await app.waitFor(find.byType(FeedbackThanks));

    final sent = (await app.stored()).single;
    expect(sent.remove('created_at'), isNotNull);
    // "status" is the state of a new Meldung, nothing about the user.
    expect(sent, {
      'uid': 'ada',
      'text': 'Scanner geht nicht',
      'pictures': <String>[],
      'app_version': '3.12.0',
      'platform': 'android',
      'page': '/home/calories',
      'language': 'de',
      'status': 'new',
    });
  });

  testWidgets('K13: the page of a recipe goes along without its id', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    app.router.push('/home/recipe/secret-recipe-7/edit').ignore();
    await app.settle();
    await app.openByShaking();
    expect(
      find.text('Mit dabei: Version 3.12.0 · Android · diese Seite · Deutsch'),
      findsOneWidget,
    );
    await app.type('x');
    await app.tap(sendButton);
    await app.waitFor(find.byType(FeedbackThanks));

    final sent = (await app.stored()).single;
    expect(sent['page'], '/home/recipe/:recipeId/edit');
    expect('$sent', isNot(contains('secret-recipe-7')));
  });

  testWidgets('K14: while it sends, the sheet stays open', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.type('x');
    await app.attach(pictureOf(tagebuchColor));
    final upload = Completer<void>();
    app.storage.uploadGates.add(upload.future);
    await app.tap(sendButton);

    await app.tap(find.byKey(AppSheet.closeKey));
    await tester.binding.handlePopRoute();
    await app.settle();
    await tester.tapAt(const Offset(200, 10));
    await app.settle();
    await tester.drag(
      find.byKey(AppSheet.handleKey),
      const Offset(0, 500),
      warnIfMissed: false,
    );
    await app.settle();
    // Beside the handle nothing of the sheet itself is hit.
    await tester.dragFrom(
      tester.getCenter(find.byKey(AppSheet.handleKey)) + const Offset(80, 0),
      const Offset(0, 500),
    );
    await app.settle();
    expect(sheet, findsOneWidget);
    expect(find.byType(AppConfirmDialog), findsNothing);

    upload.complete();
    await app.waitFor(find.byType(FeedbackThanks));
    await app.tap(find.byKey(AppSheet.closeKey));
    expect(sheet, findsNothing);
  });

  testWidgets('K14: closing with content asks first, an empty sheet closes', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    final close = find.byKey(AppSheet.closeKey);
    await app.openByShaking();
    await app.tap(close);
    expect(sheet, findsNothing);

    await app.openByShaking();
    await app.type('Scanner');
    await app.tap(close);
    expect(find.text('Feedback verwerfen?'), findsOneWidget);
    await app.tap(find.byKey(AppConfirmDialog.safeKey));
    expect(find.text('Scanner'), findsOneWidget);

    await app.type('');
    await app.attach(pictureOf(tagebuchColor));
    await app.tap(close);
    await app.tap(find.byKey(AppConfirmDialog.deedKey));
    expect(sheet, findsNothing);
    expect(await app.stored(), isEmpty);
  });
}
