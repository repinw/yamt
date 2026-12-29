import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/drag_to_dismiss.dart';

/// Page that shows its child as a bottom sheet on a transparent page route.
///
/// The sheet fades in and out in its place, and a downward drag closes it.
class FadeSheetPage<T> extends Page<T> {
  /// Creates the page.
  const new({required this.child, super.key});

  /// Sheet content. It positions itself, usually at the bottom.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _FadeSheetRoute<T>(page: this);
}

class _FadeSheetRoute<T> extends PageRoute<T> {
  new({required FadeSheetPage<T> page}) : super(settings: page);

  FadeSheetPage<T> get _page => settings as FadeSheetPage<T>;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor {
    final context = navigator?.context;
    if (context == null) {
      return null;
    }
    return Theme.of(context).colorScheme.scrim
        .withValues(alpha: AppOpacities.modalBarrier);
  }

  @override
  String? get barrierLabel {
    final context = navigator?.context;
    if (context == null) {
      return null;
    }
    return MaterialLocalizations.of(context).modalBarrierDismissLabel;
  }

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => AppDurations.move;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return DragToDismiss(child: _page.child);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: AppCurves.move)),
      child: child,
    );
  }
}
