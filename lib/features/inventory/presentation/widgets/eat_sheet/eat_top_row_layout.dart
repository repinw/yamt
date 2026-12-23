import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/arranged_render_box_mixin.dart';
import 'package:yamt/core/widgets/measure_only.dart';

/// Lays out the top row of the eat page: the close button at the left, the
/// day and meal control, and the plan button at the right. The control stands
/// right before the plan button, or with `whenAtStart` beside the close
/// button.
///
/// The plan button sits in the row of the control when both fit, else
/// right-aligned under it. The close button is centered on the first row, so
/// it stays level with the control when that wraps to several lines. With
/// `planHidden` the plan button keeps its place but is neither shown nor
/// tapped, so the row keeps its height.
///
/// Intrinsic sizes are not provided, because the parent never asks for them.
/// The layout runs left to right only, which is enough for German and English.
class EatTopRowLayout extends MultiChildRenderObjectWidget {
  /// Creates the top row.
  new({
    required Widget close,
    required Widget when,
    Widget? plan,
    bool planHidden = false,
    this.whenAtStart = false,
    super.key,
  }) : super(
         children: [
           close,
           when,
           if (plan case final plan?)
             if (planHidden) MeasureOnly(child: plan) else plan,
         ],
       );

  /// Whether the day and meal control stands beside the close button, not at
  /// the right.
  final bool whenAtStart;

  @override
  RenderBox createRenderObject(BuildContext context) =>
      _RenderEatTopRow(whenAtStart);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderEatTopRow).whenAtStart = whenAtStart;
  }
}

class _Arrangement {
  const new({
    required this.size,
    required this.close,
    required this.when,
    required this.plan,
  });

  final Size size;
  final Offset close;
  final Offset when;
  final Offset plan;
}

class _RenderEatTopRow extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        ArrangedRenderBoxMixin {
  new(this._whenAtStart);

  bool _whenAtStart;

  bool get whenAtStart => _whenAtStart;

  set whenAtStart(bool value) {
    if (value == _whenAtStart) return;
    _whenAtStart = value;
    markNeedsLayout();
  }

  RenderBox get _close => firstChild!;
  RenderBox get _when => childAfter(_close)!;
  RenderBox? get _plan => childAfter(_when);

  @override
  Size arrangedSize(BoxConstraints constraints, ChildLayouter layoutChild) =>
      _arrange(constraints, layoutChild).size;

  @override
  void performLayout() {
    final arrangement = _arrange(constraints, ChildLayoutHelper.layoutChild);
    _dataOf(_close).offset = arrangement.close;
    _dataOf(_when).offset = arrangement.when;
    if (_plan case final plan?) {
      _dataOf(plan).offset = arrangement.plan;
    }
    size = arrangement.size;
  }

  ContainerBoxParentData<RenderBox> _dataOf(RenderBox child) =>
      child.parentData! as ContainerBoxParentData<RenderBox>;

  _Arrangement _arrange(BoxConstraints constraints, ChildLayouter measure) {
    final width = constraints.maxWidth;
    final close = measure(_close, const BoxConstraints());
    final free = BoxConstraints(maxWidth: math.max(0, width - close.width));
    final when = measure(_when, free);
    final planBox = _plan;
    final plan = planBox == null ? Size.zero : measure(planBox, free);
    const gap = AppSpacing.xs;
    final sideBySide =
        planBox != null && when.width + gap + plan.width <= free.maxWidth;
    final firstRow = math.max(
      math.max(close.height, when.height),
      sideBySide ? plan.height : 0.0,
    );
    final planBelow = planBox != null && !sideBySide;
    final height = planBelow ? firstRow + plan.height : firstRow;
    final planLeft = width - plan.width;
    return _Arrangement(
      size: constraints.constrain(Size(width, height)),
      close: Offset(0, (firstRow - close.height) / 2),
      when: Offset(
        whenAtStart
            ? close.width
            : sideBySide
            ? planLeft - gap - when.width
            : width - when.width,
        (firstRow - when.height) / 2,
      ),
      plan: Offset(
        planLeft,
        planBelow ? firstRow : (firstRow - plan.height) / 2,
      ),
    );
  }
}
