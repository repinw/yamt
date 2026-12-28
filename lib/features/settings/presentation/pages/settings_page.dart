import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_calculator_sheet.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_start_dialog.dart';
import 'package:yamt/features/health/application/health_connection_controller.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_appearance_section.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_health_connect_tile/settings_health_connect_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_home_widget_tile/settings_home_widget_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_item_icon_requests_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_plan_shortage_reminder_tile/settings_plan_shortage_reminder_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_profile_card/settings_profile_card.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_rest_to_stock_question_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_steps_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_week_balance_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Defines settings page.
class SettingsPage extends ConsumerWidget {
  /// The settings page. With [revealAppearance] it opens scrolled to the
  /// Appearance section.
  const new({this.revealAppearance = false, super.key});

  /// Whether the page opens scrolled to the Appearance section.
  final bool revealAppearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeSettings)),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: responsivePagePadding(
              context,
              top: AppSpacing.xl,
              bottom: AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.list(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: settingsMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SettingsProfileCard(),
                        const SizedBox(height: AppSpacing.md),
                        SettingsSection(
                          title: l10n.settingsAccountHouseholdSectionTitle,
                          children: [_HouseholdTile(l10n: l10n)],
                        ),
                        const _HealthGoalsSection(),
                        SettingsAppearanceSection(reveal: revealAppearance),
                        SettingsSection(
                          key: SettingsPageKeys.personalizationSection,
                          title: l10n.settingsPersonalizationSection,
                          children: const [
                            SettingsRestToStockQuestionTile(),
                            SettingsItemIconRequestsTile(),
                          ],
                        ),
                        SettingsSection(
                          title: l10n.settingsAppSectionTitle,
                          children: [
                            const SettingsPlanShortageReminderTile(),
                            const SettingsPlanShortageReminderTimeTile(),
                            SettingsTile(
                              key: SettingsPageKeys.privacyTile,
                              icon: Icons.lock_outline_rounded,
                              title: l10n.settingsPrivacyTitle,
                              subtitle: l10n.settingsPrivacySubtitle,
                              onTap: () => _showNotImplementedSnackBar(
                                context,
                                l10n.commonNotImplementedYet,
                              ),
                            ),
                            SettingsTile(
                              key: SettingsPageKeys.dataExportTile,
                              icon: Icons.ios_share_rounded,
                              title: l10n.settingsDataExportTitle,
                              subtitle: l10n.dataExportActionDescription,
                              onTap: () => unawaited(
                                context.push(AppRoutes.homeProgressExport),
                              ),
                            ),
                            const SettingsHomeWidgetTile(),
                            SettingsTile(
                              key: SettingsPageKeys.sourcesTile,
                              icon: Icons.menu_book_rounded,
                              title: l10n.settingsSourcesTitle,
                              subtitle: l10n.settingsSourcesSubtitle,
                              onTap: () => unawaited(
                                context.push(AppRoutes.homeSettingsSources),
                              ),
                            ),
                            const _AboutTile(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Health and goals. A Health Connect row that the device cannot use sits at
/// the bottom instead of leading the section.
class _HealthGoalsSection extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unsupported =
        ref.watch(healthConnectionControllerProvider).value?.accessState ==
        HealthDataAccessState.unsupported;
    return SettingsSection(
      title: l10n.settingsHealthGoalsSectionTitle,
      children: [
        if (!unsupported) const SettingsHealthConnectTile(),
        const SettingsStepsTile(),
        const SettingsWeekBalanceTile(),
        const _CalorieGoalStartTile(),
        const _CalorieGoalCalculatorTile(),
        const _MacroGoalsTile(),
        if (unsupported) const SettingsHealthConnectTile(),
      ],
    );
  }
}

class _CalorieGoalStartTile extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settingsState = ref.watch(calorieGoalControllerProvider);
    final settings = settingsState.asData?.value;
    final latestGoal = settings?.latestGoalEntry;
    final hasGoal = latestGoal != null;
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    final initialGoalStartDate =
        latestGoal?.effectiveCountingStartDate ?? ref.watch(clockProvider)();

    return SettingsTile(
      key: SettingsPageKeys.calorieGoalStartTile,
      icon: Icons.event_note_rounded,
      title: l10n.caloriesShiftGoalStartAction,
      subtitle: hasGoal
          ? dateFormat.format(initialGoalStartDate)
          : l10n.settingsDiaryGoalSetGoalFirst,
      enabled: hasGoal && !settingsState.isLoading,
      onTap: !hasGoal || settingsState.isLoading
          ? null
          : () => unawaited(
              showCalorieGoalStartDialog(
                context: context,
                initialGoalStartDate: initialGoalStartDate,
                onSaveGoalStart: (goalStartDate) {
                  return ref
                      .read(calorieGoalControllerProvider.notifier)
                      .shiftGoalStart(goalStartDate: goalStartDate);
                },
              ),
            ),
    );
  }
}

class _CalorieGoalCalculatorTile extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settingsState = ref.watch(calorieGoalControllerProvider);
    final settings = settingsState.asData?.value;

    return SettingsTile(
      key: SettingsPageKeys.calorieGoalCalculatorTile,
      icon: Icons.track_changes_rounded,
      title: l10n.caloriesCalculatorAction,
      subtitle: l10n.caloriesCalculatorOnboardingSubtitle,
      enabled: settings != null && !settingsState.isLoading,
      onTap: settings == null || settingsState.isLoading
          ? null
          : () => unawaited(
              showCalorieGoalCalculatorSheet(
                context,
                initialSettings: settings,
              ),
            ),
    );
  }
}

class _MacroGoalsTile extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return SettingsTile(
      key: SettingsPageKeys.macroGoalsTile,
      icon: Icons.pie_chart_outline_rounded,
      title: l10n.settingsMacroGoalsTitle,
      subtitle: l10n.settingsMacroGoalsSubtitle,
      onTap: () => unawaited(showSettingsMacroGoalsSheet(context)),
    );
  }
}

class _AboutTile extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final version = ref.watch(appVersionProvider);

    return SettingsTile(
      key: SettingsPageKeys.aboutTile,
      icon: Icons.info_outline_rounded,
      title: l10n.settingsAboutTitle,
      subtitle: l10n.settingsAboutSubtitle,
      trailing: switch (version) {
        AsyncData(:final value) => KeyedSubtree(
          key: SettingsPageKeys.aboutTrailing,
          child: SettingsTrailingValue(value: value),
        ),
        AsyncLoading() => const KeyedSubtree(
          key: SettingsPageKeys.aboutTrailing,
          child: SizedBox.square(
            dimension: AppSizes.smallProgressIndicator,
            child: CircularProgressIndicator(
              strokeWidth: AppSizes.progressStrokeWidth,
            ),
          ),
        ),
        AsyncError() => null,
      },
      showChevron: version is! AsyncLoading,
    );
  }
}

class _HouseholdTile extends StatelessWidget {
  const new({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      key: SettingsPageKeys.householdTile,
      icon: Icons.groups_2_rounded,
      title: l10n.settingsHouseholdTitle,
      subtitle: l10n.settingsHouseholdSubtitle,
      onTap: () => context.push(AppRoutes.homeSettingsHousehold),
    );
  }
}

void _showNotImplementedSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
      .showAppSnackBar(message, tone: AppSnackBarTone.info);
}
