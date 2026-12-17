// Pixels of the screen for the acceptance tests of the tile edit mode
// (#1061): a test that must say "clearly dimmed" or "contrasts" reads the
// drawn colours, since no widget holds that number as a requirement.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The drawn screen, one logical pixel per image pixel (the shot is taken at
/// the view's device pixel ratio and scaled back to logical size).
class ScreenShot {
  new(this._data, this.width, this.height);

  final ByteData _data;

  /// Width in logical pixels.
  final int width;

  /// Height in logical pixels.
  final int height;

  /// The relative luminance 0..1 of the colour at the logical point ([x],
  /// [y]).
  double luminanceAt(double x, double y) {
    final px = x.round().clamp(0, width - 1);
    final py = y.round().clamp(0, height - 1);
    final i = (py * width + px) * 4;
    double lin(int v) {
      final c = v / 255;
      return c <= 0.03928
          ? c / 12.92
          : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * lin(_data.getUint8(i)) +
        0.7152 * lin(_data.getUint8(i + 1)) +
        0.0722 * lin(_data.getUint8(i + 2));
  }

  /// The mean luminance over [rect], sampled on a grid of about 3 px.
  double meanLuminance(Rect rect) {
    var sum = 0.0;
    var count = 0;
    for (var y = rect.top + 1; y < rect.bottom - 1; y += 3) {
      for (var x = rect.left + 1; x < rect.right - 1; x += 3) {
        sum += luminanceAt(x, y);
        count += 1;
      }
    }
    return count == 0 ? 0 : sum / count;
  }

  /// Like [meanLuminance], but leaves out the points inside [hole] (for
  /// example an open menu over a tile). Null when nothing is left.
  double? meanLuminanceOutside(Rect rect, Rect hole) {
    var sum = 0.0;
    var count = 0;
    for (var y = rect.top + 1; y < rect.bottom - 1; y += 3) {
      for (var x = rect.left + 1; x < rect.right - 1; x += 3) {
        if (hole.contains(Offset(x, y))) {
          continue;
        }
        sum += luminanceAt(x, y);
        count += 1;
      }
    }
    return count == 0 ? null : sum / count;
  }
}

/// Draws the whole screen once and returns its pixels.
Future<ScreenShot> takeScreenShot(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.size;
  final shot = await tester.runAsync(() async {
    // The layer lives in physical pixels; the harness runs at a device pixel
    // ratio above 1, so take all of it and scale it down to logical size.
    final dpr = tester.view.devicePixelRatio;
    final image = await layer.toImage(
      Offset.zero & (size * dpr),
      pixelRatio: 1 / dpr,
    );
    final data = await image.toByteData();
    final result = ScreenShot(data!, image.width, image.height);
    image.dispose();
    return result;
  });
  return shot!;
}

/// The contrast ratio of two relative luminances (1 = none, 21 = black on
/// white).
double contrastRatio(double a, double b) {
  final hi = math.max(a, b);
  final lo = math.min(a, b);
  return (hi + 0.05) / (lo + 0.05);
}
