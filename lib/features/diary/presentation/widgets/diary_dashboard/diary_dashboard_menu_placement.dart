import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

/// Where the menu of a tile stands: on the side of the tile that faces the
/// middle of the visible page. The menu follows its tile; this says on which
/// side and how far it is moved from the tile's edge.
typedef DiaryMenuPlace = ({
  /// Whether the menu stands below its tile, its arrow pointing up.
  bool below,

  /// Distance of the menu's left edge from the tile's left edge.
  double dx,

  /// How far the menu is moved along the page, away from the gap that it
  /// keeps from the tile's edge, to stay on the page.
  double shift,

  /// Width of the menu.
  double width,

  /// Distance of the arrow's middle from the menu's left edge.
  double arrow,

  /// How far the page scrolls down, negative up, to make the menu fit on its
  /// side of the tile; 0 when it fits or the page cannot scroll that far.
  double scroll,
});

/// Gap between a tile and its menu.
const double diaryMenuDistance = AppDashboard.frameGap + AppDashboard.menuGap;

/// Height of a menu at the normal text size, with its arrow; the menu grows
/// with the text, and [DiaryMenuMeasure] reads its real height once it
/// stands.
const double diaryMenuMinHeight =
    AppDashboard.menuArrow +
    AppDashboard.menuTitleMinHeight +
    AppDashboard.menuActionMinHeight;

/// Places the menu of [tile], [height] high with its arrow, in the [board],
/// the dashboard's box, all in global coordinates. The visible page runs from
/// [pageTop], under the page header, to [pageBottom]. Its middle lies between
/// [headerBottom], the lower edge of the day label, and [pageBottom].
///
/// The menu stands below a tile whose centre is in the upper half of the
/// page, middle included, and above any other. It stays on the page: when
/// it does not fit on one side it takes the other side. When it fits on
/// neither, the page scrolls just far enough, by at most [reachDown] down or
/// [reachUp] up, that it fits on the side toward the middle, else on the
/// other; where the page cannot scroll that far the menu is moved onto the
/// page.
DiaryMenuPlace placeDiaryMenu({
  required Rect tile,
  required Rect board,
  required double pageTop,
  required double headerBottom,
  required double pageBottom,
  required double height,
  double reachUp = 0,
  double reachDown = 0,
}) {
  const edge = AppDashboard.menuRadius + AppDashboard.menuArrow;
  final width = math.min(AppDashboard.menuWidth, board.width);
  final left = (tile.center.dx - width / 2).clamp(
    board.left,
    board.right - width,
  );
  final belowTop = tile.bottom + diaryMenuDistance;
  final aboveTop = tile.top - diaryMenuDistance - height;
  bool fits(double top) => top >= pageTop && top + height <= pageBottom;
  final upper = tile.center.dy <= (headerBottom + pageBottom) / 2;
  double onPage(double top) =>
      top.clamp(pageTop, math.max(pageTop, pageBottom - height)) - top;
  bool reachable(double shift) => shift <= reachUp && -shift <= reachDown;
  var below = fits(belowTop) == fits(aboveTop) ? upper : fits(belowTop);
  var scroll = 0.0;
  if (!fits(belowTop) && !fits(aboveTop)) {
    final middle = upper ? belowTop : aboveTop;
    final other = upper ? aboveTop : belowTop;
    if (reachable(onPage(middle))) {
      scroll = -onPage(middle);
    } else if (reachable(onPage(other))) {
      below = !upper;
      scroll = -onPage(other);
    }
  }
  final natural = below ? belowTop : aboveTop;
  return (
    below: below,
    dx: left - tile.left,
    shift: onPage(natural),
    width: width,
    arrow: (tile.center.dx - left).clamp(edge, width - edge),
    scroll: scroll,
  );
}

/// Measures where the menu of a tile stands, after the frame that laid the
/// tile out, again once the tiles have slid to their cells, and whenever the
/// page scrolls: the side it stands on depends on where the tile is on the
/// page.
class DiaryMenuMeasure {
  /// Creates the measure, which asks for tile rectangles and tells when the
  /// place changed.
  new({required this.rectOf, required this.onChanged});

  /// Key of the dashboard's box, which the menu stays inside.
  final GlobalKey boardKey = GlobalKey();

