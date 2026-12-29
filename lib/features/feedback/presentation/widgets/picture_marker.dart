// Copied from `feedback` 3.2.0, lib/src/painter.dart
//   Copyright 2021 Jonas Uekötter, Apache License 2.0
//   (assets/licenses/feedback-Apache-2.0.txt)
// which in turn very likely comes from `painter` 2.0.0
//   Copyright 2021 Eric Prokop und Nils Wieler Hard- und Softwareentwicklung
//   GbR, Tomasz Marzeion, BSD 2-Clause
//   (assets/licenses/painter-BSD-2-Clause.txt)
//
// Changed for yamt: draws on a given picture instead of the running app, in
// the pixels of that picture; blacks out rectangles besides drawing lines;
// renders the result; no thickness, clear or step count.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/redaction_color.dart';

/// What a drag on the picture draws.
enum PictureMarkTool {
  /// A free line.
  line,

  /// A black bar over the dragged area.
  redact,
}

/// Width of a line as a share of the picture's shorter side.
const _lineWidthShare = 0.012;

/// Holds the marks on one picture, in the pixels of that picture.
class PictureMarkerController extends ChangeNotifier {
  /// Creates a controller for [image]; lines are drawn in [lineColor].
  new({required this.image, required this.lineColor});

  /// The picture below the marks. The controller disposes it.
  final ui.Image image;

  /// The color of the lines.
  final Color lineColor;

  final _marks = <_Mark>[];
  bool _inDrag = false;

  PictureMarkTool _tool = PictureMarkTool.line;

  /// What the next drag draws.
  PictureMarkTool get tool => _tool;
  set tool(PictureMarkTool tool) {
    _tool = tool;
    notifyListeners();
  }

  /// Whether there is a mark to take back.
  bool get canUndo => !_inDrag && _marks.isNotEmpty;

  /// The size of the picture in pixels.
  Size get size => Size(image.width.toDouble(), image.height.toDouble());

  /// Takes back the last mark.
  void undo() {
    if (!canUndo) return;
    _marks.removeLast();
    notifyListeners();
  }

  /// Starts a mark at [point].
  void start(Offset point) {
    if (_inDrag) return;
    _inDrag = true;
    _marks.add(switch (_tool) {
      PictureMarkTool.line => _Line(
        Path()..moveTo(point.dx, point.dy),
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.shortestSide * _lineWidthShare
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      ),
      PictureMarkTool.redact => _Bar(point),
    });
    notifyListeners();
  }

  /// Draws the running mark on to [point].
  void update(Offset point) {
    if (!_inDrag) return;
    _marks.last.extendTo(point);
    notifyListeners();
  }

  /// Ends the running mark.
  void end() {
    _inDrag = false;
    notifyListeners();
  }

  /// Draws the picture with its marks. Bars lie above lines, whatever came
  /// first, so nothing shows through them.
  void draw(Canvas canvas) {
    canvas.drawImage(image, Offset.zero, Paint());
    for (final line in _marks.whereType<_Line>()) {
      line.draw(canvas);
    }
    for (final bar in _marks.whereType<_Bar>()) {
      bar.draw(canvas);
    }
  }

  /// The picture with its marks burned in, as a PNG.
  Future<Uint8List> render() async {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder)..clipRect(Offset.zero & size));
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(image.width, image.height);
    picture.dispose();
    try {
      final bytes = await rendered.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      rendered.dispose();
    }
  }

  @override
  void dispose() {
    image.dispose();
    super.dispose();
  }
}

sealed class _Mark {
  void extendTo(Offset point);

  void draw(Canvas canvas);
}

class _Line extends _Mark {
  new(this._path, this._paint);

  final Path _path;
  final Paint _paint;

  @override
  void extendTo(Offset point) => _path.lineTo(point.dx, point.dy);

  @override
  void draw(Canvas canvas) => canvas.drawPath(_path, _paint);
}

class _Bar extends _Mark {
  new(this._from) : _to = _from;

  final Offset _from;
  Offset _to;

  @override
  void extendTo(Offset point) => _to = point;

  @override
  void draw(Canvas canvas) {
    final area = Rect.fromPoints(_from, _to);
    // Whole pixels without a soft edge, so no pixel is only half covered.
    canvas.drawRect(
      Rect.fromLTRB(
        area.left.floorToDouble(),
        area.top.floorToDouble(),
        area.right.ceilToDouble(),
        area.bottom.ceilToDouble(),
      ),
      Paint()
        ..color = redactionColor
        ..isAntiAlias = false,
    );
  }
}

/// Shows the picture of [controller] and draws on it where the user drags.
class PictureMarker extends StatelessWidget {
  /// Creates the drawing area.
  const new({required this.controller, super.key});

  /// Holds the picture and its marks.
  final PictureMarkerController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: controller.size.aspectRatio,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = controller.size.width / constraints.maxWidth;
            return GestureDetector(
              onPanStart: (drag) =>
                  controller.start(drag.localPosition * scale),
              onPanUpdate: (drag) =>
                  controller.update(drag.localPosition * scale),
              onPanEnd: (_) => controller.end(),
              onPanCancel: controller.end,
              child: DecoratedBox(
                // Shows where a dark picture ends on the dark page.
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: ClipRect(
                  child: CustomPaint(
                    size: Size.infinite,
                    willChange: true,
                    painter: _MarkerPainter(controller),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MarkerPainter extends CustomPainter {
  new(this._controller) : super(repaint: _controller);

  final PictureMarkerController _controller;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _controller.size.width);
    _controller.draw(canvas);
  }

  @override
  bool shouldRepaint(_MarkerPainter oldDelegate) =>
      oldDelegate._controller != _controller;
}
