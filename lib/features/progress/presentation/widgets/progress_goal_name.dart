import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The name of a goal, such as "Abnehmen auf 78,0 kg".
String progressGoalName(
  BuildContext context, {
  required CalorieGoalMode? mode,
  required double? targetKg,
}) {
  final l10n = AppLocalizations.of(context)!;
  final kg = NumberFormat(
    '0.0',
    Localizations.localeOf(context).toLanguageTag(),
  );
  return switch ((mode, targetKg)) {
    (CalorieGoalMode.lose, final target?) => l10n.progressGoalLose(
      kg.format(target),
    ),
    (CalorieGoalMode.gain, final target?) => l10n.progressGoalGain(
      kg.format(target),
    ),
    _ => l10n.progressGoalMaintain,
  };
}
