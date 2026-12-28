import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/controllers/item_icon_requests_controller.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Settings row turning the icon requests for items without a picture on or
/// off. It shows on while the choice of the account is not known yet.
class SettingsItemIconRequestsTile extends ConsumerWidget {
  /// Creates the switch row.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(itemIconRequestsControllerProvider) ?? true;
    void setEnabled(bool value) => unawaited(
      ref
          .read(itemIconRequestsControllerProvider.notifier)
          .setEnabled(enabled: value),
    );
    return SettingsTile(
      key: SettingsPageKeys.itemIconRequestsTile,
      icon: Icons.image_rounded,
      title: l10n.settingsItemIconRequestsTitle,
      subtitle: l10n.settingsItemIconRequestsSubtitle,
      showChevron: false,
      trailing: Switch(value: enabled, onChanged: setEnabled),
      onTap: () => setEnabled(!enabled),
    );
  }
}
