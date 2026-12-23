import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_schedule_sheet/shopping_days_stepper.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The days of the picks "Jede Woche", "Alle 2 Wochen" and "Alle 4 Wochen".
const shoppingSchedulePresets = [7, 14, 28];

/// "Wie oft?": three fixed intervals and "Andere", which counts the days.
class ShoppingScheduleInterval extends StatelessWidget {
  /// Creates the picks.
  const new({
    required this.days,
    required this.other,
    required this.onPreset,
    required this.onOther,
    required this.onDays,
    super.key,
  });

  /// The interval in days.
  final int days;

  /// Whether "Andere" is picked, whatever [days] is.
  final bool other;

  /// Called with the days of a fixed pick.
  final ValueChanged<int> onPreset;

  /// Called on "Andere".
  final VoidCallback onOther;

  /// Called with the days counted or typed under "Andere".
  final ValueChanged<int> onDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.shoppingListScheduleEveryWeek,
      l10n.shoppingListScheduleEveryTwoWeeks,
      l10n.shoppingListScheduleEveryFourWeeks,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Text(
          l10n.shoppingListScheduleHowOften,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final (index, preset) in shoppingSchedulePresets.indexed)
              ChoiceChip(
                label: Text(labels[index]),
                selected: !other && days == preset,
                onSelected: (_) => onPreset(preset),
              ),
            ChoiceChip(
              label: Text(l10n.shoppingListScheduleOther),
              selected: other,
              onSelected: (_) => onOther(),
            ),
          ],
        ),
        if (other) ShoppingDaysStepper(days: days, onChanged: onDays),
      ],
    );
  }
}
