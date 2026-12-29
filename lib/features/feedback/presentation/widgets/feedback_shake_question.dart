import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The question after a shake (K2). Pops `true` for yes.
class FeedbackShakeQuestion extends StatelessWidget {
  /// Creates the question.
  const new({super.key});

  /// Key of "Feedback senden".
  static const acceptKey = Key('feedback_shake_accept');

  /// Key of "Nein".
  static const declineKey = Key('feedback_shake_decline');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppSheet(
      title: l10n.feedbackShakeTitle,
      footer: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: FilledButton(
              key: acceptKey,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.feedbackSendAction),
            ),
          ),
          OutlinedButton(
            key: declineKey,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.feedbackShakeDecline),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Text(l10n.feedbackShakeMessage),
      ),
    );
  }
}
