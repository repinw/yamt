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

/// Passes that lay the child out again at the widened width.
const _maxPasses = 4;

class _RenderFitHeight extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  new(this._inset);

  double _inset;
  double _scale = 1;
  double _left = 0;

  double get inset => _inset;

  set inset(double value) {
    if (value == _inset) {
      return;
    }
    _inset = value;
    markNeedsLayout();
  }

  /// Lays the child out for [constraints]; returns the scale, the left edge of
  /// the scaled child and the size; scale 0 means nothing fits and nothing is
  /// shown.
  ///
  /// The height of the child can depend on its width (a caption in a
  /// [FittedBox] grows with the field), so the child is laid out again at the
  /// widened width until the scaled child fits the height. When the passes run
  /// out, the scale is lowered to the height and the child, a little narrower
  /// than the space, stands centred.
  (double, double, Size) _fit(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth - 2 * _inset;
    final child = this.child;
    if (child == null || constraints.maxHeight <= 0 || width <= 0) {
      if (child != null) {
        layoutChild(child, BoxConstraints.tight(Size.zero));
      }
      return (0, 0, constraints.smallest);
    }
    var childSize = layoutChild(child, BoxConstraints.tightFor(width: width));
    var scale = 1.0;
    for (
      var pass = 0;
      pass < _maxPasses && childSize.height * scale > constraints.maxHeight;
      pass++
    ) {
      scale = constraints.maxHeight / childSize.height;
      childSize = layoutChild(
        child,
        BoxConstraints.tightFor(width: width / scale),
      );
    }
    if (childSize.height * scale > constraints.maxHeight) {
      scale = constraints.maxHeight / childSize.height;
    }
    return (
      scale,
      _inset + (width - childSize.width * scale) / 2,
      constraints.constrain(
        Size(constraints.maxWidth, childSize.height * scale),
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _fit(constraints, ChildLayoutHelper.dryLayoutChild).$3;

  @override
  void performLayout() {
    final (scale, left, fitted) = _fit(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    _scale = scale;
    _left = left;
    size = fitted;
  }

  Matrix4 get _transform => Matrix4.translationValues(_left, 0, 0)
    ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || _scale == 0) {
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
    if (child == null || _scale == 0) {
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
