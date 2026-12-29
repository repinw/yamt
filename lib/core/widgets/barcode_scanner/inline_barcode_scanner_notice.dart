import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// What stands in place of the picture of an `InlineBarcodeScanner` that has
/// no camera, with what the cook can do about it.
class InlineBarcodeScannerNotice extends StatelessWidget {
  /// Creates the notice.
  const new({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Why there is no picture.
  final String message;

  /// The text of the button; without one there is no button.
  final String? actionLabel;

  /// Called for the button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final actionLabel = this.actionLabel;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: AppSizes.inlineBarcodeNoticeMinHeight,
      ),
      padding: AppInsets.page,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.rule),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (actionLabel != null)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.onAccent,
              ),
              onPressed: onAction,
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }
}
