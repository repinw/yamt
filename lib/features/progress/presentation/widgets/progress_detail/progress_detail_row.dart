import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';

/// A row under a line: a name and its value; with [onTap] it opens a page.
class ProgressDetailRow extends StatelessWidget {
  /// Creates the row.
  const new({required this.name, this.value, this.onTap, super.key});

  /// What the value is.
  final String name;

  /// The value, if any.
  final String? value;

  /// Opens the page of the row.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final value = this.value;
    final onTap = this.onTap;
    final row = Container(
      constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              children: [
                Text(
                  name,
                  style: onTap == null
                      ? textTheme.bodyMedium
                      : textTheme.titleSmall,
                ),
                if (value != null)
                  Text(
                    value,
                    style: context.graphitRegularNumberOn(textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: AppSizes.iconSmall,
              color: colors.muted,
            ),
        ],
      ),
    );
    return onTap == null
        ? MergeSemantics(child: row)
        : AppInkWell(onTap: onTap, child: row);
  }
}
