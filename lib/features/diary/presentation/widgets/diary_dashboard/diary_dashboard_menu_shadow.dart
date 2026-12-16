import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';

/// The shadow of the tile menu's card (D11, user 2026-12-16: "mach ruhig 3d
/// schatten rein"); the only shadow of the dashboard. It lies behind [child]
/// and is cut off inside the card's outline, so it does not show through
/// the card, which is translucent. It stays out of the card's clip, which
/// would cut it off, so [child] must be the card with its own clip.
class DiaryDashboardMenuShadow extends StatelessWidget {
  /// Creates the shadow behind [child], a card with the radius
  /// [AppDashboard.menuRadius].
  const new({required this.child, super.key});

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDashboard.menuRadius);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ClipPath(
              clipper: _OutsideClipper(radius),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.shadow
                          .withValues(alpha: AppDashboard.menuShadowOpacity),
                      blurRadius: AppDashboard.menuShadowBlur,
                      offset: const Offset(0, AppDashboard.menuShadowDrop),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Everything near the card but the card itself.
class _OutsideClipper extends CustomClipper<Path> {
  const new(this.radius);

  final BorderRadius radius;

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRect((Offset.zero & size).inflate(AppDashboard.menuShadowReach)),
    Path()..addRRect(radius.toRRect(Offset.zero & size)),
  );

  @override
  bool shouldReclip(_OutsideClipper old) => old.radius != radius;
}
