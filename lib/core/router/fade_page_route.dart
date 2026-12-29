import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// A full page that only fades in and out in its place, over a page that
/// stays where it is: for the page of a food or meal that opens from its row,
/// so neither picture moves.
class FadePageRoute<T> extends MaterialPageRoute<T> {
  /// Creates the route of the page that [builder] returns.
  new({required super.builder}) : super(fullscreenDialog: true);

  @override
  Duration get transitionDuration => AppDurations.move;

  @override
  Duration get reverseTransitionDuration => AppDurations.move;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => null;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: AppCurves.move)),
    child: child,
  );
}
