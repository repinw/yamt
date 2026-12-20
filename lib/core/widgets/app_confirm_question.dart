import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks before a deed that takes away saved data: a confirm dialog with
/// [title] as the question, [consequence] as the sentence of what happens
/// then, a red button named [deed] and the safe button "Behalten".
///
/// Returns true when the deed button was tapped, and false on every other way
/// out: the safe button, the scrim and system back. Nothing happens then, so
/// the caller only runs its deed on true.
Future<bool> askConfirmation(
  BuildContext context, {
  required String title,
  required String deed,
  required String consequence,
}) {
  return showAppConfirmDialog(
    context,
    title: title,
    deed: deed,
    consequence: consequence,
    safe: AppLocalizations.of(context)!.confirmKeep,
  );
}
