import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The copy of a lifted row that follows the finger up and down above the
/// page and scrolls the page at its edges.
class DiaryRowDragCopy {
  /// Key of the copy.
  static const key = Key('diary_row_drag_copy');

  OverlayEntry? _entry;
  EdgeDraggingAutoScroller? _scroller;
  Rect _rect = Rect.zero;
  Offset _grab = Offset.zero;
  double _bottomInset = 0;

  /// Where the finger is, in global coordinates.
  Offset get pointer => _pointer;
  Offset _pointer = Offset.zero;

  /// Shows [child] as the copy of the row at [rect], held at [pointer], both
  /// in global coordinates. [onScrolled] hears of each scroll of the page
  /// under it.
  void show(
    BuildContext context, {
    required Rect rect,
    required Offset pointer,
    required double bottomInset,
    required VoidCallback onScrolled,
    required Widget child,
  }) {
    remove();
    _rect = rect;
    _pointer = pointer;
    _grab = pointer - rect.topLeft;
    _bottomInset = bottomInset;
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    _scroller = scrollable == null
        ? null
        : EdgeDraggingAutoScroller(
            scrollable,
            velocityScalar: AppDashboard.autoScrollVelocity,
            onScrollViewScrolled: () {
              // The scroller only goes on with a target it gets again.
              _scroll();
              onScrolled();
            },
          );
    final overlay = Overlay.of(context, rootOverlay: true);
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    final entry = OverlayEntry(
      builder: (_) {
        final box = overlay.context.findRenderObject() as RenderBox?;
        if (box == null) {
          return const SizedBox.shrink();
        }
        final origin = box.globalToLocal(
          Offset(_rect.left, _pointer.dy - _grab.dy),
        );
        // Held at its lower end, so words above the row do not push the row
        // away from the finger.
        return Positioned(
          left: origin.dx - AppSpacing.xs,
          bottom: box.size.height - origin.dy - _rect.height - AppSpacing.xs,
          width: _rect.width + AppSpacing.xs * 2,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: themes.wrap(_CopyCard(key: key, child: child)),
            ),
          ),
        );
      },
    );
    _entry = entry;
    overlay.insert(entry);
  }

  /// Moves the copy with the finger at [pointer].
  void follow(Offset pointer) {
    _pointer = pointer;
    _entry?.markNeedsBuild();
    _scroll();
  }

  void _scroll() {
    final scroller = _scroller;
    if (scroller == null) {
      return;
    }
    final height = math.min(
      _rect.height + _bottomInset,
      scroller.scrollable.position.viewportDimension,
    );
    scroller.startAutoScrollIfNecessary(
      (_pointer - _grab) & Size(_rect.width, height),
    );
  }

  /// Drops the copy and stops the scrolling.
  void remove() {
    _scroller?.stopAutoScroll();
    _scroller = null;
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
  }
}

class _CopyCard extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: colors.onSurface),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: child,
      ),
    );
  }
}
