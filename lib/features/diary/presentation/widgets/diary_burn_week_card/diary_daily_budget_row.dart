import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// Key-value row inside daily budget detail sections.
class DiaryDailyBudgetRow extends StatelessWidget {
  /// Creates a budget row.
  const new({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
    this.isHighlight = false,
    super.key,
  });

  /// Row label text.
  final String label;

  /// Formatted value string.
  final String value;

  /// Optional value color override.
  final Color? valueColor;

  /// Whether label and value should use bold typography.
  final bool isBold;

  /// Whether this row is the primary visual highlight (e.g. left today).
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = Theme.of(context).colorScheme;

    final labelStyle = isHighlight || isBold
        ? (isHighlight ? theme.textTheme.bodyLarge : theme.textTheme.bodyMedium)
              ?.copyWith(fontWeight: FontWeight.w600)
        : theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant);

    final valueStyle =
        (isHighlight
                ? context.graphitStrongNumberStyle
                : isBold
                ? context.graphitNumberStyle
                : context.graphitRegularNumberStyle)
            .copyWith(
              fontSize: isHighlight
                  ? theme.textTheme.titleMedium?.fontSize
                  : null,
              color: valueColor ?? colors.onSurface,
            );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          const SizedBox(width: AppSpacing.xs),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
