import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Decoration of a `TextVoiceSearchBar` field inside a surface the caller
/// draws: no border or fill, the hint wraps, the clear button while there is
/// text, and [voiceButton] while it is given.
InputDecoration bareTextVoiceSearchDecoration(
  BuildContext context, {
  required String? hintText,
  required int hintMaxLines,
  required Key? clearButtonKey,
  required String? clearTooltip,
  required VoidCallback? onClearPressed,
  required bool hasText,
  required Widget? voiceButton,
}) {
  final theme = Theme.of(context);
  return InputDecoration(
    hintText: hintText,
    hintMaxLines: hintMaxLines,
    hintStyle: theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontSize: AppFontSizes.compactSearchInput,
    ),
    filled: false,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    suffixIconConstraints: const BoxConstraints(
      minWidth: AppSizes.compactSearchInlineAction,
      minHeight: AppSizes.compactSearchInlineAction,
    ),
    suffixIcon: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasText)
          TextVoiceSearchClearButton(
            key: clearButtonKey,
            tooltip: clearTooltip,
            onPressed: onClearPressed,
          ),
        ?voiceButton,
      ],
    ),
  );
}

/// The "x" that empties a `TextVoiceSearchBar`.
class TextVoiceSearchClearButton extends StatelessWidget {
  /// Creates the clear button.
  const new({required this.tooltip, required this.onPressed, super.key});

  /// Tooltip of the button; the app's own without it.
  final String? tooltip;

  /// Empties the field; null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip:
          tooltip ?? AppLocalizations.of(context)!.inventorySearchClearAction,
      icon: const Icon(Icons.close_rounded),
    );
  }
}

/// The spinner, clear and voice buttons at the end of the boxed field.
class TextVoiceSearchSuffixActions extends StatelessWidget {
  /// Creates the trailing actions.
  const new({
    required this.isSearching,
    required this.hasText,
    required this.enabled,
    required this.clearButtonKey,
    required this.clearTooltip,
    required this.voiceButton,
    required this.onClearPressed,
    super.key,
  });

  /// Whether a search request is in progress.
  final bool isSearching;

  /// Whether the field has text.
  final bool hasText;

  /// Whether the controls respond.
  final bool enabled;

  /// Key of the clear button.
  final Key? clearButtonKey;

  /// Tooltip of the clear button.
  final String? clearTooltip;

  /// The microphone.
  final Widget voiceButton;

  /// Empties the field.
  final VoidCallback onClearPressed;

  @override
  Widget build(BuildContext context) {
    if (!isSearching && !hasText) {
      return voiceButton;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSearching)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: SizedBox.square(
              dimension: AppSizes.smallProgressIndicator,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.progressStrokeWidth,
              ),
            ),
          ),
        if (hasText)
          TextVoiceSearchClearButton(
            key: clearButtonKey,
            tooltip: clearTooltip,
            onPressed: enabled ? onClearPressed : null,
          ),
        voiceButton,
      ],
    );
  }
}
