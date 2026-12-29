import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_section_header.dart';

/// Shared max width for the settings content column.
const double settingsMaxWidth = AppSizes.narrowContentMaxWidth;

/// Section wrapper for grouped settings rows.
class SettingsSection extends StatelessWidget {
  /// Creates a settings section.
  const new({required this.children, this.title, super.key});

  /// Section title, or `null` for a group without a heading.
  final String? title;

  /// Row widgets inside this section.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title case final title?)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xs,
                bottom: AppSpacing.xs,
              ),
              child: AppSectionHeader(title: title),
            ),
          SettingsCard(
            child: Column(
              children: [
                for (var index = 0; index < children.length; index += 1) ...[
                  children[index],
                  if (index < children.length - 1)
                    Divider(
                      height: 1,
                      indent: SettingsTile.contentIndent,
                      color: colors.outlineVariant,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card surface used by settings rows and header blocks.
class SettingsCard extends StatelessWidget {
  /// Creates a settings card.
  const new({required this.child, super.key});

  /// Card contents.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: child,
      ),
    );
  }
}

/// Reusable settings row.
class SettingsTile extends StatelessWidget {
  /// Creates a settings tile.
  const new({
    required this.icon,
    required this.title,
    this.subtitle,
    this.status,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.showChevron = true,
    this.iconColor,
    super.key,
  });

  /// Leading icon.
  final IconData icon;

  /// Main row label.
  final String title;

  /// Optional row subtitle.
  final String? subtitle;

  /// Optional state of the row, such as "Verbunden". It stands before the
  /// chevron, with large text below the title.
  final Widget? status;

  /// Optional trailing widget before the chevron.
  final Widget? trailing;

  /// Tap callback.
  final VoidCallback? onTap;

  /// Whether the row is enabled.
  final bool enabled;

  /// Whether the row shows a chevron.
  final bool showChevron;

  /// Optional leading icon color override.
  final Color? iconColor;

  /// Distance from the row's left edge to its text.
  static const double contentIndent =
      AppSpacing.md + AppSizes.iconSmall + AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final resolvedIconColor = iconColor ?? colors.onSurface;
    final effectiveOnTap = enabled ? onTap : null;
    final opacity = enabled ? 1.0 : AppOpacities.disabledContent;
    final statusBelow =
        MediaQuery.textScalerOf(context).scale(1) > AppSizes.largeTextScale;

    return Material(
      color: Colors.transparent,
      child: AppInkWell(
        onTap: effectiveOnTap,
        child: Opacity(
          opacity: opacity,
          child: Container(
            constraints: onTap == null
                ? null
                : const BoxConstraints(minHeight: AppSizes.minTapTarget),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Icon(icon, color: resolvedIconColor, size: AppSizes.iconSmall),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (statusBelow) ?status,
                      if (subtitle case final subtitle?) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
                if (status case final status? when !statusBelow) ...[
                  const SizedBox(width: AppSpacing.xs),
                  status,
                ],
                if (trailing case final trailing?) ...[
                  const SizedBox(width: AppSpacing.xs),
                  trailing,
                ],
                if (showChevron) const SettingsChevron(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings row chevron.
class SettingsChevron extends StatelessWidget {
  /// Creates a settings chevron.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.chevron_right_rounded,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      size: AppSizes.iconMedium,
    );
  }
}

/// Compact trailing value shown in settings rows.
class SettingsTrailingValue extends StatelessWidget {
  /// Creates a trailing settings value.
  const new({required this.value, this.swatchColor, super.key});

  /// Display value.
  final String value;

  /// Optional color swatch.
  final Color? swatchColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (swatchColor case final swatchColor?) ...[
          Container(
            width: AppSizes.settingsSwatch,
            height: AppSizes.settingsSwatch,
            decoration: BoxDecoration(
              color: swatchColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
