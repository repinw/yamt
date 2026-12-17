import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [child] as wide as the space, minus [inset] on both sides, and
/// scales it down when it is higher than the space.
///
/// A [FittedBox] scales the child at the width it is given, so the scaled
/// child is narrower than the space and its side padding grows. This lays the
/// child out at the width that, scaled, fills the space: the child's edges
/// and its content stand on screen where they would without a scale, and
/// [inset] stays [inset] on screen.
class DiaryDashboardFitHeight extends SingleChildRenderObjectWidget {
  /// Creates the scaler around [child].
  const new({required super.child, this.inset = 0, super.key});

  /// Space kept free at the left and the right, not scaled.
  final double inset;

  @override
  RenderBox createRenderObject(BuildContext context) =>
      _RenderFitHeight(inset);

  @override
  void updateRenderObject(BuildContext context, RenderBox renderObject) {
    (renderObject as _RenderFitHeight).inset = inset;
  }
}

class _RenderFitHeight extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  new(this._inset);

  double _inset;
  double _scale = 1;

  double get inset => _inset;

  set inset(double value) {
    if (value == _inset) {
      return;
    }
    _inset = value;
    markNeedsLayout();
  }

  /// Lays the child out for [constraints]; returns the scale and the size.
  (double, Size) _fit(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth - 2 * _inset;
    var size = layoutChild(child!, BoxConstraints.tightFor(width: width));
    var scale = 1.0;
    if (size.height > constraints.maxHeight) {
      scale = constraints.maxHeight / size.height;
      // The height does not depend on the width, so one more pass at the
      // wider layout width keeps it.
      size = layoutChild(child!, BoxConstraints.tightFor(width: width / scale));
    }
    return (
      scale,
      constraints.constrain(Size(constraints.maxWidth, size.height * scale)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _fit(constraints, ChildLayoutHelper.dryLayoutChild).$2;

  @override
  void performLayout() {
    final (scale, fitted) = _fit(constraints, ChildLayoutHelper.layoutChild);
    _scale = scale;
    size = fitted;
  }

  Matrix4 get _transform => Matrix4.translationValues(_inset, 0, 0)
    ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) {
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) {
      return false;
    }
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) =>
          child.hitTest(result, position: position),
    );
  }
}
