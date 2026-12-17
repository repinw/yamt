import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/core/widgets/ki_icon.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _productSearchHubSearchActionMinHeight = 58.0;
const _productSearchHubSearchActionLabelMaxLines = 2;
const _productSearchHubSearchActionLabelGap = 1.0;
const _productSearchHubSearchActionIconSize = 18.0;

/// Quick actions shown below the focused product search field.
class ProductSearchHubSearchActions extends StatelessWidget {
  /// Creates focused search quick actions.
  const new({
    required this.onBarcodePressed,
    required this.onAiPressed,
    required this.onCreateOwnPressed,
    super.key,
  });

  /// Barcode action callback.
  final VoidCallback onBarcodePressed;

  /// AI action callback.
  final VoidCallback onAiPressed;

  /// Create-own-product action callback.
  final VoidCallback onCreateOwnPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Focus(
      canRequestFocus: false,
      descendantsAreFocusable: false,
      child: Table(
        columnWidths: const {
          1: FixedColumnWidth(AppSpacing.xs),
          3: FixedColumnWidth(AppSpacing.xs),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
        children: [
          TableRow(
            children: [
              _ProductSearchHubSearchActionButton(
                key: const Key('product_search_hub_search_ai_action'),
                icon: const KiIcon(),
                label: l10n.productSearchHubAiAction,
                onPressed: onAiPressed,
              ),
              const SizedBox.shrink(),
              _ProductSearchHubSearchActionButton(
                key: const Key('product_search_hub_search_create_own_action'),
                icon: const Icon(Icons.edit_note_rounded),
                label: l10n.productSearchHubCreateOwnAction,
                onPressed: onCreateOwnPressed,
              ),
              const SizedBox.shrink(),
              _ProductSearchHubSearchActionButton(
                key: const Key('product_search_hub_search_barcode_action'),
                icon: const BarcodeIcon(),
                label: l10n.productSearchHubBarcodeAction,
                onPressed: onBarcodePressed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductSearchHubSearchActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, _productSearchHubSearchActionMinHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme.merge(
            data: const IconThemeData(
              size: _productSearchHubSearchActionIconSize,
            ),
            child: icon,
          ),
          const SizedBox(height: _productSearchHubSearchActionLabelGap),
          Text(
            label,
            maxLines: _productSearchHubSearchActionLabelMaxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
