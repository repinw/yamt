import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';

/// A button that shows its own progress: while [busy] a spinner stands before
/// the label and taps are ignored. The page stays readable, no dialog opens.
class AppProgressButton extends StatelessWidget {
  /// Creates a filled button.
  const new({
    required this.onPressed,
    required this.busy,
    required this.child,
    super.key,
  });

  /// Called on a tap; null disables the button unless it is [busy].
  final VoidCallback? onPressed;

  /// Whether the work of the button runs.
  final bool busy;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = Builder(
      builder: (context) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          if (busy)
            SizedBox.square(
              dimension: AppSizes.inlineProgressIndicator,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.progressStrokeWidth,
                color: DefaultTextStyle.of(context).style.color,
              ),
            ),
          Flexible(child: child),
        ],
      ),
    );
    // A busy button keeps its colours; its tap does nothing.
    final tap = busy ? () {} : onPressed;
    return FilledButton(onPressed: tap, child: label);
  }
}
