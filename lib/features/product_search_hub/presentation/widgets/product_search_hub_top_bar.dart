import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The top of the search (K9 to K11): the search field with the back arrow in
/// it, and the scan button beside it. Without [onBackPressed] a magnifier
/// stands in place of the arrow. There is no page title; the hint of the
/// field names the way in.
class ProductSearchHubTopBar extends StatelessWidget {
  /// Creates the top bar.
  const new({
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.voiceSearchService,
    required this.voiceSearchController,
    required this.onChanged,
    required this.onClear,
    required this.onBackPressed,
    required this.onScanPressed,
    this.onVoiceFailure,
    this.isCollecting = false,
    this.isScanning = false,
    super.key,
  });

  /// Hint of the empty field.
  final String hint;

  /// Search text controller.
  final TextEditingController controller;

  /// Search field focus node.
  final FocusNode focusNode;

  /// Voice search service.
  final VoiceSearchService voiceSearchService;

  /// Voice search controller.
  final TextVoiceSearchController voiceSearchController;

  /// Called when search text changes.
  final ValueChanged<String> onChanged;

  /// Empties the field.
  final VoidCallback onClear;

  /// Leaves the search; without it a magnifier stands in place of the arrow.
  final VoidCallback? onBackPressed;

  /// Opens the barcode scan.
  final VoidCallback onScanPressed;

  /// Takes the message of a failed voice search, where a snackbar would be
  /// hidden under a sheet.
  final ValueChanged<String?>? onVoiceFailure;

  /// Whether foods are collected, so the scan button drops its word (K11)
  /// and its accent colour, which the save button then has alone (K46).
  final bool isCollecting;

  /// Whether the camera is open under the field: the scan button closes it.
  final bool isScanning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: TextVoiceSearchBar(
            controller: controller,
            hintText: hint,
            listeningHintText: l10n.productSearchHintListening,
            fieldKey: const Key('product_search_hub_search_field'),
            voiceButtonKey: const Key('product_search_hub_voice_search_button'),
            clearButtonKey: const Key('product_search_hub_search_clear_button'),
            focusNode: focusNode,
            onChanged: onChanged,
            onClearPressed: onClear,
            onBackPressed: onBackPressed,
            voiceSearchService: voiceSearchService,
            voiceSearchController: voiceSearchController,
            onVoiceFailure: onVoiceFailure,
            clearTooltip: l10n.productSearchHubClearSearchAction,
          ),
        ),
        // Little room here and in the button: on a phone 360 wide the hint
        // "Womit ersetzen?" still stands on one line (K68).
        const SizedBox(width: AppSpacing.tight),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => _ScanButton(
            isCollecting: isCollecting,
            isScanning: isScanning,
            showsText:
                !isCollecting &&
                !isScanning &&
                value.text.isEmpty &&
                MediaQuery.textScalerOf(context).scale(1) <=
                    AppProductSearch.largeTextScale,
            onPressed: onScanPressed,
          ),
        ),
      ],
    );
  }
}

/// The scan button: barcode and "Scannen" at the start, the barcode alone
/// while the cook types or collects. While foods are collected it is quiet,
/// on a tile, and so is the "x" that closes the open camera.
class _ScanButton extends StatelessWidget {
  const new({
    required this.isCollecting,
    required this.isScanning,
    required this.showsText,
    required this.onPressed,
  });

  final bool isCollecting;
  final bool isScanning;
  final bool showsText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = isScanning
        ? l10n.productSearchCloseCamera
        : l10n.productSearchScanAction;
    final isQuiet = isCollecting || isScanning;
    final colors = FoodLabelColors.of(context);

    return FilledButton(
      key: const Key('product_search_hub_search_barcode_action'),
      style: FilledButton.styleFrom(
        backgroundColor: isQuiet ? colors.tile : colors.accent,
        foregroundColor: isQuiet ? colors.ink : colors.onAccent,
        minimumSize: const Size.square(AppSizes.compactSearchControlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      onPressed: onPressed,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isScanning)
              const Icon(Icons.close_rounded)
            else
              const BarcodeIcon(),
            if (showsText) ...[
              const SizedBox(width: AppSpacing.tight),
              Text(label),
            ],
          ],
        ),
      ),
    );
  }
}
