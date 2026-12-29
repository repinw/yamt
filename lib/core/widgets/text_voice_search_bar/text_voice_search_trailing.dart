import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/l10n/app_localizations.dart';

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

/// Shows that a search request is in progress.
class TextVoiceSearchSpinner extends StatelessWidget {
  /// Creates the spinner.
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(AppSpacing.md),
    child: SizedBox.square(
      dimension: AppSizes.smallProgressIndicator,
      child: CircularProgressIndicator(
        strokeWidth: AppSizes.progressStrokeWidth,
      ),
    ),
  );
}
