import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Says that a typed line became [count] ingredient lines, with "Als eine
/// Zeile" to take that back.
class RecipeSplitNote extends StatelessWidget {
  /// Creates the note for a line that became [count] lines.
  const new({required this.count, required this.onMerge, super.key});

  /// How many lines the typed line became.
  final int count;

  /// Puts the lines back as the one typed line.
  final VoidCallback onMerge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.cookbookSplitNote(count),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FoodLabelColors.of(context).muted),
        ),
        TextButton(onPressed: onMerge, child: Text(l10n.cookbookSplitMerge)),
      ],
    );
  }
}
