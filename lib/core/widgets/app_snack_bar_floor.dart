import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Where the snack bar may stand: `height` is the distance of its lower edge
/// from the bottom of the screen, and `isMenu` whether the menu's frame is
/// there, on which it sits.
typedef AppSnackBarGround = ({double height, bool isMenu});

/// Marks [child] as a bar or button that is fixed at the bottom of a page, so
/// the snack bar stands above it and never covers it.
///
/// Put it around the whole bar with its safe area. A bottom sheet needs none:
/// [appSnackBarGround] finds it.
class AppSnackBarFloor extends StatefulWidget {
  /// Marks [child].
  const new({
    required this.child,
    this.isMenu = false,
    this.enabled = true,
    super.key,
  });

  /// The bar.
  final Widget child;

  /// Whether the bar is the menu in its frame.
  final bool isMenu;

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
        bar.localToGlobal(Offset.zero, ancestor: ground).dy;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What stands at the bottom of the screen below [overlay] now: the highest
/// of the marked bars, an open bottom sheet, the keyboard, and the system
/// navigation. Call it after a frame.
///
/// A dialog or menu over the page moves nothing at the bottom, so the card
/// keeps its [current] ground below it.
AppSnackBarGround appSnackBarGround(
  OverlayState overlay, {
  AppSnackBarGround? current,
}) {
  final media = MediaQuery.of(overlay.context);
  final top = _topRoute(overlay);
  if (current != null &&
      current.height >= media.viewInsets.bottom &&
      top is PopupRoute<Object?> &&
      top is! ModalBottomSheetRoute<Object?>) {
    return current;
  }
  var ground = (
    height: math.max(
      math.max(media.viewPadding.bottom, media.viewInsets.bottom),
      _sheetHeight(top),
    ),
    isMenu: false,
  );
  for (final floor in _floors) {
    final height = floor.heightIn(overlay);
    if (height != null && height > ground.height) {
      ground = (height: height, isMenu: floor.widget.isMenu);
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
