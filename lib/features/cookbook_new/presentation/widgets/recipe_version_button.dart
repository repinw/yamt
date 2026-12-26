import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// The button under the recipe's values that names the shown Fassung and opens
/// the menu of them. Without [onPressed] it only names it, without the arrow.
class RecipeVersionButton extends StatelessWidget {
  /// Creates the button for the Fassung [name].
  const new({required this.name, required this.onPressed, super.key});

  /// Key of the button.
  static const buttonKey = ValueKey<String>('recipe-version');

  /// The shown Fassung.
  final String name;

  /// Opens the menu; `null` while a cooking runs.
  final VoidCallback? onPressed;

  /// The width of the button with [name] on one line, with the arrow while it
  /// [opensMenu].
  static double widthIn(
    BuildContext context,
    String name, {
    required bool opensMenu,
  }) =>
      AppSpacing.md * 2 +
      measureTextWidth(context, name, Theme.of(context).textTheme.labelLarge) +
      (opensMenu ? AppSpacing.xs + AppGraphit.toolIcon : 0);

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return OutlinedButton(
      key: buttonKey,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        // The name of a running cooking reads as well as any other.
        foregroundColor: colors.ink,
        disabledForegroundColor: colors.ink,
        side: BorderSide(color: colors.rule),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Flexible(child: Text(name)),
          if (onPressed != null) const Icon(Icons.arrow_drop_down_rounded),
        ],
      ),
    );
  }
}
