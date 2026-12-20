import 'package:flutter/rendering.dart';

/// The shared plumbing of a render box that arranges its children in one pass.
///
/// The box measures and places its children in [arrangedSize] alone. Layout
/// and dry layout both run it, so they cannot drift apart. The box reports no
/// baseline, and its children paint and take hits in their order.
mixin ArrangedRenderBoxMixin
    on
        RenderBox,
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  /// The size of the box under [constraints], with every child measured by
  /// [layoutChild].
  Size arrangedSize(BoxConstraints constraints, ChildLayouter layoutChild);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = MultiChildLayoutParentData();
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      arrangedSize(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => null;

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
