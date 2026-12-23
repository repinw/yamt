import 'package:material_ui/material_ui.dart';

/// Minus, a number and plus, as the sheets of the shopping list count.
class ShoppingStepper extends StatelessWidget {
  /// Creates the stepper around [child].
  const new({
    required this.child,
    required this.onDecrease,
    required this.onIncrease,
    required this.decreaseLabel,
    required this.increaseLabel,
    super.key,
  });

  /// The number between the buttons.
  final Widget child;

  /// Lowers the number; null at the least.
  final VoidCallback? onDecrease;

  /// Raises the number; null at the most.
  final VoidCallback? onIncrease;

  /// What minus does, for the tooltip and the screen reader.
  final String decreaseLabel;

  /// What plus does.
  final String increaseLabel;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button(Icons.remove_rounded, decreaseLabel, onDecrease),
      child,
      _button(Icons.add_rounded, increaseLabel, onIncrease),
    ],
  );

  // The label is on the icon, so the screen reader says it once.
  Widget _button(IconData icon, String label, VoidCallback? onPressed) =>
      Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, semanticLabel: label),
        ),
      );
}
