import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_link_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where the product data, the product photos, and the values of plain foods
/// come from, with their credits and licences.
class SettingsSourcesPage extends StatelessWidget {
  /// The sources page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
                _SourceBlock(
                  use: l10n.settingsSourcesUse,
                  notice: l10n.settingsSourcesNotice,
                  rows: [
                    SettingsLinkTile(
                      icon: Icons.language_rounded,
                      title: l10n.settingsSourcesOpenFoodFacts,
                      url: 'https://openfoodfacts.org',
                    ),
                    SettingsLinkTile(
                      icon: Icons.list_rounded,
                      title: l10n.settingsSourcesDatabase,
                      detail: l10n.settingsSourcesDatabaseLicense,
                      url: 'https://opendatacommons.org/licenses/odbl/1.0/',
                    ),
                    SettingsLinkTile(
                      icon: Icons.fact_check_rounded,
                      title: l10n.settingsSourcesContents,
                      detail: l10n.settingsSourcesContentsLicense,
                      url: 'https://opendatacommons.org/licenses/dbcl/1.0/',
                    ),
                    SettingsLinkTile(
                      icon: Icons.photo_camera_rounded,
                      title: l10n.settingsSourcesPhotos,
                      detail: l10n.settingsSourcesPhotosLicense,
                      url:
                          'https://creativecommons.org/licenses/by-sa/3.0/'
                          'deed.en',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _SourceBlock(
                  use: l10n.settingsSourcesPlainFoodsUse,
                  notice: l10n.settingsSourcesPlainFoodsNotice,
                  rows: [
                    SettingsLinkTile(
                      icon: Icons.table_chart_rounded,
                      title: l10n.settingsSourcesBls,
                      detail: l10n.settingsSourcesBlsCredit,
                      url: 'https://www.blsdb.de',
                    ),
                    SettingsLinkTile(
                      icon: Icons.egg_rounded,
                      title: l10n.settingsSourcesMatvaretabellen,
                      detail: l10n.settingsSourcesMatvaretabellenCredit,
                      url: 'https://www.matvaretabellen.no',
                    ),
                    SettingsLinkTile(
                      icon: Icons.scale_rounded,
                      title: l10n.settingsSourcesPortieOnline,
                      detail: l10n.settingsSourcesPortieOnlineCredit,
                      url: 'https://portie-online.rivm.nl',
                    ),
                    SettingsLinkTile(
                      icon: Icons.gavel_rounded,
                      title: l10n.settingsSourcesTables,
                      detail: l10n.settingsSourcesTablesLicense,
                      url:
                          'https://creativecommons.org/licenses/by/4.0/deed.en',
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

/// One group of sources: what we use them for, a small notice, and the rows.
class _SourceBlock extends StatelessWidget {
  const new({required this.use, required this.notice, required this.rows});

  final String use;
  final String notice;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(use, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.md),
        Text(
          notice,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SettingsSection(children: rows),
      ],
    );
  }
}
