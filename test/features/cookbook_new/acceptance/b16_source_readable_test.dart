// B16: the source ("chefkoch.de") and the name on the recipe photo can be
// read on a light, a dark, and a busy photo, in light and dark mode: each has
// a contrast of at least 4.5 : 1 to what stands behind it. The photo is a
// stored one of known colours; the test reads the pixels around each text
// (one pixel outside its box) from what the page paints, and the colour of the
// text from its style.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';

import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'recipe_page_harness.dart';

const _assetId = 'photo-1';
const _name = 'Hack-Spitzkohl-Pfanne mit Reis';

/// A photo of 400 by 400 pixels that [paint] draws.
Future<Uint8List> _photo(void Function(Canvas canvas, Size size) paint) async {
  const size = Size(400, 400);
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), size);
  final image = await recorder.endRecording().toImage(400, 400);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

final _photos = <String, void Function(Canvas, Size)>{
  'light': (canvas, size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white),
  'dark': (canvas, size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black),
  'busy': (canvas, size) {
    final paint = Paint();
    const cell = 10.0;
    for (var y = 0; y < size.height / cell; y++) {
      for (var x = 0; x < size.width / cell; x++) {
        paint.color = (x + y).isEven ? Colors.white : Colors.black;
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
      }
    }
  },
};

double _luminance(Color color) {
  double channel(double value) => value <= 0.03928
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final high = math.max(_luminance(a), _luminance(b));
  final low = math.min(_luminance(a), _luminance(b));
  return (high + 0.05) / (low + 0.05);
}

/// [front] over [back].
Color _over(Color front, Color back) => Color.alphaBlend(front, back);

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: kind, value: paint) in _photos.entries) {
      testWidgets('B16: source and name on a $kind photo in '
          '${brightness.name} mode have a contrast of 4.5 : 1', (tester) async {
        final bytes = (await tester.runAsync(() => _photo(paint)))!;
        final shopping = FakeShoppingListRepository();
        addTearDown(shopping.dispose);
        final app = (await tester.runAsync(
          () => ShownApp.open(
            recipes: [
              pageOriginal().copyWith(
                imageAssetId: _assetId,
                recipeUrl: 'https://www.chefkoch.de/rezepte/12345',
              ),
            ],
            extraOverrides: <Override>[
              appVersionProvider.overrideWith((ref) async => '3.12.0+1'),
              shoppingListRepositoryProvider.overrideWithValue(shopping),
              localImageBytesProvider.overrideWith((ref, image) async => bytes),
            ],
          ),
        ))!;
        await showPage(tester, app, brightness: brightness);
        // The photo needs a moment to decode.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 100));

        final source = txt('chefkoch.de');
        final title = txt(_name);
        expect(
          source,
          findsOneWidget,
          reason: 'The source stays on the photo.',
        );
        expect(title, findsOneWidget);

        final boundary = tester
            .renderObjectList<RenderRepaintBoundary>(
              find.byType(RepaintBoundary),
            )
            .reduce(
              (a, b) =>
                  a.size.width * a.size.height >= b.size.width * b.size.height
                  ? a
                  : b,
            );
        final image = (await tester.runAsync(boundary.toImage))!;
        final raw = (await tester.runAsync(image.toByteData))!;
        final origin = boundary.localToGlobal(Offset.zero);
        Color pixel(int x, int y) {
          final at =
              ((y - origin.dy.round()) * image.width +
                  (x - origin.dx.round())) *
              4;
          return Color.fromARGB(
            raw.getUint8(at + 3),
            raw.getUint8(at),
            raw.getUint8(at + 1),
            raw.getUint8(at + 2),
          );
        }

        final rects = [tester.getRect(source), tester.getRect(title)];
        for (final (label, finder) in [('source', source), ('name', title)]) {
          final rect = tester.getRect(finder);
          final style =
              (finder.evaluate().single.widget as RichText).text.style;
          final ink = style?.color ?? Colors.black;
          var worst = double.infinity;
          for (var x = rect.left.floor() - 1; x <= rect.right.ceil(); x++) {
            for (final y in [rect.top.floor() - 1, rect.bottom.ceil()]) {
              if (rects.any(
                (other) => other.inflate(0.5).contains(Offset(x + .5, y + .5)),
              )) {
                continue;
              }
              final behind = pixel(x, y);
              worst = math.min(worst, _contrast(_over(ink, behind), behind));
            }
          }
          for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
            for (final x in [rect.left.floor() - 1, rect.right.ceil()]) {
              final behind = pixel(x, y);
              worst = math.min(worst, _contrast(_over(ink, behind), behind));
            }
          }
          expect(
            worst,
            greaterThanOrEqualTo(4.5),
            reason: 'The $label on the $kind photo, ${brightness.name} mode.',
          );
        }
      });
    }
  }
}
