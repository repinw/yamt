import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the words of a text whole: when its longest word is wider than the
/// space, the text is laid out as wide as that word and shown smaller, so
/// that it fits.
///
/// Unlike a `LayoutBuilder` it also works below an `IntrinsicHeight`.
class WholeWords extends SingleChildRenderObjectWidget {
  /// Wraps the text [child].
  const new({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeWords();
}

class _RenderWholeWords extends RenderProxyBox {
  /// How much smaller the child shows than it is laid out.
  double _scale = 1;

  /// The width the child needs in a space of [width].
  double _childWidth(double width) => math.max(
    width,
    child!.getMinIntrinsicWidth(double.infinity).ceilToDouble(),
  );

  double _scaleFor(double width) {
    final needed = _childWidth(width);
    return needed > width ? width / needed : 1;
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    if (!width.isFinite) return constraints;
    return BoxConstraints(maxWidth: _childWidth(width));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, child!.getMinIntrinsicHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, child!.getMaxIntrinsicHeight);

  double _intrinsicHeight(double width, double Function(double) measure) {
    if (!width.isFinite) return measure(width);
    return measure(_childWidth(width)) * _scaleFor(width);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childSize = child!.getDryLayout(_childConstraints(constraints));
    final scale = constraints.maxWidth.isFinite
        ? _scaleFor(constraints.maxWidth)
        : 1.0;
    return constraints.constrain(childSize * scale);
  }

  @override
  void performLayout() {
    child!.layout(_childConstraints(constraints), parentUsesSize: true);
    _scale = constraints.maxWidth.isFinite
        ? _scaleFor(constraints.maxWidth)
        : 1;
    size = constraints.constrain(child!.size * _scale);
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) =>
          super.hitTestChildren(result, position: position),
    );
  }
}
