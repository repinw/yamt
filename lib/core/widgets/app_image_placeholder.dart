import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/initial_of.dart';

/// The picture of a food or a recipe without a photo: a calm surface with a
/// hairline and the muted first letter of [name], the same everywhere.
///
/// It fills the space its parent gives it. A letter too large for that space
/// gets smaller, so it is never cut.
class AppImagePlaceholder extends StatelessWidget {
  /// Creates the placeholder for the item called [name].
  const new({required this.name, this.fillsFrame = false, super.key});

  /// The name whose first letter the placeholder shows.
  final String name;

  /// Passed on to [AppImageSurface.fillsFrame].
  final bool fillsFrame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppImageSurface(
      fillsFrame: fillsFrame,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initialOf(name),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// The calm surface with a hairline that stands where a photo is missing.
class AppImageSurface extends StatelessWidget {
  /// Creates the surface behind [child].
  const new({
    required this.child,
    this.radius = AppRadius.md,
    this.fillsFrame = false,
    super.key,
  });

  /// What stands on the surface.
  final Widget child;

  /// Corner radius of the surface.
  final double radius;

  /// Whether the surface stands in a frame that already has the corners, such
  /// as AppKcalPicture: then it has no round corners of its own and no
  /// hairline.
  final bool fillsFrame;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: fillsFrame ? null : BorderRadius.circular(radius),
        border: fillsFrame ? null : Border.all(color: colors.outlineVariant),
      ),
      child: child,
    );
  }
}
