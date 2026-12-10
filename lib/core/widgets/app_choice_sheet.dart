import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

/// One row of a choice sheet: the deed and what happens when it is chosen.
class AppChoice<T> {
  /// Creates a choice that returns [value] when tapped.
  const new({
    required this.value,
    required this.label,
    required this.consequence,
    this.destructive = false,
  });

  /// What the sheet returns when this row is tapped.
  final T value;

  /// The name of the deed, such as "Entfernen".
  final String label;

  /// One sentence of what happens then.
  final String consequence;

  /// Whether the deed deletes or removes something; its name shows in red.
  final bool destructive;
}

/// Asks the user to choose among [choices] in a sheet from below, with
/// [title] as the question and an optional [lead] line.
///
/// Returns the value of the tapped row, and null on every way out: the X, the
/// scrim, system back and a drag down. There is no "Abbrechen"; a confirmation
/// with one deed has one row.
Future<T?> showAppChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<AppChoice<T>> choices,
  String? lead,
}) {
  return showAppSheet<T>(
    context,
    builder: (_) => AppSheet(
      title: title,
      child: AppChoiceSheet<T>(lead: lead, choices: choices),
    ),
  );
}

/// The content of a choice sheet: a lead line and one large row per choice.
class AppChoiceSheet<T> extends StatelessWidget {
  /// Creates the rows of [choices].
  const new({required this.choices, this.lead, super.key});

  /// Key of the row at [index].
  static Key choiceKey(int index) => Key('app_choice_$index');

  /// The choices, top to bottom.
  final List<AppChoice<T>> choices;

  /// A line below the title in the muted text colour.
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lead = this.lead;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lead != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              lead,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (var i = 0; i < choices.length; i++)
          _ChoiceRow<T>(key: choiceKey(i), choice: choices[i]),
      ],
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const new({required this.choice, super.key});

  final AppChoice<T> choice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppInkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => Navigator.of(context).pop(choice.value),
      child: Padding(
        padding: AppInsets.actionTilePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.tight,
          children: [
            Text(
              choice.label,
              style: theme.textTheme.titleMedium?.copyWith(
                color: choice.destructive ? colors.error : colors.onSurface,
              ),
            ),
            Text(
              choice.consequence,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
