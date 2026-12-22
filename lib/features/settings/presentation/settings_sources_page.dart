import 'dart:async';
import 'dart:developer' show log;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where the product data and photos come from, with their licences.
class SettingsSourcesPage extends StatelessWidget {
  /// The sources page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsSourcesTitle)),
      body: SingleChildScrollView(
        padding: responsivePagePadding(
          context,
          top: AppSpacing.xl,
          bottom: AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: settingsMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsSourcesUse,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.settingsSourcesNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SettingsSection(
                  children: [
                    _SourceTile(
                      icon: Icons.language_rounded,
                      title: l10n.settingsSourcesOpenFoodFacts,
                      url: 'https://openfoodfacts.org',
                    ),
                    _SourceTile(
                      icon: Icons.list_rounded,
                      title: l10n.settingsSourcesDatabase,
                      license: l10n.settingsSourcesDatabaseLicense,
                      url: 'https://opendatacommons.org/licenses/odbl/1.0/',
                    ),
                    _SourceTile(
                      icon: Icons.fact_check_rounded,
                      title: l10n.settingsSourcesContents,
                      license: l10n.settingsSourcesContentsLicense,
                      url: 'https://opendatacommons.org/licenses/dbcl/1.0/',
                    ),
                    _SourceTile(
                      icon: Icons.photo_camera_rounded,
                      title: l10n.settingsSourcesPhotos,
                      license: l10n.settingsSourcesPhotosLicense,
                      url:
                          'https://creativecommons.org/licenses/by-sa/3.0/'
                          'deed.en',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row that opens [url] in the browser, marked as leaving the app.
class _SourceTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.url,
    this.license,
  });

  final IconData icon;
  final String title;
  final String url;
  final String? license;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: icon,
      title: title,
      subtitle: license,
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
