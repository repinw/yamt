import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The dialog that shows while a receipt is analyzed, with a cancel button.
class ReceiptAnalysisProgressDialog extends StatelessWidget {
  /// Creates a [ReceiptAnalysisProgressDialog].
  const new({required this.onCancel, super.key});

  /// Called when the cook cancels the wait.
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.xl),
              Text(AppLocalizations.of(context)!.receiptReviewAnalyzing),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                key: const Key('receipt_analysis_cancel_button'),
                onPressed: onCancel,
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