  /// Key of the menu, which tells how high it stands.
  final GlobalKey menuKey = GlobalKey();

  /// The global rectangle of the tile with an id, or null when it is not on
  /// screen.
  final Rect? Function(String id) rectOf;

  /// The place changed.
  final VoidCallback onChanged;

  /// Where the menu stands; null until it is measured.
  DiaryMenuPlace? place;

  ScrollableState? _scrollable;
  RenderBox? _label;
  String? _tile;
  bool _queued = false;
  String? _arranged;
  bool _arrange = false;
  Timer? _settled;

  /// The scrollable page, whose scrolling the measure follows.
  ScrollableState? get scrollable => _scrollable;

  set scrollable(ScrollableState? scrollable) {
    _scrollable?.position.removeListener(_measure);
    _scrollable = scrollable?..position.addListener(_measure);
  }

  /// Measures the menu of tile [id], which is open; null when no menu is
  /// open. The dashboard calls it with every build: the menu is placed again,
  /// but only a menu that opens, or opens on another tile, waits for the
  /// tiles to settle and scrolls the page.
  void follow(String? id) {
    if (id != _tile) {
      _tile = id;
      if (id == null) {
        _label = null;
        _arranged = null;
      }
      _settled?.cancel();
      _settled = id == null
          ? null
          : Timer(AppDashboard.reflow, () {
              _arrange = _arranged != id;
              _arranged = id;
              _measure();
            });
    }
    _measure();
  }

  /// Forgets [place], because another tile is selected.
  void reset() => place = null;

  /// Stops measuring.
  void dispose() {
    _settled?.cancel();
    scrollable = null;
  }

  void _measure() {
    if (_queued || _tile == null) return;
    _queued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      final id = _tile;
      final tile = id == null ? null : rectOf(id);
      final board = boardKey.currentContext?.findRenderObject();
      final viewport = _scrollable?.context.findRenderObject();
      if (tile == null ||
          board is! RenderBox ||
          viewport is! RenderBox ||
          !board.hasSize ||
          !viewport.hasSize) {
        return;
      }
      final next = _place(board, viewport, tile);
      if (_arrange) {
        _arrange = false;
        if (next.scroll != 0) _scrollBy(next.scroll);
      }
      if (next != place) {
        place = next;
        onChanged();
      }
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  /// Scrolls the page by [delta] once, as the menu opens on a tile and the
  /// tiles stand still; a page that the user scrolls later stays as it is.
  void _scrollBy(double delta) {
    final position = _scrollable!.position;
    unawaited(
      position.animateTo(
        position.pixels + delta,
        duration: AppDashboard.reflow,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  /// The page is the part of [viewport] above the edit bar, which the home
  /// shell draws over the bottom of the viewport.
  DiaryMenuPlace _place(RenderBox board, RenderBox viewport, Rect tile) {
    final top = viewport.localToGlobal(Offset.zero).dy;
    var bottom = top + viewport.size.height;
    final bar = DiaryDashboardKeys.editBar.currentContext?.findRenderObject();
    if (bar is RenderBox && bar.hasSize) {
      bottom = math.min(bottom, bar.localToGlobal(Offset.zero).dy);
    }
    final label = _labelBox();
    final position = _scrollable!.position;
    final menu = menuKey.currentContext?.findRenderObject();
    return placeDiaryMenu(
      tile: tile,
      board: board.localToGlobal(Offset.zero) & board.size,
      pageTop: top,
      headerBottom: label == null
          ? top
          : label.localToGlobal(Offset(0, label.size.height)).dy,
      pageBottom: bottom,
      // A menu that does not stand yet is as high as at the normal text size.
      height: menu is RenderBox && menu.hasSize
          ? menu.size.height
          : diaryMenuMinHeight,
      reachUp: position.pixels - position.minScrollExtent,
      reachDown: position.maxScrollExtent - position.pixels,
    );
  }

  /// The day label of the page header, found once while a menu is open.
  RenderBox? _labelBox() {
    if (_label?.attached ?? false) return _label;
    RenderBox? found;
    void visit(Element element) {
      if (found != null) return;
      if (element.widget.key == DiaryDayNavigatorKeys.label) {
        final box = element.renderObject;
        if (box is RenderBox && box.hasSize) found = box;
        return;
      }
      element.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return _label = found;
  }
}
