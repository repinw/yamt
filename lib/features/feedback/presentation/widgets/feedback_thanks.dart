import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the feedback sheet shows after sending (K15).
class FeedbackThanks extends StatelessWidget {
  /// Creates the thanks.
  const new({super.key});

  /// Key of the button that closes the sheet.
  static const doneKey = Key('feedback_thanks_done');

  /// Key of the button that opens the own reports.
  static const reportsKey = Key('feedback_thanks_reports');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppSheet(
      title: l10n.feedbackThanksTitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          FilledButton(
            key: doneKey,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.feedbackDone),
          ),
          TextButton(
            key: reportsKey,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.feedbackShowReports),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Text(l10n.feedbackThanksMessage),
      ),
    );
  }
}
