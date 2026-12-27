import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/arranged_render_box_mixin.dart';

/// Lays out the buttons of the recipe head: back at the left and the actions
/// at the right in one row while they stay apart, else the actions
/// right-aligned in a second row under it, so their words stay whole.
///
/// Intrinsic sizes are not provided, because the parent never asks for them.
/// The layout runs left to right only, which is enough for German and English.
class RecipeHeadBarLayout extends MultiChildRenderObjectWidget {
  /// Creates the bar.
  new({required Widget back, required Widget actions, super.key})
    : super(children: [back, actions]);

  @override
  RenderBox createRenderObject(BuildContext context) => _RenderRecipeHeadBar();
}

class _RenderRecipeHeadBar extends RenderBox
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
  RenderBox get _back => firstChild!;
  RenderBox get _actions => childAfter(_back)!;

  @override
  Size arrangedSize(BoxConstraints constraints, ChildLayouter layoutChild) =>
      _arrange(constraints, layoutChild).size;

  @override
  void performLayout() {
    final arrangement = _arrange(constraints, ChildLayoutHelper.layoutChild);
    _dataOf(_back).offset = arrangement.back;
    _dataOf(_actions).offset = arrangement.actions;
    size = arrangement.size;
  }

  ContainerBoxParentData<RenderBox> _dataOf(RenderBox child) =>
      child.parentData! as ContainerBoxParentData<RenderBox>;

  ({Size size, Offset back, Offset actions}) _arrange(
    BoxConstraints constraints,
    ChildLayouter measure,
  ) {
    final width = constraints.maxWidth;
    final back = measure(_back, const BoxConstraints());
    // As wide as their words are in one row.
    var actions = measure(_actions, const BoxConstraints());
    // Back stands apart from the actions, never against them.
    final beside = back.width + AppSpacing.xxxl + actions.width <= width;
    if (!beside) {
      actions = measure(_actions, BoxConstraints(maxWidth: width));
    }
    final firstRow = beside
        ? math.max(back.height, actions.height)
        : back.height;
    return (
      size: constraints.constrain(
        Size(width, beside ? firstRow : firstRow + actions.height),
      ),
      back: Offset(0, (firstRow - back.height) / 2),
      actions: Offset(
        width - actions.width,
        beside ? (firstRow - actions.height) / 2 : firstRow,
      ),
    );
  }
}
