import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks the user to confirm a household action in the confirm dialog. Returns
/// `true` on the deed button and `false` on every way out. [action] is the
/// name of the deed and [message] says what happens; with [destructive] the
/// action shows in red and the safe button reads "Behalten", otherwise it
/// reads "Nicht jetzt".
Future<bool> showHouseholdConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAppConfirmDialog(
    context,
    title: title,
    deed: action,
    consequence: message,
    safe: destructive ? l10n.confirmKeep : l10n.confirmNotNow,
    destructive: destructive,
  );
}
