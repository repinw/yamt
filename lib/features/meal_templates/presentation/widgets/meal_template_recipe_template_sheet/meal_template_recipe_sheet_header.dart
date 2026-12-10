import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// Standardized top title bar for the sheet.
class MealTemplateRecipeSheetHeader extends StatelessWidget {
  /// Creates the title bar.
  const new({
    required this.title,
    required this.subtitle,
    required this.onClose,
    super.key,
  });

  /// The sheet title.
  final String title;

  /// The line below the title.
  final String subtitle;

  /// Called when the close button is tapped.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: onClose,
          style: IconButton.styleFrom(foregroundColor: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
