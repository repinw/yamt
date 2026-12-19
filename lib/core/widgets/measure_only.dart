import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A child that takes part in the layout but is never painted, hit-tested,
/// read by accessibility, focused, or found by widget tests.
class MeasureOnly extends SingleChildRenderObjectWidget {
  /// Creates a child that is only measured.
  new({required Widget child, super.key})
    : super(child: ExcludeFocus(child: child));

  @override
  SingleChildRenderObjectElement createElement() => _MeasureOnlyElement(this);

  @override
  RenderBox createRenderObject(BuildContext context) => _RenderMeasureOnly();
}

class _MeasureOnlyElement extends SingleChildRenderObjectElement {
  new(MeasureOnly super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {}
}

class _RenderMeasureOnly extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {}

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {}
}
