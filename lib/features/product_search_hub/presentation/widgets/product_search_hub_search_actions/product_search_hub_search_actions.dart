import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/core/widgets/ki_icon.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _productSearchHubSearchActionHeight = 58.0;
const _productSearchHubSearchActionIconSize = 18.0;
const _productSearchHubSearchActionColumnCount = 3;
const _productSearchHubSearchActionMinWidth = 72.0;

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

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth =
            (constraints.maxWidth -
                (AppSpacing.xs *
                    (_productSearchHubSearchActionColumnCount - 1))) /
            _productSearchHubSearchActionColumnCount;
        final actionWidth = itemWidth < _productSearchHubSearchActionMinWidth
            ? _productSearchHubSearchActionMinWidth
            : itemWidth;

        return Focus(
          canRequestFocus: false,
          descendantsAreFocusable: false,
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _ProductSearchHubSearchActionButton(
                key: const Key('product_search_hub_search_ai_action'),
                icon: const KiIcon(),
                label: l10n.productSearchHubAiAction,
                width: actionWidth,
                onPressed: onAiPressed,
              ),
              _ProductSearchHubSearchActionButton(
                key: const Key('product_search_hub_search_create_own_action'),
                icon: const Icon(Icons.edit_note_rounded),
                label: l10n.productSearchHubCreateOwnAction,
                width: actionWidth,
                onPressed: onCreateOwnPressed,
              ),
              _ProductSearchHubSearchActionButton(
                key: const Key('product_search_hub_search_barcode_action'),
                icon: const BarcodeIcon(),
                label: l10n.productSearchHubBarcodeAction,
                width: actionWidth,
                onPressed: onBarcodePressed,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductSearchHubSearchActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.width,
    required this.onPressed,
    super.key,
  });

  final Widget icon;
  final String label;
  final double width;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: _productSearchHubSearchActionHeight,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: Size.zero,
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
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
