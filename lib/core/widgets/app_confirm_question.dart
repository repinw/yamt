import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';

/// Asks before a deed that takes away saved data: a choice sheet with
/// [title] as the question and one red row named [deed], with [consequence]
/// as the sentence of what happens then.
///
/// Returns true when the row was tapped, and false on every other way out:
/// the X, the scrim, system back and a drag down. Nothing happens then, so the
/// caller only runs its deed on true.
Future<bool> askConfirmation(
  BuildContext context, {
  required String title,
  required String deed,
  required String consequence,
}) async {
  final confirmed = await showAppChoiceSheet<bool>(
    context,
    title: title,
    choices: [
      AppChoice(
        value: true,
        label: deed,
        consequence: consequence,
        destructive: true,
      ),
    ],
  );
  return confirmed ?? false;
}
