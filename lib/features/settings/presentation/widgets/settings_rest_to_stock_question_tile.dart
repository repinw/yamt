import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/rest_to_stock_question_settings_builder.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Settings row turning the question about the rest after eating on or off.
///
/// The question is owned by the Inventory feature; this row only renders it
/// through `RestToStockQuestionSettingsBuilder`.
class SettingsRestToStockQuestionTile extends StatelessWidget {
  /// Creates the question switch row.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return RestToStockQuestionSettingsBuilder(
      builder: (context, {required enabled, required setEnabled}) =>
          SettingsTile(
            key: SettingsPageKeys.restToStockQuestionTile,
            icon: Icons.inventory_2_rounded,
            title: l10n.settingsRestToStockQuestionTitle,
            subtitle: l10n.settingsRestToStockQuestionSubtitle,
            showChevron: false,
            trailing: Switch(value: enabled, onChanged: setEnabled),
            onTap: () => setEnabled(!enabled),
          ),
    );
  }
}
