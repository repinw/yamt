import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The title of a list tile with a picture at its left that is higher than
/// the `leading` of a tile may be, such as an `AppKcalPicture`: it grows with
/// the text size of the user, and the tile with it.
class AppPictureTitle extends StatelessWidget {
  /// Creates the title with the [picture] beside [title] and [subtitle].
  const new({
    required this.picture,
    required this.title,
    this.subtitle,
    super.key,
  });

  /// What stands at the left.
  final Widget picture;

  /// The title, in the style of the tile.
  final Widget title;

  /// The line under the title.
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.md,
      children: [
        picture,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              title,
              if (subtitle case final subtitle?)
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  child: subtitle,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
