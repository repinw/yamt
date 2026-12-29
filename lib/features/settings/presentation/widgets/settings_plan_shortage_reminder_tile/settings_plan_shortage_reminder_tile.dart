import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/presentation/widgets/plan_shortage_reminder_settings_builder.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Settings row turning the day-before reminder for missing plan
/// ingredients on or off, with its time below while it is on.
///
/// The reminder is owned by the Inventory feature; this row only renders it
/// through `PlanShortageReminderSettingsBuilder`.
class SettingsPlanShortageReminderTile extends StatelessWidget {
  /// Creates the reminder row.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PlanShortageReminderSettingsBuilder(
      builder:
          (
            context, {
            required enabled,
            required minuteOfDay,
            required blocked,
            required setEnabled,
            required setMinuteOfDay,
            required openSystemSettings,
          }) => Column(
            children: [
              SettingsTile(
                key: SettingsPageKeys.planShortageReminderTile,
                icon: blocked
                    ? Icons.notifications_off_rounded
                    : Icons.notifications_none_rounded,
                iconColor: blocked ? Theme.of(context).colorScheme.error : null,
                title: l10n.settingsPlanShortageReminderTitle,
                // A blocked reminder never shows; a tap leads to the system
                // switch.
                subtitle: blocked
                    ? l10n.settingsPlanShortageReminderBlocked
                    : l10n.settingsPlanShortageReminderSubtitle,
                showChevron: false,
                trailing: Switch(value: enabled, onChanged: setEnabled),
                onTap: blocked
                    ? openSystemSettings
                    : () => setEnabled(!enabled),
              ),
              AnimatedSize(
                duration: AppDurations.move,
                curve: AppCurves.move,
                alignment: Alignment.topCenter,
                child: enabled
                    ? _ReminderTime(
                        minuteOfDay: minuteOfDay,
                        onPicked: setMinuteOfDay,
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
    );
  }
}

/// The time of the reminder, aligned with the reminder's text. A tap opens
/// the time picker.
class _ReminderTime extends StatelessWidget {
  const new({required this.minuteOfDay, required this.onPicked})
    : super(key: SettingsPageKeys.planShortageReminderTimeTile);

  final int minuteOfDay;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final time = TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60);
    return Material(
      color: Colors.transparent,
      child: AppInkWell(
        onTap: () => unawaited(_pick(context, time)),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          padding: const EdgeInsets.only(
            left: SettingsTile.contentIndent,
            // A switch is drawn this much inside its tap area; the time ends
            // below it.
            right: AppSpacing.md + AppSpacing.tight,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!
                      .settingsPlanShortageReminderTimeTitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    MaterialLocalizations.of(context).formatTimeOfDay(
                      time,
                      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                        context,
                      ),
                    ),
                    style: context.graphitRegularNumberOn(
                      theme.textTheme.labelLarge,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, TimeOfDay time) async {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked != null) onPicked(picked.hour * 60 + picked.minute);
  }
}
