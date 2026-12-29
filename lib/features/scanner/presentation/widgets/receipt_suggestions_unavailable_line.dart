import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The line under a receipt line whose suggestions could not be loaded.
class ReceiptSuggestionsUnavailableLine extends StatelessWidget {
  /// Creates the line under the receipt line [itemId].
  const new({required this.itemId, super.key});

  /// The id of the receipt line.
  final String itemId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          AppLocalizations.of(context)!.receiptReviewSuggestionsUnavailable,
          key: Key('receipt_suggestions_unavailable_$itemId'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
