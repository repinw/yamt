import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';

/// Scrolls the diary so that a meal time that opens in place is wholly in
/// the visible part: the part of the scrolling page that the home bar does
/// not cover.
///
/// The scroll follows the opening: the list grows while it opens, so every
/// tick sets the offset itself, kept inside the extent the list has reached
/// by then. An `animateTo` would end at the first tick that passes the old
/// extent. A touch anywhere stops the scroll, so it never fights a finger.
class DiaryMealUnfoldScroll {
  /// Creates the scroll, ticking with [vsync].
  new(TickerProvider vsync) {
    _controller = AnimationController(
      vsync: vsync,
      duration: AppMealView.unfold,
    )..addListener(_tick);
  }

  late final AnimationController _controller;
  ScrollPosition? _position;
  double _from = 0;
  double _to = 0;
  var _listening = false;

  /// Scrolls the meal block [context] belongs to into view once it has grown
  /// to [finalHeight]. Does nothing when it is wholly in view already.
  void reveal(BuildContext context, {required double finalHeight}) {
    final box = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    if (box is! RenderBox || !box.hasSize || scrollable == null) {
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) {
      return;
    }
    final position = scrollable.position;
    // The page's bottom padding is the measured home bar and its fade; one
    // row of air stays free below the last row, as it does at the end of the
    // diary.
    final visible =
        position.viewportDimension -
        homeShellPageBottomPadding(context) -
        AppSizes.minTapTarget;
    // The offset that puts the block's top at the top of the viewport.
    final top = viewport.getOffsetToReveal(box, 0).offset;
    // A block that fits scrolls as little as it takes; a taller one puts its
    // heading a little below the top.
    final target = finalHeight <= visible
        ? position.pixels.clamp(top + finalHeight - visible, top)
        : top - AppSpacing.md;
    if (target == position.pixels) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
      return;
    }
    _position = position;
    _from = position.pixels;
    _to = target;
    if (!_listening) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
      _listening = true;
    }
    _controller.forward(from: 0);
  }

  /// Stops a running scroll where it is.
  void stop() {
    _controller.stop();
    if (_listening) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
      _listening = false;
    }
  }

  /// Releases the scroll; call it from `dispose`.
  void dispose() {
    stop();
    _controller.dispose();
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      stop();
    }
  }

  void _tick() {
    final position = _position;
    if (position == null || !position.hasPixels) {
      return;
    }
    final t = Curves.easeInOutCubic.transform(_controller.value);
    position.jumpTo(
      (_from + (_to - _from) * t).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    if (_controller.isCompleted) {
      stop();
    }
  }
}
