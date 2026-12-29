import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_settings_builder.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Settings row that turns shaking for feedback on or off.
///
/// The Feedback feature owns the choice; this row only renders it.
class SettingsShakeFeedbackTile extends StatelessWidget {
  /// Creates the row.
  const new({super.key});

  /// Key of the row.
  static const tileKey = Key('settings_shake_feedback_tile');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FeedbackShakeSettingsBuilder(
      builder: (context, {required enabled, required setEnabled}) =>
          SettingsTile(
            key: tileKey,
            icon: Icons.vibration_rounded,
            title: l10n.settingsShakeFeedbackTitle,
            subtitle: l10n.settingsShakeFeedbackSubtitle,
            showChevron: false,
            trailing: Switch(value: enabled, onChanged: setEnabled),
            onTap: () => setEnabled(!enabled),
          ),
    );
  }
}
