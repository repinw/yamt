import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The line that tells the cook the unfinished receipts could not be loaded.
class ReceiptDraftsLoadFailed extends StatelessWidget {
  /// Creates a [ReceiptDraftsLoadFailed].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(
        AppLocalizations.of(context)!.receiptDraftsLoadFailed,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
