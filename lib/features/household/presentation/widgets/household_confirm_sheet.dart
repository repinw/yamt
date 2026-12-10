import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';

/// Asks the user to confirm a household action in a choice sheet with one
/// row. Returns `true` on confirm and `false` on every way out. [action] is
/// the name of the deed and [message] says what happens; with [destructive]
/// the action shows in red.
Future<bool> showHouseholdConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async {
  final confirmed = await showAppChoiceSheet<bool>(
    context,
    title: title,
    choices: [
      AppChoice(
        value: true,
        label: action,
        consequence: message,
        destructive: destructive,
      ),
    ],
  );
  return confirmed ?? false;
}
