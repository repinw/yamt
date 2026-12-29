import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_line_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_line_assign_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_portion_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_meal_box.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The rows of the lines on "Fertig gekocht".
abstract final class KochmodusPortionLine {
  /// Key of the row of the line [lineId].
  static ValueKey<String> rowKey(String lineId) =>
      ValueKey<String>('kochmodus-portion-row-$lineId');

  /// Key of the pot chip of the line [lineId].
  static ValueKey<String> potKey(String lineId) =>
      ValueKey<String>('kochmodus-portion-pot-$lineId');

  /// Key of the edit button of the line [lineId].
  static ValueKey<String> editKey(String lineId) =>
      ValueKey<String>('kochmodus-portion-edit-$lineId');

  /// Key of the remove button of the line [lineId].
  static ValueKey<String> removeKey(String lineId) =>
      ValueKey<String>('kochmodus-portion-remove-$lineId');

  /// Key of the button that picks another food for the line [lineId], which
  /// holds more than its stock.
  static ValueKey<String> otherFoodKey(String lineId) =>
      ValueKey<String>('kochmodus-portion-other-food-$lineId');

  /// Key of the button that assigns the ignored line [lineId] again.
  static ValueKey<String> restoreKey(String lineId) =>
      ValueKey<String>('kochmodus-portion-restore-$lineId');

  /// The row of [line] of the cooking of [target]: what this cooking used in
  /// the ingredient's own unit ("300 ml", "5 Zehen", "≈ 20 g"), what that
  /// holds, "Im Rezept …" for another amount than the recipe's, the food's
  /// name unless the line names it already, and what holds the line back.
  /// Under it, a chip names its pot of [pots], empty with one pot or none, and
  /// a tap moves it to the next one. The edit button opens the keypad, or the
  /// assign flow for a line that is not assigned, whose item is gone, or that
  /// weighing cannot help. The remove button offers "Rückgängig"; a line left
  /// out can be assigned again.
  static AppIngredient ingredient(
    BuildContext context, {
    required KochmodusTarget target,
    required KochmodusLineView line,
    required List<KochmodusMealView> pots,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final (:amount, :name) = kochmodusRowTitle(l10n, line, weighed: true);
    final values = line.values;
    final warning = _warning(l10n, line);
    final ignored = line.settlement is LineIgnored;
    final pot = pots.indexWhere((pot) => pot.potId == line.potId);
    return AppIngredient(
      id: 'portion-${line.id}',
      key: rowKey(line.id),
      name: name,
      picture: KochmodusLinePicture(line: line, fillsFrame: true),
      amount: amount,
      kcal: values?.facts.kcal,
      fat: values?.facts.fat,
      carbs: values?.facts.carbs,
      protein: values?.facts.protein,
      isEstimated: values?.estimated ?? false,
      isLeftOut: line.leftOut,
      notes: [
        if (line.leftOut) l10n.kochmodusRowIgnored,
        if (!ignored) ...[?_inRecipe(l10n, line, amount), ?_food(l10n, line)],
      ],
      warning: warning,
      buttons: ignored
          ? [
              (
                key: restoreKey(line.id),
                icon: Icons.add_rounded,
                tooltip: l10n.cookAssign,
                onPressed: () => _assign(context, target, line),
              ),
            ]
          : [
              (
                key: editKey(line.id),
                icon: Icons.edit_rounded,
                tooltip: l10n.kochmodusChange,
                onPressed: () => _edit(context, target, line),
              ),
              (
                key: removeKey(line.id),
                icon: Icons.close_rounded,
                tooltip: l10n.kochmodusRemoveLine,
                onPressed: () => unawaited(
                  KochmodusActionFlow.removeLine(context, target, line),
                ),
              ),
            ],
      below: line.onlyAvailable == null && pot < 0
          ? null
          : Wrap(
              spacing: AppSpacing.xs,
              children: [
                // Above the stock the pencil corrects the weight; this is the
                // other way out, so nobody has to leave for "Zuweisen".
                if (line.onlyAvailable != null)
                  TextButton(
                    key: otherFoodKey(line.id),
                    onPressed: () => _assign(context, target, line),
                    child: Text(l10n.kochmodusChange),
                  ),
                if (pot >= 0)
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.kochmodusPotChipMaxWidth,
                    ),
                    child: OutlinedButton(
                      key: potKey(line.id),
                      onPressed: () => unawaited(
                        KochmodusActionFlow.run(
                          context,
                          target,
                          (controller) => controller.setPot(
                            line.id,
                            pots[(pot + 1) % pots.length].potId,
                          ),
                        ),
                      ),
                      child: Text(
                        KochmodusMealBox.potLabel(l10n, pots[pot]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  // A shopping line would lock "Kochen" and "Portion", so it is not offered.
  static void _assign(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
  ) => unawaited(
    KochmodusLineAssignFlow.assign(
      context: context,
      target: target,
      line: line,
      canShop: false,
    ),
  );

  static void _edit(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
  ) {
    if (line.settlement is LineAssigned &&
        !line.needsOtherFood &&
        !line.entryMissing &&
        !line.nutritionMissing) {
      unawaited(KochmodusActionFlow.weigh(context, target, line));
    } else {
      _assign(context, target, line);
    }
  }

  // "Im Rezept 400 g" where this cooking used another [amount].
  static String? _inRecipe(
    AppLocalizations l10n,
    KochmodusLineView line,
    String? amount,
  ) {
    final recipe = line.parsed;
    if (recipe == null || line.notCounted) return null;
    final said = kochmodusNeedText(l10n, recipe);
    final differs =
        line.replaced ||
        (line.weighsInstead &&
            line.line.weighed != null &&
            recipe.unit != TemplateIngredientUnit.piece &&
            said != amount);
    return differs ? l10n.recipeRowInRecipe(said) : null;
  }

  // The food the line takes, unless the line names it already.
  static String? _food(AppLocalizations l10n, KochmodusLineView line) =>
      switch (line.pictureItem) {
        final first?
            when line.settlement is LineAssigned &&
                !line.notCounted &&
                !kochmodusNamesItsFood(line) =>
          l10n.kochmodusAssignItems(first.name.trim(), line.itemCount - 1),
        _ => null,
      };

  // What holds "In den Vorrat legen" back.
  static String? _warning(AppLocalizations l10n, KochmodusLineView line) {
    if (line.settlement is LineIgnored) return null;
    if (line.settlement is! LineAssigned) return l10n.kochmodusLineNotAssigned;
    if (line.entryMissing) return l10n.kochmodusEntryMissing;
    if (line.notCounted) return null;
    if (line.onlyAvailable case (:final item, :final available)?) {
      return l10n.kochmodusOnlyAvailable(
        kochmodusItemAmountText(l10n, available, item.amountUnit, item),
      );
    }
    if (line.nutritionMissing) return l10n.kochmodusNutritionMissing;
    final weightMissing = line.weight is CookWeightMissing;
    if (line.needsOtherFood || (line.takesNothing && !weightMissing)) {
      return l10n.kochmodusTakesNothing;
    }
    return weightMissing ? l10n.kochmodusWeightMissing : null;
  }
}
