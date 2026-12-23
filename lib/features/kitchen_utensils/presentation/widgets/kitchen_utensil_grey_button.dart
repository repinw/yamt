import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// A grey filled button with an icon, without the underline that the theme
/// gives text buttons.
class KitchenUtensilGreyButton extends StatelessWidget {
  /// Creates the button.
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// The icon before the label.
  final IconData icon;

  /// The text of the button.
  final String label;

  /// Called on tap; null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: FoodLabelColors.of(context).tile,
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
