import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';

/// Gap between the home bar and the system navigation below it, whose own
/// height comes on top.
///
/// A gesture bar already keeps the space around its thin line free, so the
/// bar stands close to it. Above buttons, and at the bare screen edge, the gap
/// is the one above the bar.
///
/// Call it with the context of the page, above its [Scaffold]: there the view
/// padding stays while the keyboard comes up, so the bar does not jump.
double homeBarBottomMargin(BuildContext context) {
  final inset = MediaQuery.viewPaddingOf(context).bottom;
  return inset > 0 && inset <= AppGraphit.gestureBarMaxInset
      ? AppGraphit.navBarGestureMargin
      : AppGraphit.navBarBottomMargin;
}
