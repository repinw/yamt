import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks for a new name of the product called [name] in an input sheet. Returns
/// the trimmed name, or null when the user leaves the sheet or the name empty.
Future<String?> showShoppingImportRenameSheet(
  BuildContext context,
  String name,
) async {
  final input = await showAppInputSheet(
    context,
    title: AppLocalizations.of(context)!.shoppingImportRenameTitle,
    actionLabel: MaterialLocalizations.of(context).saveButtonLabel,
    initialValue: name,
  );
  final trimmed = input?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
