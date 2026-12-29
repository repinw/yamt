import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';

/// Stands the card on [ground], clear of the edges of the screen.
class AppSnackBarStand extends StatelessWidget {
  /// Creates the stand of the card [child].
  const new({required this.ground, required this.child, super.key});

  /// What the card stands on; null while it never showed.
  final AppSnackBarGround? ground;

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    final dock = ground?.dock;
    // Round corners of the bar would leave a gap below a card that only
    // touches it.
    final overlap = dock?.surface == null ? 0.0 : AppSizes.snackBarOverlap;
    return CustomSingleChildLayout(
      delegate: AppSnackBarPlace(
        bottom: switch (ground) {
          null => 0,
          (:final height, dock: null) => height + AppSpacing.xs,
          (:final height, dock: _) => height - overlap,
        },
        top: insets.top + AppSpacing.xs,
        left: insets.left + AppSpacing.md,
        right: insets.right + AppSpacing.md,
      ),
      // A docked card shows only above the edge it stands on, so it seems to
      // come from behind it.
      child: ClipPath(
        clipper: dock == null ? null : AppSnackBarDockClip(overlap: overlap),
        clipBehavior: dock == null ? Clip.none : Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// Stands the card [bottom] above the lower edge, but never higher than [top],
/// between [left] and [right].
class AppSnackBarPlace extends SingleChildLayoutDelegate {
  /// Creates the place.
  const new({
    required this.bottom,
    required this.top,
    required this.left,
    required this.right,
  });

  /// The distance of the card's lower edge from the lower edge of the screen.
  final double bottom;

  /// The smallest distance of the card from the upper edge.
  final double top;

  /// The distance of the card from the left edge.
  final double left;

  /// The distance of the card from the right edge.
  final double right;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: math.max(0, constraints.maxWidth - left - right),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(left, math.max(top, size.height - bottom - childSize.height));

  @override
  bool shouldRelayout(AppSnackBarPlace old) =>
      old.bottom != bottom ||
      old.top != top ||
      old.left != left ||
      old.right != right;
}

/// The card and the room for its shadow down to the edge it stands on, and
/// below it only the strip of the card that fills the bar's round corners.
class AppSnackBarDockClip extends CustomClipper<Path> {
  /// Creates the clip.
  const new({required this.overlap});

  /// How far the card reaches over the edge.
  final double overlap;

  @override
  Path getClip(Size size) => Path()
    ..addRect(
      Rect.fromLTRB(
        -AppSizes.snackBarShadowRoom,
        -AppSizes.snackBarShadowRoom,
        size.width + AppSizes.snackBarShadowRoom,
        size.height - overlap,
      ),
    )
    ..addRect(Offset.zero & size);

  @override
  bool shouldReclip(AppSnackBarDockClip old) => old.overlap != overlap;
}
