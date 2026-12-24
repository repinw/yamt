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
  // Whether a finger moved the pages since their last slide of their own,
  // which reports nothing.
  bool _dragged = false;
  // Whether that finger is still on them.
  bool _held = false;
  // The step the finger led to, until the pager is rebuilt with it.
  int? _swipedTo;

  @override
  void didUpdateWidget(KochmodusStepPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index || !_pages.hasClients) return;
    final swiped = _swipedTo == widget.index;
    _swipedTo = null;
    // The finger's own slide leads there: it goes on undisturbed.
    if (swiped) return;
    _dragged = _held = false;
    if ((widget.index - oldWidget.index).abs() > 1 ||
        MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(widget.index);
      return;
    }
    // Started while building, so the slide counts from this frame on.
    _pages.animateToPage(
      widget.index,
      duration: AppDurations.cookStepSlide,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  // A step reached by the finger opens as soon as the finger is up and the
  // pages slide on, else once they rest on a step. The pages' notifications
  // stop here; those of the step's own scrolling go on.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    // A touch that stops a slide is a drag too, also without moving.
    if (notification case ScrollStartNotification(dragDetails: _?)) {
      _dragged = _held = true;
    } else if (notification
        case ScrollUpdateNotification(
          dragDetails: null,
          :final scrollDelta?,
          :final metrics,
        )
        when _held) {
      _held = false;
      // The first move without the finger: where it let go and which way the
      // pages go tell the step they will rest on, as their physics do.
      final from = (metrics.pixels - scrollDelta) / metrics.viewportDimension;
      _open((from + scrollDelta.sign / 2).round());
    } else if (notification is ScrollEndNotification && _dragged) {
      _held = false;
      // Also sent when a finger stops a slide halfway: that is no step.
      final page = _pages.page;
      if (page != null && page == page.roundToDouble()) _open(page.round());
    }
    return true;
  }

  void _open(int step) {
    final to = step.clamp(0, widget.count - 1);
    if (to == widget.index) return;
    _swipedTo = to;
    widget.onSwiped(to);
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
