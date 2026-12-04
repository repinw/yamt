import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// A question of the recipe editor in the cook's words, such as "Was kommt
/// rein?", with an optional small [note] beside it and a muted [lead] line
/// under it.
class RecipeQuestion extends StatelessWidget {
  /// Creates the question [text].
  const new({required this.text, this.note, this.lead, super.key});

  /// The question.
  final String text;

  /// A short remark in the line of the question, such as "wenn du magst".
  final String? note;

  /// A sentence under the question that says what to do.
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final note = this.note;
    final lead = this.lead;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              text,
              style: textTheme.titleLarge?.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (note != null)
              Text(
                note,
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
          ],
        ),
        if (lead != null)
          Text(
            lead,
            style: textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
      ],
    );
  }
}
