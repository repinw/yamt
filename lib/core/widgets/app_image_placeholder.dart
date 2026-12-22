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
  const new({required this.name, super.key});

  /// The name whose first letter the placeholder shows.
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initialOf(name),
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
