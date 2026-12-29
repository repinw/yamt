import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Sharp enough to read, and small enough to send.
const _screenshotPixelRatio = 2.0;

/// Marks the page behind the side menu, so "Diese Seite" can show the page
/// without the menu.
class FeedbackPageBoundary extends StatelessWidget {
  /// Creates the boundary around the page [child].
  const new({required this.child, super.key});

  static final GlobalKey _pageKey = GlobalKey(debugLabel: 'feedback-page');

  /// The page.
  final Widget child;

  /// A PNG of the page as it is on the screen, or null without a page.
  static Future<Uint8List?> capture() => captureBoundary(_pageKey);

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: _pageKey, child: child);
}

/// A PNG of the [RepaintBoundary] with the key [boundary], or null when it is
/// not on the screen.
Future<Uint8List?> captureBoundary(GlobalKey boundary) async {
  final render = boundary.currentContext?.findRenderObject();
  if (render is! RenderRepaintBoundary) return null;
  final image = await render.toImage(pixelRatio: _screenshotPixelRatio);
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
