import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

const _compactViewportWidthBreakpoint = 360.0;

/// Whether the effective logical viewport is tight enough for compact layout.
bool isCompactViewport(BuildContext context) {
  return MediaQuery.sizeOf(context).width < _compactViewportWidthBreakpoint;
}

/// Shared page horizontal padding that eases cramped display-size layouts.
double responsivePageHorizontalPadding(BuildContext context) {
  return isCompactViewport(context) ? AppSpacing.md : AppSpacing.xl;
}

/// Bottom padding that keeps scrollable home-shell content above chrome,
/// including the floating home bar.
///
/// The home shell hands the real height of its bar and the fade strip above it
/// to the tab pages as the bottom padding of their [MediaQuery]; a small gap
/// comes on top.
double homeShellPageBottomPadding(BuildContext context) {
  return MediaQuery.paddingOf(context).bottom + AppSpacing.xs;
}

/// Shared page/list padding for scrollable screens.
EdgeInsets responsivePagePadding(
  BuildContext context, {
  required double top,
  required double bottom,
}) {
  final horizontal = responsivePageHorizontalPadding(context);
  return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
}
