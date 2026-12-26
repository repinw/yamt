import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_keypad.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';

/// The layout of a number sheet of the Kochmodus ("Wiegen", "Menge für
/// dieses Kochen"): [head], [number], the keys, the main button and [below].
/// The number, the keys and the button stand in the same places in both. It
/// scrolls where large text makes it higher than the screen.
class KochmodusPadSheet extends StatelessWidget {
  /// Creates the layout.
  const new({
    required this.head,
    required this.number,
    required this.digitKey,
    required this.onDigit,
    required this.onDelete,
    required this.confirmKey,
    required this.confirmLabel,
    required this.onConfirm,
    this.below,
    super.key,
  });

  /// What stands above the number.
  final List<Widget> head;

  /// The number.
  final Widget number;

  /// The key of the key for a digit.
  final Key Function(int digit) digitKey;

  /// A digit was tapped.
  final ValueChanged<int> onDigit;

  /// ⌫ was tapped; `null` while there is nothing to delete.
  final VoidCallback? onDelete;

  /// The key of the main button.
  final Key confirmKey;

  /// The text of the main button.
  final String confirmLabel;

  /// The main button was tapped; `null` turns it off.
  final VoidCallback? onConfirm;

  /// What stands under the main button.
  final Widget? below;

  /// How [number] is written.
  static TextStyle? numberStyle(BuildContext context) => context
      .graphitNumberOn(Theme.of(context).textTheme.displaySmall)
      ?.copyWith(color: FoodLabelColors.of(context).ink);

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          ...head,
          number,
          KochmodusKeypad(
            digitKey: digitKey,
            onDigit: onDigit,
            onDelete: onDelete,
          ),
          FilledButton(
            key: confirmKey,
            onPressed: onConfirm,
            style: KochmodusStepFoot.mainButtonStyle(context),
            child: Text(confirmLabel),
          ),
          ?below,
        ],
      ),
    ),
  );
}
