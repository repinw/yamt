import 'dart:async';
import 'dart:developer' show log;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A row that opens [url] in the browser, marked as leaving the app.
class SettingsLinkTile extends StatelessWidget {
  /// Creates a link row.
  const new({
    required this.icon,
    required this.title,
    required this.url,
    this.detail,
    super.key,
  });

  /// Leading icon.
  final IconData icon;

  /// Main row label.
  final String title;

  /// Address that a tap opens outside the app.
  final String url;

  /// Second line, for example the licence or the credit of a source.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: icon,
      title: title,
      subtitle: detail,
      trailing: Icon(
        Icons.open_in_new_rounded,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        size: AppSizes.iconSmall,
        semanticLabel: AppLocalizations.of(context)!
            .settingsSourcesOpensInBrowser,
      ),
      showChevron: false,
      onTap: () => unawaited(_openExternally(context, Uri.parse(url))),
    );
  }
}

/// Opens [uri] outside the app. Shows a snackbar when nothing opens it.
Future<void> _openExternally(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context)!.settingsSourcesLinkFailed;
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception catch (error, stackTrace) {
    log(
      'Opening $uri failed.',
      name: 'Settings',
      error: error,
      stackTrace: stackTrace,
    );
  }
  if (!opened) {
    messenger.showAppSnackBar(message, tone: AppSnackBarTone.error);
  }
}
