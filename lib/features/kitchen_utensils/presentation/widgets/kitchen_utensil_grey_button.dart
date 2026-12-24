import 'package:material_ui/material_ui.dart';

/// A filled button with an icon, grey unless [fill] says otherwise, without
/// the underline that the theme gives text buttons.
class KitchenUtensilGreyButton extends StatelessWidget {
  /// Creates the button.
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.fill,
    super.key,
  });

  /// The icon before the label.
  final IconData icon;

  /// The text of the button.
  final String label;

  /// Called on tap; null disables the button.
  final VoidCallback? onPressed;

  /// The fill where the grey would fade into what lies under the button.
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: fill ?? theme.colorScheme.surfaceContainerHighest,
        foregroundColor: theme.colorScheme.onSurface,
        textStyle: theme.textTheme.labelLarge?.copyWith(
          decoration: TextDecoration.none,
        ),
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
