import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/auth/data/auth_service.dart'
    show userProfileProvider;
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Profile summary card shown at the top of settings.
class SettingsProfileCard extends ConsumerWidget {
  /// Creates a settings profile card.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final name =
        profile?.displayName ?? profile?.email ?? l10n.accountPageGuestTitle;
    final subtitle = profile?.email ?? l10n.settingsProfileGuestSubtitle;

    return SettingsCard(
      key: SettingsPageKeys.profileCard,
      child: Material(
        color: Colors.transparent,
        child: AppInkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => context.push(AppRoutes.homeSettingsAccount),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                _SettingsAvatar(name: name),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SettingsChevron(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsAvatar extends StatelessWidget {
  const new({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: AppSizes.settingsAvatar,
      height: AppSizes.settingsAvatar,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initialOf(name),
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: colors.onSurfaceVariant),
      ),
    );
  }
}
