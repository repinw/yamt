import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The top of the search (K9 to K11): the back arrow (in the sheet an X) and
/// the field in one surface, and the scan button beside them. There is no page title; the
/// hint of the field names the way in.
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
    this.isCollecting = false,
    this.closes = false,
    super.key,
  });

  /// Key of the X that closes the sheet (K69).
  static const closeKey = Key('replace_sheet_close');

  /// Whether the search is a sheet: an X stands in place of the back arrow.
  final bool closes;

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

  /// Leaves the search.
  final VoidCallback onBackPressed;

  /// Opens the barcode scan.
  final VoidCallback onScanPressed;

  /// Whether foods are collected, so the scan button drops its word (K11)
  /// and its accent colour, which the save button then has alone (K46).
  final bool isCollecting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);

    return Row(
      children: [
        Expanded(
          child: Material(
            color: colors.tile,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.compactSearchControlHeight,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: closes ? closeKey : null,
                    onPressed: onBackPressed,
                    color: colors.ink,
                    icon: Icon(
                      closes ? Icons.close_rounded : Icons.arrow_back_rounded,
                      semanticLabel: closes
                          ? MaterialLocalizations.of(context).closeButtonLabel
                          : l10n.productSearchLabelBack,
                    ),
                  ),
                  Expanded(
                    child: TextVoiceSearchBar(
                      controller: controller,
                      label: hint,
                      hintText: hint,
                      listeningHintText: l10n.productSearchHintListening,
                      fieldKey: const Key('product_search_hub_search_field'),
                      voiceButtonKey: const Key(
                        'product_search_hub_voice_search_button',
                      ),
                      clearButtonKey: const Key(
                        'product_search_hub_search_clear_button',
                      ),
                      focusNode: focusNode,
                      onChanged: onChanged,
                      onClearPressed: onClear,
                      voiceSearchService: voiceSearchService,
                      voiceSearchController: voiceSearchController,
                      clearTooltip: l10n.productSearchHubClearSearchAction,
                      useBareSurface: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => _ScanButton(
            isCollecting: isCollecting,
            showsText:
                !isCollecting &&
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
/// while the cook types or collects. While foods are collected it takes the
/// surface of the search field.
class _ScanButton extends StatelessWidget {
  const new({
    required this.isCollecting,
    required this.showsText,
    required this.onPressed,
  });

  final bool isCollecting;
  final bool showsText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.productSearchScanAction;
    final colors = FoodLabelColors.of(context);

    return FilledButton(
      key: const Key('product_search_hub_search_barcode_action'),
      style: FilledButton.styleFrom(
        backgroundColor: isCollecting ? colors.tile : colors.accent,
        foregroundColor: isCollecting ? colors.ink : colors.onAccent,
        minimumSize: const Size.square(AppSizes.compactSearchControlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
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
            const BarcodeIcon(),
            if (showsText) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(label),
            ],
          ],
        ),
      ),
    );
  }
}
