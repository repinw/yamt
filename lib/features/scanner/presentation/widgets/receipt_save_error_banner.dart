import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tells the cook that saving to the Vorrat failed and offers to try again.
class ReceiptSaveErrorBanner extends StatelessWidget {
  /// Creates a [ReceiptSaveErrorBanner].
  const new({required this.onRetry, super.key});

  /// Saves the receipt again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.receiptSaveFailed,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onErrorContainer),
              ),
            ),
            TextButton(
              key: const Key('receipt_save_retry_button'),
              onPressed: onRetry,
              child: Text(l10n.inventoryRetryAction),
            ),
          ],
        ),
      ),
    );
  }
}
