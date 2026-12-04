import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_nutrition_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Nährwerte im Detail" under a recipe's ingredients: a closed row that
/// opens the food label of one estimated portion, whatever portions the cook
/// chooses, and under it "Nährwerte je Zutat" when the estimate has values
/// per line. The row stands from the first frame, also while the estimate is
/// being made ([isEstimating]), so the page below it does not move when the
/// estimate comes; without an estimate and none on the way there is no row.
class RecipeNutritionSection extends StatefulWidget {
  /// Creates the section of [view].
  const new({
    required this.view,
    this.isEstimating = false,
    this.initiallyOpen = false,
    super.key,
  });

  /// Key of the row that opens and closes the detail.
  static const toggleKey = ValueKey<String>('recipe-nutrition-detail');

  /// Key of the food label.
  static const labelKey = ValueKey<String>('recipe-nutrition-label');

  /// The recipe.
  final RecipeView view;

  /// Whether the estimate is being made.
  final bool isEstimating;

  /// Whether the detail is open when the section first builds.
  final bool initiallyOpen;

  @override
  State<RecipeNutritionSection> createState() => _RecipeNutritionSectionState();
}

class _RecipeNutritionSectionState extends State<RecipeNutritionSection> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final facts = view.portionFacts;
    if (facts == null && !widget.isEstimating) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.rule)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Semantics(
              expanded: _open,
              child: AppInkWell(
                key: RecipeNutritionSection.toggleKey,
                onTap: () => setState(() => _open = !_open),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppGraphit.buttonHeight,
                  ),
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recipeNutritionDetails,
                          style: textTheme.titleSmall?.copyWith(
                            color: colors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        _open
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: AppGraphit.toolIcon,
                        color: colors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_open)
              if (facts == null)
                Text(
                  l10n.recipeEstimating,
                  style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                )
              else ...[
                EatLabelTable(
                  key: RecipeNutritionSection.labelKey,
                  rows: nutritionFactsRows(context, eaten: facts),
                  eatenHeader: l10n.recipeNutritionPortionEstimated,
                ),
                if (view.lineNutrition case final rows?)
                  RecipeLineNutritionSection(
                    rows: rows,
                    portions: view.portions,
                  ),
              ],
          ],
        ),
      ),
    );
  }
}
