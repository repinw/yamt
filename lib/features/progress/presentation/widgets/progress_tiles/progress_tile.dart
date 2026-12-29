import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// A tile of the Fortschritt start page; a tap opens its page.
class ProgressTile extends StatelessWidget {
  /// Creates the tile.
  const new({
    required this.title,
    required this.onTap,
    required this.child,
    super.key,
  });

  /// What the tile shows, such as "Gewicht".
  final String title;

  /// Opens the page of the tile.
  final VoidCallback onTap;

  /// The content below the title.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: AppSizes.iconSmall,
                    color: colors.muted,
                  ),
                ],
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// The large number of a tile with its small [unit].
class ProgressTileNumber extends StatelessWidget {
  /// Creates the number.
  const new({
    required this.value,
    required this.unit,
    this.isLead = false,
    super.key,
  });

  /// The number as text.
  final String value;

  /// Unit after the number, such as "kcal".
  final String unit;

  /// Whether this is the leading number of the page.
  final bool isLead;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ink = FoodLabelColors.of(context).ink;
    return Text.rich(
      TextSpan(
        text: value,
        style: context
            .graphitNumberOn(
              isLead ? textTheme.displaySmall : textTheme.headlineSmall,
            )
            ?.copyWith(color: ink),
        children: [
          TextSpan(
            text: ' $unit',
            style: textTheme.bodyMedium?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

/// A short muted line of a tile.
class ProgressTileText extends StatelessWidget {
  /// Creates the line.
  const new(this.text, {this.color, super.key});

  /// The words.
  final String text;

  /// Color instead of the muted one, for a value over its goal.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: color ?? FoodLabelColors.of(context).muted,
        fontWeight: color == null ? null : FontWeight.w600,
      ),
    );
  }
}
