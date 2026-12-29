import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/photo_jpeg.dart';
import 'package:yamt/features/feedback/presentation/widgets/picture_marker.dart';

/// Decodes [bytes] the way the marking page does.
Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

void main() {
  testWidgets('K12: a blacked out area holds only black pixels when sent', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final white = img.fill(
        img.Image(width: 400, height: 800),
        color: img.ColorRgb8(255, 255, 255),
      );
      final controller =
          PictureMarkerController(
              image: await _decode(img.encodePng(white)),
              lineColor: Colors.green,
            )
            // Drawn from the lower right to the upper left, and a line over it.
            ..tool = PictureMarkTool.redact
            ..start(const Offset(300, 600))
            ..update(const Offset(100, 200))
            ..end()
            ..tool = PictureMarkTool.line
            ..start(const Offset(50, 400))
            ..update(const Offset(350, 400))
            ..end();

      final sent = img.decodeJpg(cleanPhotoJpeg(await controller.render()))!;
      // JPEG blurs up to one block of 16 pixels at the edge.
      for (var y = 216; y < 584; y += 4) {
        for (var x = 116; x < 284; x += 4) {
          final pixel = sent.getPixel(x, y);
          expect(
            pixel.r + pixel.g + pixel.b,
            lessThan(12),
            reason: 'pixel $x, $y',
          );
        }
      }
      expect(sent.getPixel(20, 20).r, greaterThan(250));
      controller.dispose();
    });
  });

  testWidgets('K11: undo takes back the last mark', (tester) async {
    await tester.runAsync(() async {
      final controller = PictureMarkerController(
        image: await _decode(
          img.encodePng(
            img.fill(
              img.Image(width: 40, height: 40),
              color: img.ColorRgb8(255, 255, 255),
            ),
          ),
        ),
        lineColor: Colors.green,
      );
      expect(controller.canUndo, isFalse);
      controller
        ..tool = PictureMarkTool.redact
        ..start(const Offset(5, 5))
        ..update(const Offset(35, 35))
        ..end();
      expect(img.decodePng(await controller.render())!.getPixel(20, 20).r, 0);
      controller.undo();
      expect(controller.canUndo, isFalse);
      expect(img.decodePng(await controller.render())!.getPixel(20, 20).r, 255);
      controller.dispose();
    });
  });
}
