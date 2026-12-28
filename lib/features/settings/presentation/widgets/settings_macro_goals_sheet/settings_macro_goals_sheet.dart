import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/exclusive_runner.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/macro_goal_settings_controller.dart';
import 'package:yamt/features/calories/domain/macro_budget_calculator.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_action_buttons.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_activity_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_adjusted_weight_notice.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_carbs_notice.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_multiplier_card.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_preview_card.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_preview_data.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the macro goals distribution settings bottom sheet.
Future<void> showSettingsMacroGoalsSheet(
  BuildContext context, {
  bool useRootNavigator = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const SettingsMacroGoalsSheet(),
  );
}

/// Bottom sheet allowing users to configure macro multipliers and activity.
class SettingsMacroGoalsSheet extends ConsumerStatefulWidget {
  /// Creates the macro goals sheet.
  const new({super.key});

  @override
  ConsumerState<SettingsMacroGoalsSheet> createState() =>
      _SettingsMacroGoalsSheetState();
}

class _SettingsMacroGoalsSheetState
    extends ConsumerState<SettingsMacroGoalsSheet> {
  final _saveRunner = ExclusiveRunner();
  var _saveFailed = false;

  // Each value stays `null` until the user sets it, so that it follows the
  // profile and the recommendation.
  late bool? _isSportActive;
  late double? _customProteinMultiplier;
  late double? _customFatMultiplier;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(macroGoalSettingsControllerProvider);
    _isSportActive = settings.isSportActive;
    _customProteinMultiplier = settings.customProteinMultiplier;
    _customFatMultiplier = settings.customFatMultiplier;
  }

  MacroGoalSettings get _draftSettings => MacroGoalSettings(
    isSportActive: _isSportActive,
    customProteinMultiplier: _customProteinMultiplier,
    customFatMultiplier: _customFatMultiplier,
  );

  void _onToggleSport(bool value) {
    setState(() {
      _isSportActive = value;
      _customProteinMultiplier = null;
      _customFatMultiplier = null;
    });
  }

  void _onResetToDefaults() {
    setState(() {
      _isSportActive = null;
      _customProteinMultiplier = null;
      _customFatMultiplier = null;
    });
  }

  Future<void> _onSave() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saveFailed = false);

    final saved = await ref
        .read(macroGoalSettingsControllerProvider.notifier)
        .updateSettings(_draftSettings);

    // The user can close the sheet while it saves. Then nothing is popped,
    // and a failure shows as a message instead.
    final isOpen = mounted && (ModalRoute.of(context)?.isCurrent ?? false);
    if (!saved && isOpen) {
      setState(() => _saveFailed = true);
      return;
    }
    if (mounted && isOpen) Navigator.of(context).pop();
    messenger.showAppSnackBar(
      saved ? l10n.settingsMacroGoalsSaved : l10n.settingsMacroGoalsSaveError,
      tone: saved ? AppSnackBarTone.success : AppSnackBarTone.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final accents = MetricAccentColors.of(context);
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final tenths = NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: 1,
    );
    // The budget settings once ready, so the preview counts with the diary's
    // goal of today.
    final data = SettingsMacroGoalsPreviewData.from(
      draft: _draftSettings,
      goalSettings:
          ref.watch(calorieBudgetSettingsProvider).value ??
          ref.watch(calorieGoalControllerProvider).value,
      today: ref.watch(clockProvider)(),
    );
    final fatNote = switch (data.fatGrams.compareTo(data.unadjustedFatGrams)) {
      < 0 => l10n.settingsMacroGoalsFatLowered,
      > 0 => l10n.settingsMacroGoalsFatRaised(
        (MacroBudgetCalculator.maximumCarbsKcalShare * 100).round(),
      ),
      _ => null,
    };

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.xs,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsMacroGoalsSheetTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.settingsMacroGoalsSubtitle,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsMacroGoalsActivityTile(
            isSportActive: data.isSportActive,
            onChanged: _onToggleSport,
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsMacroGoalsMultiplierCard(
            sliderKey: SettingsMacroGoalsSheetKeys.fatSlider,
            label: l10n.settingsMacroGoalsFatLabel,
            accentColor: accents.fat,
            // An automatic value moves with the result; a set one stays.
            value: _customFatMultiplier ?? data.fatGramsPerKg,
            gramsText: l10n.settingsMacroGoalsGrams(
              number.format(data.fatGrams),
            ),
            gramsPerKgText: l10n.settingsMacroGoalsGramPerKg(
              tenths.format(data.fatGramsPerKg),
            ),
            min: 0.5,
            max: 2,
            divisions: 15,
            note: fatNote,
            onChanged: (val) {
              setState(() {
                _customFatMultiplier = double.parse(val.toStringAsFixed(1));
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsMacroGoalsMultiplierCard(
            sliderKey: SettingsMacroGoalsSheetKeys.proteinSlider,
            label: l10n.settingsMacroGoalsProteinLabel,
            accentColor: accents.protein,
            value: _customProteinMultiplier ?? data.proteinGramsPerKg,
            gramsText: l10n.settingsMacroGoalsGrams(
              number.format(data.proteinGrams),
            ),
            gramsPerKgText: l10n.settingsMacroGoalsGramPerKg(
              tenths.format(data.proteinGramsPerKg),
            ),
            min: 0.8,
            max: 3,
            divisions: 22,
            onChanged: (val) {
              setState(() {
                _customProteinMultiplier = double.parse(val.toStringAsFixed(1));
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
          const SettingsMacroGoalsCarbsNotice(),
          if (data.adjustedWeightKg case final adjustedWeightKg?) ...[
            const SizedBox(height: AppSpacing.md),
            SettingsMacroGoalsAdjustedWeightNotice(
              adjustedWeightKg: adjustedWeightKg,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SettingsMacroGoalsPreviewCard(data: data),
          const SizedBox(height: AppSpacing.xl),
          if (_saveFailed) ...[
            Text(
              l10n.settingsMacroGoalsSaveError,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.error),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          SettingsMacroGoalsActionButtons(
            onSave: () => unawaited(_saveRunner.run(_onSave)),
            onReset: _onResetToDefaults,
          ),
        ],
      ),
    );
  }
}
