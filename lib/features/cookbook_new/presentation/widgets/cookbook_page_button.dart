import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// A button on the Kochbuch page: on the calm tile color with a frame, or
/// filled with the text color while it is [selected].
class CookbookPageButton extends StatelessWidget {
  /// Creates the button.
  const new({
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.icon,
    super.key,
  });

  /// The words.
  final String label;

  /// Called on a tap.
  final VoidCallback onPressed;

  /// Whether the button is the chosen one of a group.
  final bool selected;

  /// An icon before the words.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: selected ? colors.ink : colors.tile,
        foregroundColor: selected ? colors.paper : colors.ink,
        // The tile color alone is hard to see on a light page.
        side: selected ? null : BorderSide(color: colors.rule),
        minimumSize: const Size(0, AppSizes.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon),
      label: Text(label),
    );
  }
}
