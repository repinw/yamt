import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// One action in the sheet of a line: a rule above it, its icon, its name and
/// the line below.
class KochmodusSheetAction extends StatelessWidget {
  /// Creates the action [title].
  const new({
    required this.icon,
    required this.title,
    required this.note,
    required this.onTap,
    super.key,
  });

  /// The icon in front; decoration only, so the text stays the action's name.
  final IconData icon;

  /// The action's name.
  final String title;

  /// The line below [title], `null` for none.
  final String? note;

  /// Picks the action.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: AppGraphit.sheetActionRowHeight,
      horizontalTitleGap: AppSpacing.md,
      shape: Border(top: BorderSide(color: colors.rule)),
      leading: Icon(icon, color: colors.ink),
      title: Text(title),
      titleTextStyle: textTheme.titleMedium?.copyWith(color: colors.ink),
      subtitle: switch (note) {
        final note? => Text(note),
        null => null,
      },
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: colors.muted),
      onTap: onTap,
    );
  }
}
