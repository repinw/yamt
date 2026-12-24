import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The head of a step: "Schritt N von M" (on "Zutaten": "N Zutaten") with the
/// switch "Schritt | Zutaten", which stands at the same place in both views
/// and moves under the line when large text leaves no room beside it.
class KochmodusViewSwitch extends StatelessWidget {
  /// Creates the head of the step [step] of [steps].
  const new({
    required this.step,
    required this.steps,
    required this.lines,
    required this.listOpen,
    required this.onChanged,
    super.key,
  });

  /// Key of "Schritt".
  static const stepKey = ValueKey<String>('kochmodus-view-step');

  /// Key of "Zutaten".
  static const ingredientsKey = ValueKey<String>('kochmodus-view-ingredients');

  /// The step's number, from 1.
  final int step;

  /// How many steps the recipe has.
  final int steps;

  /// How many lines the cooking has.
  final int lines;

  /// Whether "Zutaten" is chosen.
  final bool listOpen;

  /// Chooses "Zutaten" (`true`) or "Schritt".
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: colors.muted);
    final progress = l10n.kochmodusGuideProgress(step, steps);
    final counted = l10n.kochmodusCookCount(lines);
    // Both views give the line the same width, so the switch stays put.
    final width = math
        .max(
          measureTextWidth(context, progress, style),
          measureTextWidth(context, counted, style),
        )
        .ceilToDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xs,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: width),
            child: Text(listOpen ? counted : progress, style: style),
          ),
          Material(
            type: MaterialType.transparency,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: colors.rule),
            ),
            clipBehavior: Clip.antiAlias,
            // The halves stand under each other where large text needs it.
            child: Wrap(
              children: [
                _Half(
                  key: stepKey,
                  label: l10n.kochmodusViewStep,
                  chosen: !listOpen,
                  onTap: () => onChanged(false),
                ),
                _Half(
                  key: ingredientsKey,
                  label: l10n.cookingIngredientsTitle,
                  chosen: listOpen,
                  onTap: () => onChanged(true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Half extends StatelessWidget {
  const new({
    required this.label,
    required this.chosen,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: chosen,
        child: AppInkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          // The light part lies inside the frame; the frame is tapped too.
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.tight),
            child: Material(
              color: chosen ? colors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kMinInteractiveDimension - AppSpacing.tight * 2,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: chosen ? colors.paper : colors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
