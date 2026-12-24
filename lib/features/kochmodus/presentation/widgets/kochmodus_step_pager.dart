import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The steps of the guide side by side: a swipe drags the step with the finger
/// and "Nächster Schritt" or "Zurück" slides to the neighbour. A jump over
/// steps changes at once, and so does everything on a phone whose animations
/// are off.
class KochmodusStepPager extends StatefulWidget {
  /// Creates the pages of [count] steps showing the step [index].
  const new({
    required this.index,
    required this.count,
    required this.onSwiped,
    required this.builder,
    super.key,
  });

  /// The step shown, counted from 0.
  final int index;

  /// How many steps there are.
  final int count;

  /// Opens the step a swipe led to.
  final ValueChanged<int> onSwiped;

  /// Builds the step at an index.
  final Widget Function(int index) builder;

  @override
  State<KochmodusStepPager> createState() => _KochmodusStepPagerState();
}

class _KochmodusStepPagerState extends State<KochmodusStepPager> {
  late final PageController _pages = PageController(
    initialPage: widget.index,
    keepPage: false,
  );
  // Whether a finger moves the pages; a slide of its own reports nothing.
  bool _dragged = false;

  @override
  void didUpdateWidget(KochmodusStepPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index || !_pages.hasClients) return;
    // A swipe brought the page there already.
    if (_pages.page == widget.index) return;
    _dragged = false;
    if ((widget.index - oldWidget.index).abs() > 1 ||
        MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(widget.index);
      return;
    }
    // Started while building, so the slide counts from this frame on.
    unawaited(
      _pages.animateToPage(
        widget.index,
        duration: AppDurations.cookStepSlide,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  // A step reached by the finger opens once the page rests on it. The pages'
  // notifications stop here; those of the step's own scrolling go on.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is ScrollStartNotification) {
      _dragged = _dragged || notification.dragDetails != null;
    } else if (notification is ScrollEndNotification && _dragged) {
      _dragged = false;
      final page = _pages.page?.round();
      if (page != null && page != widget.index) widget.onSwiped(page);
    }
    return true;
  }

  // With animations off the pages do not follow the finger; a fling changes
  // the step at once.
  void _flung(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < kMinFlingVelocity) return;
    final next = velocity < 0 ? widget.index + 1 : widget.index - 1;
    if (next >= 0 && next < widget.count) widget.onSwiped(next);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: still ? _flung : null,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: PageView.builder(
          controller: _pages,
          physics: still ? const NeverScrollableScrollPhysics() : null,
          itemCount: widget.count,
          itemBuilder: (context, index) => widget.builder(index),
        ),
      ),
    );
  }
}
