import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// Microphone button of a `TextVoiceSearchBar`; it takes taps in 48 by 48.
class TextVoiceSearchVoiceButton extends StatelessWidget {
  /// Creates the voice search trigger button.
  const new({
    required this.enabled,
    required this.isListening,
    required this.onPressed,
    required this.tooltip,
    super.key,
  });

  /// Whether the button responds to taps.
  final bool enabled;

  /// Whether a voice search session is currently active.
  final bool isListening;

  /// Callback invoked when the button is pressed.
  final VoidCallback onPressed;

  /// Tooltip shown for the button.
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: enabled ? onPressed : null,
      tooltip: tooltip,
      padding: const EdgeInsets.all(AppSpacing.xs),
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
      ),
      icon: Icon(
        isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
        size: AppSizes.iconMedium,
        color: !enabled
            ? colors.onSurfaceVariant.withValues(
                alpha: AppOpacities.compactSearchDisabled,
              )
            : isListening
            ? appFieldFocusColor(FoodLabelColors.of(context), colors.brightness)
            : colors.onSurfaceVariant,
      ),
    );
  }
}
