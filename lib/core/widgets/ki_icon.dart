import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';

/// The icon for everything the AI estimates from a photo or a text: a speech
/// bubble with a small camera as a badge at its lower right, sized and colored
/// like an icon.
class KiIcon extends StatelessWidget {
  /// Creates the icon.
  const new() : super(key: const ValueKey<String>('ki_icon'));

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = iconTheme.size!;
    final badge = size * AppSizes.kiIconBadgeScale;
    // A square box like an icon's, so the word under it lines up with the
    // words of the other tools.
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          ClipPath(
            clipper: _BadgeGapClipper(
              badgeSize: badge,
              gap: size * AppSizes.kiIconBadgeGapScale,
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: Icon(
                Icons.chat_rounded,
                size: size * AppSizes.kiIconBubbleScale,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(Icons.photo_camera_rounded, size: badge),
          ),
        ],
      ),
    );
  }
}

/// Clips away a circle in the lower right corner, so the camera stands apart
/// from the bubble on any background.
class _BadgeGapClipper extends CustomClipper<Path> {
  const new({required this.badgeSize, required this.gap});

  final double badgeSize;
  final double gap;

  @override
  Path getClip(Size size) {
    final radius = badgeSize / 2 + gap;
    final center = Offset(
      size.width - badgeSize / 2,
      size.height - badgeSize / 2,
    );
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldReclip(_BadgeGapClipper oldClipper) =>
      oldClipper.badgeSize != badgeSize || oldClipper.gap != gap;
}
