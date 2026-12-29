import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Where the snack bar may stand: `height` is the distance of its lower edge
/// from the bottom of the screen, and `dock` what it grows out of there. Over
/// the bare keyboard and over a sheet it is null: the snack bar floats.
typedef AppSnackBarGround = ({double height, AppSnackBarDock? dock});

/// What a docked snack bar grows out of: `surface` is the colour of a bar that
/// is a surface of its own with round corners at the top, else null, and
/// `inset` the height of the system navigation, which the snack bar fills when
/// it stands at the edge of the screen.
typedef AppSnackBarDock = ({Color? surface, double inset});

/// Marks [child] as a bar or button that is fixed at the bottom of a page, so
/// the snack bar grows out of its top edge and never covers it.
///
/// Put it around the whole bar with its safe area. A bottom sheet needs none:
/// [appSnackBarGround] finds it.
class AppSnackBarFloor extends StatefulWidget {
  /// Marks [child].
  const new({
    required this.child,
    this.surface,
    this.gap = 0,
    this.enabled = true,
    super.key,
  });

  /// The bar.
  final Widget child;

  /// The colour of a bar that is a surface of its own with round corners at
  /// the top; null for buttons that stand on the page.
  final Color? surface;

  /// The room that stays free above a bar that has none of its own at its
  /// top.
  final double gap;

  /// Whether the bar is in its place now, not hidden or moved aside.
  final bool enabled;

  @override
  State<AppSnackBarFloor> createState() => _AppSnackBarFloorState();
}

/// Every marked bar in the tree. Pages below the top one keep theirs, so
/// [appSnackBarGround] picks the ones that show.
final _floors = <_AppSnackBarFloorState>{};

class _AppSnackBarFloorState extends State<AppSnackBarFloor> {
  @override
  void initState() {
    super.initState();
    _floors.add(this);
  }

  @override
  void dispose() {
    _floors.remove(this);
    super.dispose();
  }

  /// The distance of the bar's top edge from the bottom of its page, or null
  /// while the bar does not show in [overlay].
  double? heightIn(OverlayState overlay) {
    if (!widget.enabled ||
        Overlay.maybeOf(context, rootOverlay: true) != overlay ||
        !TickerMode.valuesOf(context).enabled) {
      return null;
    }
    // A page in a tab shows only while the page around the tabs does too.
    ModalRoute<Object?>? page;
    for (
      var route = ModalRoute.of(context);
      route != null;
      route = ModalRoute.of(route.navigator!.context)
    ) {
      if (!route.isCurrent) {
        return null;
      }
      page = route;
    }
    // Measured in the page, so a page that slides in counts as in place.
    final ground = page?.subtreeContext?.findRenderObject();
    final bar = context.findRenderObject();
    if (ground is! RenderBox || bar is! RenderBox || !bar.hasSize) {
      return null;
    }
    return ground.size.height -
        bar.localToGlobal(Offset.zero, ancestor: ground).dy +
        widget.gap;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What stands at the bottom of the screen below [overlay] now: the highest
/// of the marked bars, an open bottom sheet, the keyboard, and the edge of the
/// screen. Call it after a frame.
AppSnackBarGround appSnackBarGround(OverlayState overlay) {
  final media = MediaQuery.of(overlay.context);
  final inset = media.viewPadding.bottom;
  final floating = math.max(
    media.viewInsets.bottom,
    _sheetHeight(_topRoute(overlay)),
  );
  AppSnackBarGround ground = floating > 0
      ? (height: math.max(inset, floating), dock: null)
      : (height: 0, dock: (surface: null, inset: inset));
  for (final floor in _floors) {
    final height = floor.heightIn(overlay);
    if (height != null && height > ground.height) {
      ground = (
        height: height,
        dock: (surface: floor.widget.surface, inset: 0),
      );
    }
  }
  return ground;
}

/// The route on top of [overlay]'s navigator.
Route<Object?>? _topRoute(OverlayState overlay) {
  final navigator = overlay.context.findAncestorStateOfType<NavigatorState>();
  Route<Object?>? top;
  // Only looks at the top route: true stops before anything is popped.
  navigator?.popUntil((route) {
    top = route;
    return true;
  });
  return top;
}

/// The height of [sheet] when it is a bottom sheet, else 0.
double _sheetHeight(Route<Object?>? sheet) {
  if (sheet is! ModalBottomSheetRoute<Object?>) {
    return 0;
  }
  var height = 0.0;
  void visit(Element element) {
    if (element.widget is! BottomSheet) {
      element.visitChildElements(visit);
      return;
    }
    if (element.findRenderObject() case final RenderBox box when box.hasSize) {
      height = box.size.height;
    }
  }

  sheet.subtreeContext?.visitChildElements(visit);
  return height;
}
